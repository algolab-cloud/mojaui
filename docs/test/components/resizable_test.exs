defmodule MojaUIDocs.Components.ResizableTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Resizable

  defp render_group(opts \\ []) do
    assigns = %{
      group: Keyword.get(opts, :group, []),
      panel: Keyword.get(opts, :panel, []),
      handle: Keyword.get(opts, :handle, [])
    }

    rendered_to_string(~H"""
    <Resizable.resizable_panel_group id="layout" {@group}>
      <Resizable.resizable_panel id="layout-a" default_size={25} min_size={10} {@panel}>
        A
      </Resizable.resizable_panel>
      <Resizable.resizable_handle {@handle} />
      <Resizable.resizable_panel id="layout-b" default_size={75} max_size={90}>
        B
      </Resizable.resizable_panel>
    </Resizable.resizable_panel_group>
    """)
  end

  describe "the group" do
    test "is a flex row with the hook, its id, and the default step" do
      html = render_group()

      assert attr_of(html, "[data-slot=resizable-panel-group]", "id") == "layout"

      assert attr_of(html, "[data-slot=resizable-panel-group]", "phx-hook") ==
               "MojaUI.Components.Resizable.Resizable"

      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-orientation") ==
               "horizontal"

      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-step") == "10"

      group = classes(html, "[data-slot=resizable-panel-group]")
      assert "flex" in group
      assert "h-full" in group
      assert "w-full" in group
      assert "data-[orientation=vertical]:flex-col" in group
    end

    test "stacks its panels when vertical, and takes a step" do
      html = render_group(group: [orientation: "vertical", step: 5])
      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-orientation") == "vertical"
      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-step") == "5"
    end

    test "the caller's class wins and attributes are spread" do
      html = render_group(group: [class: "h-[200px] rounded-lg border", dir: "rtl"])
      group = classes(html, "[data-slot=resizable-panel-group]")

      assert "h-[200px]" in group
      refute "h-full" in group
      assert "rounded-lg" in group
      assert attr_of(html, "[data-slot=resizable-panel-group]", "dir") == "rtl"
    end
  end

  describe "on_resize" do
    test "is a push to the event, with the target when given" do
      html = render_group(group: [on_resize: "resized"])
      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-on-resize") =~ ~s("resized")

      html = render_group(group: [on_resize: "resized", target: "#panel"])
      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-on-resize") =~ "#panel"
    end

    test "takes a %JS{} as it is" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <Resizable.resizable_panel_group
          id="layout"
          on_resize={Phoenix.LiveView.JS.push("resized", value: %{from: "hook"})}
        >
          <Resizable.resizable_panel id="layout-a" default_size={25}>
            A
          </Resizable.resizable_panel>
          <Resizable.resizable_handle />
          <Resizable.resizable_panel id="layout-b" default_size={75}>
            B
          </Resizable.resizable_panel>
        </Resizable.resizable_panel_group>
        """)

      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-on-resize") =~ "resized"
      assert attr_of(html, "[data-slot=resizable-panel-group]", "data-on-resize") =~ "hook"
    end

    test "of another type raises" do
      assert_raise ArgumentError, ~r/on_resize as an event name or a %JS\{\}/, fn ->
        render_group(group: [on_resize: 3])
      end
    end

    test "there is no data-on-resize when none is given" do
      assert attr_of(render_group(), "[data-slot=resizable-panel-group]", "data-on-resize") == nil
    end
  end

  describe "a panel" do
    test "carries its id, sizes and the first paint of its share" do
      html = render_group()

      assert attr_of(html, "#layout-a", "data-slot") == "resizable-panel"
      assert attr_of(html, "#layout-a", "data-default-size") == "25"
      assert attr_of(html, "#layout-a", "data-min-size") == "10"
      assert attr_of(html, "#layout-a", "data-max-size") == "100"
      assert attr_of(html, "#layout-a", "style") == "flex: 25 1 0px"
      assert attr_of(html, "#layout-b", "data-max-size") == "90"
      assert attr_of(html, "#layout-b", "style") == "flex: 75 1 0px"
    end

    test "can shrink below its content and hides the overflow, as the library's panel does" do
      panel = classes(render_group(), "#layout-a")
      assert "min-w-0" in panel
      assert "min-h-0" in panel
      assert "overflow-hidden" in panel
    end

    test "with no default size, the markup sets no size: the hook shares what is left" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <Resizable.resizable_panel id="p">x</Resizable.resizable_panel>
        """)

      assert (attr_of(html, "#p", "style") || "") == ""
      assert attr_of(html, "#p", "data-default-size") == nil
    end
  end

  describe "the handle" do
    test "is a focusable separator named in the page's language" do
      en = with_locale("en", fn -> render_group() end)
      sw = with_locale("sw", fn -> render_group() end)

      assert attr_of(en, "[role=separator]", "tabindex") == "0"
      assert attr_of(en, "[role=separator]", "data-slot") == "resizable-handle"
      assert attr_of(en, "[role=separator]", "aria-label") == "Resize"
      assert attr_of(sw, "[role=separator]", "aria-label") == "Badilisha ukubwa"
    end

    test "leaves aria-valuenow, -min, -max and aria-controls to the hook, which knows the sizes" do
      html = render_group()

      for name <- ~w(aria-valuenow aria-valuemin aria-valuemax aria-controls) do
        assert attr_of(html, "[role=separator]", name) == nil
      end
    end

    test "takes a label" do
      html = render_group(handle: [label: "Sidebar width"])
      assert attr_of(html, "[role=separator]", "aria-label") == "Sidebar width"
    end

    test "is one pixel wide with a wider hit area, in both directions, with logical positions" do
      handle = classes(render_group(), "[role=separator]")

      assert "bg-border" in handle
      assert "relative" in handle
      assert "[[data-orientation=horizontal]>&]:w-px" in handle
      assert "[[data-orientation=horizontal]>&]:after:w-1" in handle
      assert "[[data-orientation=horizontal]>&]:after:start-1/2" in handle
      assert "[[data-orientation=vertical]>&]:h-px" in handle
      assert "[[data-orientation=vertical]>&]:after:h-1" in handle
      refute Enum.any?(handle, &String.contains?(&1, "left-"))
    end

    test "draws no grip unless asked, then a Lucide grip as shadcn does" do
      refute render_group() =~ "z-10"

      html = render_group(handle: [with_handle: true])
      assert html =~ "z-10"
      assert html =~ "rounded-xs"
      assert html =~ ~s(cx="9" cy="12" r="1")
      assert attr_of(html, "[role=separator] svg", "aria-hidden") == "true"
      assert "size-2.5" in classes(html, "[role=separator] svg")
    end

    test "no class carries a ring or an outline reset: moja_ui.css draws the focus outline" do
      html = render_group(handle: [with_handle: true])
      refute html =~ "ring-ring"
      refute html =~ "outline-none"
      refute html =~ "outline-hidden"
    end
  end

  test "the hook is colocated: no global hook name" do
    source = File.read!(Path.expand("../../../priv/registry/components/resizable.ex", __DIR__))
    assert source =~ ~s(phx-hook=".Resizable")
    refute source =~ ~r/phx-hook="[A-Z]/
  end
end
