defmodule MojaUIDocs.Components.MenubarTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Menubar

  defp bar(assigns) do
    ~H"""
    <.menubar
      id="app"
      label="Application"
      class="w-fit"
      data-test="root"
      on_open_change="toggled"
      {menubar_state(checked: %{"grid" => true}, values: %{"profile" => "luis"})}
    >
      <.menubar_menu id="m-file">
        <.menubar_trigger id="t-file" class="tracking-wide">File</.menubar_trigger>
        <.menubar_content id="c-file">
          <.menubar_item id="i-new" on_select="choose" value="new" target="#panel">
            New
            <.menubar_shortcut>⌘N</.menubar_shortcut>
          </.menubar_item>
          <.menubar_item id="i-off" disabled inset>Off</.menubar_item>
          <.menubar_item id="i-del" variant="destructive">Delete</.menubar_item>
          <.menubar_separator id="sep" />
          <.menubar_sub id="sub">
            <.menubar_sub_trigger id="sub-trigger">Share</.menubar_sub_trigger>
            <.menubar_sub_content id="sub-content">
              <.menubar_item>Email</.menubar_item>
            </.menubar_sub_content>
          </.menubar_sub>
        </.menubar_content>
      </.menubar_menu>
      <.menubar_menu>
        <.menubar_trigger id="t-view" disabled>View</.menubar_trigger>
        <.menubar_content id="c-view" align="end" side_offset={2} align_offset={0}>
          <.menubar_group>
            <.menubar_label id="label" inset>Show</.menubar_label>
            <.menubar_checkbox_item id="c-grid" value="grid" checked on_change="toggle">
              Grid
            </.menubar_checkbox_item>
          </.menubar_group>
          <.menubar_radio_group id="g-profile" name="profile" value="andy" on_change="profile">
            <.menubar_radio_item id="r-andy" value="andy">Andy</.menubar_radio_item>
          </.menubar_radio_group>
        </.menubar_content>
      </.menubar_menu>
    </.menubar>
    """
  end

  defp html, do: rendered_to_string(bar(%{}))

  test "the content is hidden until UI SDK upgrades it, so it takes no room on the page" do
    assert attr_of(html(), "ui-menu-content", "hidden") == ""
  end

  describe "root" do
    test "the wrapper is the ignore root; the bar is a ui-menubar named by label" do
      html = html()
      assert attr_of(html, "#app", "phx-update") == "ignore"
      assert attr_of(html, "#app", "data-moja-root") == "ignore"
      assert attr_of(html, "#app", "data-test") == "root"
      assert attr_of(html, "#app > ui-menubar", "id") == "app-bar"
      assert attr_of(html, "#app > ui-menubar", "data-moja-el") == ""
      assert attr_of(html, "ui-menubar", "aria-label") == "Application"
      assert attr_of(html, "ui-menubar", "data-slot") == "menubar"
    end

    test "the bar's box is shadcn's: h-9 rounded-md border bg-background p-1 shadow-xs, caller classes last" do
      cls = classes(html(), "ui-menubar")

      for c <- ~w(flex h-9 items-center gap-1 rounded-md border bg-background p-1 shadow-xs w-fit) do
        assert c in cls, "missing #{c}"
      end
    end

    test "without a label there is no aria-label" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.menubar id="b">
          <.menubar_menu>
            <.menubar_trigger>x</.menubar_trigger>
          </.menubar_menu>
        </.menubar>
        """)

      assert attr_of(html, "ui-menubar", "aria-label") == nil
    end

    test "on_open_change and the state helper ride on the wrapper" do
      html = html()
      assert attr_of(html, "#app", "data-moja-on-open-change") =~ ~s("event":"toggled")
      assert JSON.decode!(attr_of(html, "#app", "data-moja-menu-checked")) == %{"grid" => true}

      assert JSON.decode!(attr_of(html, "#app", "data-moja-menu-values")) == %{
               "profile" => "luis"
             }
    end

    test "remount_on puts a hash in the wrapper id and keeps the logical id" do
      assigns = %{}

      render = fn items ->
        assigns = %{items: items}

        rendered_to_string(~H"""
        <.menubar id="b" remount_on={@items}>
          <.menubar_menu>
            <.menubar_trigger>x</.menubar_trigger>
            <.menubar_content>
              <.menubar_item :for={i <- @items}>{i}</.menubar_item>
            </.menubar_content>
          </.menubar_menu>
        </.menubar>
        """)
      end

      one = render.(["a"])
      two = render.(["a", "b"])
      assert attr_of(one, "[data-moja-root]", "id") =~ ~r/^b-[0-9a-z]+$/
      refute attr_of(one, "[data-moja-root]", "id") == attr_of(two, "[data-moja-root]", "id")
      assert attr_of(one, "[data-moja-root]", "data-moja-id") == "b"
      assert attr_of(one, "ui-menubar", "id") == "b-bar"
      _ = assigns
    end
  end

  describe "menu and trigger" do
    test "a menu is a ui-menu inside the bar, with the pending announcement" do
      html = html()
      assert attr_of(html, "ui-menubar > ui-menu#m-file", "data-slot") == "menubar-menu"
      assert "contents" in classes(html, "#m-file")
    end

    test "a trigger is a button inside ui-menu-trigger, with shadcn's box and the open state" do
      html = html()
      assert attr_of(html, "ui-menu-trigger > button#t-file", "type") == "button"
      assert attr_of(html, "#t-file", "data-slot") == "menubar-trigger"
      cls = classes(html, "#t-file")

      for c <- ~w(flex items-center rounded-sm px-2 py-1 text-sm font-medium select-none
                  aria-expanded:bg-accent aria-expanded:text-accent-foreground tracking-wide) do
        assert c in cls, "missing #{c}"
      end

      # The trigger keeps the D7 outline: nothing removes it.
      refute "outline-hidden" in cls
      refute "outline-none" in cls
    end

    test "a disabled trigger disables its ui-menu-trigger, not the button" do
      html = html()
      assert attr_of(html, "ui-menu-trigger:has(> button#t-view)", "disabled") == ""
      assert attr_of(html, "#t-view", "disabled") == nil
      assert attr_of(html, "ui-menu-trigger:has(> button#t-file)", "disabled") == nil
    end
  end

  describe "content and items" do
    test "content: 8 px below, 4 px to the start by default, 12rem wide at least" do
      html = html()
      assert attr_of(html, "ui-menu-content#c-file", "side-offset") == "8"
      assert attr_of(html, "#c-file", "align-offset") == "-4"
      assert attr_of(html, "#c-file", "align") == "start"
      assert attr_of(html, "#c-file", "side") == "bottom"
      assert attr_of(html, "#c-file", "data-slot") == "menubar-content"
      cls = classes(html, "#c-file")

      for c <-
            ~w(z-50 min-w-[12rem] rounded-md border bg-popover p-1 text-popover-foreground shadow-md) do
        assert c in cls, "missing #{c}"
      end
    end

    test "content takes its placement from attributes" do
      html = html()
      assert attr_of(html, "#c-view", "align") == "end"
      assert attr_of(html, "#c-view", "side-offset") == "2"
      assert attr_of(html, "#c-view", "align-offset") == "0"
    end

    test "items: on_select, value, target, slot, shortcut, disabled, destructive" do
      html = html()
      assert attr_of(html, "ui-menu-item#i-new", "phx-click") == "choose"
      assert attr_of(html, "#i-new", "phx-value-value") == "new"
      assert attr_of(html, "#i-new", "phx-target") == "#panel"
      assert attr_of(html, "#i-new", "data-slot") == "menubar-item"

      assert ~w(ms-auto text-xs tracking-widest text-muted-foreground) --
               classes(html, "[data-slot=menubar-shortcut]") == []

      assert attr_of(html, "#i-off", "disabled") == ""
      assert attr_of(html, "#i-off", "data-inset") == ""
      assert attr_of(html, "#i-del", "data-variant") == "destructive"
      assert "data-highlighted:bg-accent" in classes(html, "#i-new")
      refute Enum.any?(classes(html, "#i-new"), &String.contains?(&1, "ring"))
    end

    test "label has no text-foreground (shadcn's menubar label), separator and group" do
      html = html()
      assert attr_of(html, "ui-menu-group-label#label", "data-slot") == "menubar-label"
      assert attr_of(html, "#label", "data-inset") == ""
      refute "text-foreground" in classes(html, "#label")
      assert ~w(-mx-1 my-1 block h-px bg-border) -- classes(html, "#sep") == []
      assert attr_of(html, "ui-menu-group", "data-slot") == "menubar-group"
    end

    test "checkbox, radio and sub-menu parts carry the menubar's slots" do
      html = html()
      assert attr_of(html, "#c-grid", "data-slot") == "menubar-checkbox-item"
      assert attr_of(html, "#c-grid", "default-checked") == ""
      assert attr_of(html, "#c-grid", "data-moja-on-change") =~ ~s("event":"toggle")
      assert attr_of(html, "#g-profile", "data-moja-group") == "profile"
      assert attr_of(html, "#g-profile", "default-value") == "andy"
      assert attr_of(html, "#r-andy", "data-slot") == "menubar-radio-item"
      assert attr_of(html, "#sub", "data-slot") == "menubar-sub"
      assert attr_of(html, "#sub-trigger", "data-slot") == "menubar-sub-trigger"
      assert ~w(ms-auto size-4 rtl:rotate-180) -- classes(html, "#sub-trigger > svg") == []
      assert "gap-2" in classes(html, "#sub-trigger")
      cls = classes(html, "#sub-content")
      assert "shadow-lg" in cls
      assert "min-w-[8rem]" in cls
      refute "min-w-[12rem]" in cls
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

    test "the bar's name and its triggers in the example, in English" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.Menubar.Basic, id: "ex")
        assert attr_of(html, "ui-menubar", "aria-label") == "Application"
        assert attr_of(html, "#app-bar-file", "data-slot") == "menubar-trigger"
        assert html =~ ">File<" or html =~ "File\n"
      end)
    end

    test "the bar's name and its triggers in the example, in Kiswahili" do
      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.Menubar.Basic, id: "ex")
        assert attr_of(html, "ui-menubar", "aria-label") == "Programu"
        assert html =~ "Faili"
        assert html =~ "Hariri"
      end)
    end
  end
end
