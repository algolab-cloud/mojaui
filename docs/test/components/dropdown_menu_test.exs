defmodule MojaUIDocs.Components.DropdownMenuTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.DropdownMenu

  alias Phoenix.LiveView.JS

  defp menu(assigns) do
    ~H"""
    <.dropdown_menu id="acts" class="me-2" data-test="root">
      <.dropdown_menu_trigger>
        <button type="button" id="acts-button">Open</button>
      </.dropdown_menu_trigger>
      <.dropdown_menu_content align="end" class="w-56">
        <.dropdown_menu_group>
          <.dropdown_menu_label inset>Account</.dropdown_menu_label>
          <.dropdown_menu_item id="i-profile" on_select="choose" value="profile" target="#panel">
            Profile
            <.dropdown_menu_shortcut>⌘P</.dropdown_menu_shortcut>
          </.dropdown_menu_item>
          <.dropdown_menu_item id="i-js" on_select={JS.push("go")} value={42}>Go</.dropdown_menu_item>
          <.dropdown_menu_item id="i-plain">Plain</.dropdown_menu_item>
          <.dropdown_menu_item id="i-off" disabled inset>Off</.dropdown_menu_item>
        </.dropdown_menu_group>
        <.dropdown_menu_separator id="sep" />
        <.dropdown_menu_item id="i-link" navigate="/somewhere">Somewhere</.dropdown_menu_item>
        <.dropdown_menu_item id="i-href" href="/file.json">File</.dropdown_menu_item>
        <.dropdown_menu_item id="i-del" variant="destructive" on_select="delete">
          Delete
        </.dropdown_menu_item>
      </.dropdown_menu_content>
    </.dropdown_menu>
    """
  end

  defp html, do: rendered_to_string(menu(%{}))

  test "the content is hidden until UI SDK upgrades it, so it takes no room on the page" do
    assert attr_of(html(), "ui-menu-content", "hidden") == ""
  end

  describe "root" do
    test "the wrapper has the root id, ignore strategy and the element id derived from it" do
      html = html()
      assert attr_of(html, "#acts", "phx-update") == "ignore"
      assert attr_of(html, "#acts", "data-moja-root") == "ignore"
      assert attr_of(html, "#acts", "data-moja-open") == "false"
      assert attr_of(html, "#acts", "data-slot") == "dropdown-menu"
      assert attr_of(html, "#acts", "data-test") == "root"
      assert "me-2" in classes(html, "#acts")
      assert attr_of(html, "#acts > ui-menu", "id") == "acts-menu"
      assert attr_of(html, "#acts > ui-menu", "data-moja-el") == ""
      assert attr_of(html, "#acts > ui-menu", "presentation") == "auto"
    end

    test "open and on_open_change reach the wrapper" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dropdown_menu id="m" open on_open_change="toggled" target="#panel">
          <.dropdown_menu_trigger><button>x</button></.dropdown_menu_trigger>
          <.dropdown_menu_content>
            <.dropdown_menu_item>a</.dropdown_menu_item>
          </.dropdown_menu_content>
        </.dropdown_menu>
        """)

      assert_open(html, "m")
      on_open = attr_of(html, "#m", "data-moja-on-open-change")
      assert on_open =~ ~s("event":"toggled")
      assert on_open =~ ~s("target":"#panel")
    end

    test "remount_on puts a hash of the term in the wrapper id" do
      assigns = %{items: ["a", "b"]}

      render = fn assigns ->
        rendered_to_string(~H"""
        <.dropdown_menu id="p" remount_on={@items}>
          <.dropdown_menu_trigger><button>x</button></.dropdown_menu_trigger>
          <.dropdown_menu_content>
            <.dropdown_menu_item :for={i <- @items}>{i}</.dropdown_menu_item>
          </.dropdown_menu_content>
        </.dropdown_menu>
        """)
      end

      one = render.(assigns)
      two = render.(%{items: ["a", "b", "c"]})
      id_one = attr_of(one, "[data-moja-root]", "id")
      id_two = attr_of(two, "[data-moja-root]", "id")

      assert id_one =~ ~r/^p-[0-9a-z]+$/
      assert id_two =~ ~r/^p-[0-9a-z]+$/
      refute id_one == id_two
      assert id_one == attr_of(render.(assigns), "[data-moja-root]", "id")
      # The element and the logical id stay the caller's; only the wrapper's
      # DOM id carries the hash.
      assert attr_of(one, "ui-menu", "id") == "p-menu"
      assert attr_of(two, "ui-menu", "id") == "p-menu"
      assert attr_of(one, "[data-moja-root]", "data-moja-id") == "p"
      assert attr_of(two, "[data-moja-root]", "data-moja-id") == "p"
    end
  end

  describe "items" do
    test "on_select is phx-click, value is phx-value-value, target is phx-target" do
      html = html()
      assert attr_of(html, "ui-menu-item#i-profile", "phx-click") == "choose"
      assert attr_of(html, "#i-profile", "phx-value-value") == "profile"
      assert attr_of(html, "#i-profile", "phx-target") == "#panel"
      assert attr_of(html, "#i-profile", "value") == "profile"
      assert attr_of(html, "#i-profile", "data-slot") == "dropdown-menu-item"
      assert attr_of(html, "#i-profile", "data-variant") == "default"
    end

    test "a %JS{} on_select is kept, and a number value is sent as a string" do
      html = html()
      assert attr_of(html, "#i-js", "phx-click") =~ ~s("event":"go")
      assert attr_of(html, "#i-js", "phx-value-value") == "42"
    end

    test "an item with no on_select sends nothing" do
      html = html()
      assert attr_of(html, "#i-plain", "phx-click") == nil
      assert attr_of(html, "#i-plain", "phx-value-value") == nil
    end

    test "item classes: shadcn's shape, highlight and disabled from UI SDK's data attributes" do
      cls = classes(html(), "#i-profile")

      for c <- ~w(relative flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm
                  outline-hidden select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground
                  data-disabled:pointer-events-none data-disabled:opacity-50 data-inset:ps-8) do
        assert c in cls, "missing #{c}"
      end

      # Focus is the accent background (CONVENTIONS.md, "Focus"): no outline, no ring.
      refute Enum.any?(cls, &String.contains?(&1, "ring"))
    end

    test "disabled and inset" do
      html = html()
      assert attr_of(html, "#i-off", "disabled") == ""
      assert attr_of(html, "#i-off", "data-inset") == ""
      assert attr_of(html, "#i-profile", "data-inset") == nil
    end

    test "the destructive variant" do
      html = html()
      assert attr_of(html, "#i-del", "data-variant") == "destructive"
      cls = classes(html, "#i-del")
      assert "data-[variant=destructive]:text-destructive" in cls
      assert "data-[variant=destructive]:data-highlighted:bg-destructive/10" in cls
      assert "dark:data-[variant=destructive]:data-highlighted:bg-destructive/20" in cls
    end

    test "a navigate item is a LiveView link inside an as-child item" do
      html = html()
      assert attr_of(html, "a#i-link", "data-phx-link") == "redirect"
      assert attr_of(html, "a#i-link", "href") == "/somewhere"
      assert attr_of(html, "a#i-link", "data-slot") == "dropdown-menu-item"
      assert "rounded-sm" in classes(html, "a#i-link")
      assert attr_of(html, "ui-menu-item:has(> a#i-link)", "as-child") == ""
    end

    test "an href item is a plain link" do
      html = html()
      assert attr_of(html, "a#i-href", "href") == "/file.json"
      assert attr_of(html, "a#i-href", "data-phx-link") == nil
    end
  end

  describe "content and other parts" do
    test "content: shadcn's popup box, 4 px below, aligned as asked" do
      html = html()
      assert attr_of(html, "ui-menu-content", "side-offset") == "4"
      assert attr_of(html, "ui-menu-content", "align") == "end"
      assert attr_of(html, "ui-menu-content", "side") == "bottom"
      cls = classes(html, "ui-menu-content")

      for c <- ~w(z-50 min-w-[8rem] overflow-x-hidden overflow-y-auto rounded-md border bg-popover
                  p-1 text-popover-foreground shadow-md w-56) do
        assert c in cls, "missing #{c}"
      end
    end

    test "content aligns to the start by default" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dropdown_menu_content>
          <.dropdown_menu_item>a</.dropdown_menu_item>
        </.dropdown_menu_content>
        """)

      assert attr_of(html, "ui-menu-content", "align") == "start"
    end

    test "label, separator, shortcut and group" do
      html = html()
      assert attr_of(html, "ui-menu-group-label", "data-slot") == "dropdown-menu-label"
      assert attr_of(html, "ui-menu-group-label", "data-inset") == ""
      assert "font-medium" in classes(html, "ui-menu-group-label")
      assert attr_of(html, "ui-menu-separator#sep", "data-slot") == "dropdown-menu-separator"
      assert ~w(-mx-1 my-1 block h-px bg-border) -- classes(html, "#sep") == []
      assert "ms-auto" in classes(html, "[data-slot=dropdown-menu-shortcut]")
      assert attr_of(html, "ui-menu-group", "data-slot") == "dropdown-menu-group"
    end
  end

  describe "trigger" do
    test "wraps the caller's button" do
      html = html()
      assert attr_of(html, "ui-menu-trigger > button#acts-button", "type") == "button"
      assert attr_of(html, "ui-menu-trigger", "data-slot") == "dropdown-menu-trigger"
    end

    test "with no inner block, an icon button with ellipsis named by label" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dropdown_menu_trigger label="Row actions" />
        """)

      assert attr_of(html, "ui-menu-trigger > button", "aria-label") == "Row actions"
      assert attr_of(html, "ui-menu-trigger > button > svg", "aria-hidden") == "true"
      assert "size-4" in classes(html, "ui-menu-trigger > button > svg")

      assert ~w(size-9 rounded-md hover:bg-accent) -- classes(html, "ui-menu-trigger > button") ==
               []
    end

    test "an empty trigger without label raises, naming label" do
      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.dropdown_menu_trigger />
        """)
      end

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.dropdown_menu_trigger label="  " />
        """)
      end
    end
  end

  describe "text in both languages" do
    test "UI SDK's pending announcement in English" do
      with_locale("en", fn ->
        assert attr_of(html(), "ui-menu", "pending-announcement") == "Loading"
      end)
    end

    test "UI SDK's pending announcement in Kiswahili" do
      with_locale("sw", fn ->
        assert attr_of(html(), "ui-menu", "pending-announcement") == "Inapakia"
      end)
    end

    test "the icon trigger's accessible name in the example, in English" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.DropdownMenu.Destructive, id: "ex")
        assert attr_of(html, "#row-menu ui-menu-trigger > button", "aria-label") == "More actions"
      end)
    end

    test "the icon trigger's accessible name in the example, in Kiswahili" do
      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.DropdownMenu.Destructive, id: "ex")

        assert attr_of(html, "#row-menu ui-menu-trigger > button", "aria-label") ==
                 "Vitendo zaidi"
      end)
    end
  end
end
