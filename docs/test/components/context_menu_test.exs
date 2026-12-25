defmodule MojaUIDocs.Components.ContextMenuTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.ContextMenu

  alias Phoenix.LiveView.JS

  defp menu(assigns) do
    ~H"""
    <.context_menu
      id="page"
      class="me-2"
      data-test="root"
      on_open_change="toggled"
      target="#panel"
      {context_menu_state(checked: %{"bookmarks" => true}, values: %{"person" => "juma"})}
    >
      <.context_menu_trigger
        id="area"
        class="flex h-36 w-72 items-center justify-center rounded-md border border-dashed"
      >
        Right click
      </.context_menu_trigger>
      <.context_menu_content class="w-52" id="content">
        <.context_menu_group>
          <.context_menu_label inset>Page</.context_menu_label>
          <.context_menu_item id="i-back" on_select="choose" value="back" target="#panel" inset>
            Back
            <.context_menu_shortcut>⌘[</.context_menu_shortcut>
          </.context_menu_item>
          <.context_menu_item id="i-js" on_select={JS.push("go")} value={42}>Go</.context_menu_item>
          <.context_menu_item id="i-off" disabled>Off</.context_menu_item>
        </.context_menu_group>
        <.context_menu_separator id="sep" />
        <.context_menu_item id="i-link" navigate="/somewhere">Somewhere</.context_menu_item>
        <.context_menu_item id="i-del" variant="destructive" on_select="delete">
          Delete
        </.context_menu_item>
        <.context_menu_checkbox_item id="c-bm" value="bookmarks" checked on_change="toggle">
          Bookmarks
        </.context_menu_checkbox_item>
        <.context_menu_radio_group id="g-person" name="person" value="amina" on_change="person">
          <.context_menu_radio_item id="r-amina" value="amina">Amina</.context_menu_radio_item>
          <.context_menu_radio_item id="r-juma" value="juma">Juma</.context_menu_radio_item>
        </.context_menu_radio_group>
        <.context_menu_sub id="sub">
          <.context_menu_sub_trigger id="sub-trigger">More</.context_menu_sub_trigger>
          <.context_menu_sub_content id="sub-content">
            <.context_menu_item>Inside</.context_menu_item>
          </.context_menu_sub_content>
        </.context_menu_sub>
      </.context_menu_content>
    </.context_menu>
    """
  end

  defp html, do: rendered_to_string(menu(%{}))

  test "the content is hidden until UI SDK upgrades it, so it takes no room on the page" do
    assert attr_of(html(), "ui-menu-content", "hidden") == ""
  end

  describe "root" do
    test "the wrapper has the root id, ignore strategy and the element id derived from it" do
      html = html()
      assert attr_of(html, "#page", "phx-update") == "ignore"
      assert attr_of(html, "#page", "data-moja-root") == "ignore"
      assert attr_of(html, "#page", "data-slot") == "context-menu"
      assert attr_of(html, "#page", "data-test") == "root"
      assert "me-2" in classes(html, "#page")
      assert attr_of(html, "#page > ui-menu", "id") == "page-menu"
      assert attr_of(html, "#page > ui-menu", "data-moja-el") == ""
    end

    test "on_open_change reaches the wrapper" do
      on_open = attr_of(html(), "#page", "data-moja-on-open-change")
      assert on_open =~ ~s("event":"toggled")
      assert on_open =~ ~s("target":"#panel")
    end

    test "remount_on puts a hash in the wrapper id and keeps the logical id" do
      assigns = %{}

      render = fn items ->
        assigns = %{items: items}

        rendered_to_string(~H"""
        <.context_menu id="p" remount_on={@items}>
          <.context_menu_trigger>area</.context_menu_trigger>
          <.context_menu_content>
            <.context_menu_item :for={i <- @items}>{i}</.context_menu_item>
          </.context_menu_content>
        </.context_menu>
        """)
      end

      one = render.(["a"])
      two = render.(["a", "b"])
      assert attr_of(one, "[data-moja-root]", "id") =~ ~r/^p-[0-9a-z]+$/
      refute attr_of(one, "[data-moja-root]", "id") == attr_of(two, "[data-moja-root]", "id")
      assert attr_of(one, "[data-moja-root]", "data-moja-id") == "p"
      assert attr_of(one, "ui-menu", "id") == "p-menu"
      _ = assigns
    end

    test "the state helper rides on the wrapper" do
      html = html()

      assert JSON.decode!(attr_of(html, "#page", "data-moja-menu-checked")) == %{
               "bookmarks" => true
             }

      assert JSON.decode!(attr_of(html, "#page", "data-moja-menu-values")) == %{
               "person" => "juma"
             }
    end
  end

  describe "trigger" do
    test "an area with a tab stop, named for the context trigger, with the caller's classes" do
      html = html()
      assert attr_of(html, "ui-menu-context-trigger#area", "tabindex") == "0"
      assert attr_of(html, "#area", "data-slot") == "context-menu-trigger"
      cls = classes(html, "#area")
      assert ~w(flex h-36 w-72 rounded-md border-dashed) -- cls == []
      refute "block" in cls
    end

    test "a trigger with no classes is a block, and can be disabled or given another tab stop" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.context_menu_trigger id="t" disabled tabindex="-1">x</.context_menu_trigger>
        """)

      assert "block" in classes(html, "#t")
      assert attr_of(html, "#t", "disabled") == ""
      assert attr_of(html, "#t", "tabindex") == "-1"
    end
  end

  describe "content and items" do
    test "content: shadcn's popup box at the pointer, no gap" do
      html = html()
      assert attr_of(html, "ui-menu-content#content", "side-offset") == "0"
      assert attr_of(html, "#content", "data-slot") == "context-menu-content"
      cls = classes(html, "#content")

      for c <- ~w(z-50 min-w-[8rem] overflow-x-hidden overflow-y-auto rounded-md border bg-popover
                  p-1 text-popover-foreground shadow-md w-52) do
        assert c in cls, "missing #{c}"
      end
    end

    test "on_select is phx-click, value is phx-value-value, target is phx-target" do
      html = html()
      assert attr_of(html, "ui-menu-item#i-back", "phx-click") == "choose"
      assert attr_of(html, "#i-back", "phx-value-value") == "back"
      assert attr_of(html, "#i-back", "phx-target") == "#panel"
      assert attr_of(html, "#i-back", "data-slot") == "context-menu-item"
      assert attr_of(html, "#i-back", "data-inset") == ""
      assert attr_of(html, "#i-js", "phx-click") =~ ~s("event":"go")
      assert attr_of(html, "#i-js", "phx-value-value") == "42"
      assert attr_of(html, "#i-off", "disabled") == ""
    end

    test "item classes: rounded-sm, accent highlight, no ring" do
      cls = classes(html(), "#i-back")

      for c <- ~w(rounded-sm px-2 py-1.5 text-sm outline-hidden data-highlighted:bg-accent
                  data-disabled:opacity-50 data-inset:ps-8) do
        assert c in cls, "missing #{c}"
      end

      refute Enum.any?(cls, &String.contains?(&1, "ring"))
    end

    test "the destructive variant and a link item" do
      html = html()
      assert attr_of(html, "#i-del", "data-variant") == "destructive"
      assert "data-[variant=destructive]:text-destructive" in classes(html, "#i-del")
      assert attr_of(html, "a#i-link", "data-phx-link") == "redirect"
      assert attr_of(html, "ui-menu-item:has(> a#i-link)", "as-child") == ""
    end

    test "label, separator, shortcut and group" do
      html = html()
      assert attr_of(html, "ui-menu-group-label", "data-slot") == "context-menu-label"
      assert "font-medium" in classes(html, "ui-menu-group-label")
      assert attr_of(html, "ui-menu-separator#sep", "data-slot") == "context-menu-separator"
      assert ~w(-mx-1 my-1 block h-px bg-border) -- classes(html, "#sep") == []

      assert ~w(ms-auto text-xs tracking-widest text-muted-foreground) --
               classes(html, "[data-slot=context-menu-shortcut]") == []

      assert attr_of(html, "ui-menu-group", "data-slot") == "context-menu-group"
    end

    test "checkbox, radio and sub-menu parts carry the context menu's slots" do
      html = html()
      assert attr_of(html, "#c-bm", "data-slot") == "context-menu-checkbox-item"
      assert attr_of(html, "#c-bm", "default-checked") == ""
      assert attr_of(html, "#c-bm", "data-moja-on-change") =~ ~s("event":"toggle")
      assert attr_of(html, "#g-person", "data-moja-group") == "person"
      assert attr_of(html, "#g-person", "default-value") == "amina"
      assert attr_of(html, "#r-juma", "data-slot") == "context-menu-radio-item"
      assert attr_of(html, "#sub", "data-slot") == "context-menu-sub"
      assert attr_of(html, "#sub-trigger", "data-slot") == "context-menu-sub-trigger"
      assert ~w(ms-auto size-4 rtl:rotate-180) -- classes(html, "#sub-trigger > svg") == []
      assert "gap-2" in classes(html, "#sub-trigger")
      assert "shadow-lg" in classes(html, "#sub-content")
    end
  end

  describe "text in both languages" do
    test "UI SDK's pending announcement" do
      with_locale("en", fn ->
        assert attr_of(html(), "ui-menu", "pending-announcement") == "Loading"
      end)

      with_locale("sw", fn ->
        assert attr_of(html(), "ui-menu", "pending-announcement") == "Inapakia"
      end)
    end

    test "the example's area text, in English and in Kiswahili" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.ContextMenu.Basic, id: "ex")
        assert attr_of(html, "#page-menu-area", "class") =~ "border-dashed"
        assert html =~ "Right click here"
        assert html =~ "Nothing chosen yet"
      end)

      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.ContextMenu.Basic, id: "ex")
        assert html =~ "Bofya kulia hapa"
        assert html =~ "Bado hujachagua chochote"
      end)
    end
  end
end
