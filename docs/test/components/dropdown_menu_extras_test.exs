defmodule MojaUIDocs.Components.DropdownMenuExtrasTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras

  alias Phoenix.LiveView.JS

  defp menu(assigns) do
    ~H"""
    <.dropdown_menu
      id="view"
      {dropdown_menu_state(checked: %{"ruler" => true, "grid" => false}, values: %{"theme" => "dark"})}
    >
      <.dropdown_menu_trigger>
        <button type="button">Open</button>
      </.dropdown_menu_trigger>
      <.dropdown_menu_content>
        <.dropdown_menu_checkbox_item
          id="c-ruler"
          value="ruler"
          checked
          on_change="toggle"
          target="#panel"
        >
          Ruler
        </.dropdown_menu_checkbox_item>
        <.dropdown_menu_checkbox_item id="c-grid" value="grid" on_change={JS.push("grid")}>
          Grid
        </.dropdown_menu_checkbox_item>
        <.dropdown_menu_checkbox_item id="c-off" value="off" disabled>
          Off
        </.dropdown_menu_checkbox_item>
        <.dropdown_menu_radio_group id="g-theme" name="theme" value="light" on_change="theme">
          <.dropdown_menu_radio_item id="r-light" value="light">Light</.dropdown_menu_radio_item>
          <.dropdown_menu_radio_item id="r-dark" value="dark" disabled>
            Dark
          </.dropdown_menu_radio_item>
        </.dropdown_menu_radio_group>
        <.dropdown_menu_sub id="sub">
          <.dropdown_menu_sub_trigger id="sub-trigger" inset>More</.dropdown_menu_sub_trigger>
          <.dropdown_menu_sub_content id="sub-content" class="w-48">
            <.dropdown_menu_item>Inside</.dropdown_menu_item>
          </.dropdown_menu_sub_content>
        </.dropdown_menu_sub>
      </.dropdown_menu_content>
    </.dropdown_menu>
    """
  end

  defp html, do: rendered_to_string(menu(%{}))

  describe "checkbox item" do
    test "is a ui-menu-checkbox-item with its value, the starting state and the slot" do
      html = html()
      assert attr_of(html, "ui-menu-checkbox-item#c-ruler", "value") == "ruler"
      assert attr_of(html, "#c-ruler", "default-checked") == ""
      assert attr_of(html, "#c-ruler", "data-slot") == "dropdown-menu-checkbox-item"
      assert attr_of(html, "#c-grid", "default-checked") == nil
      assert attr_of(html, "#c-off", "disabled") == ""
    end

    test "on_change is the encoded push, with the target; a %JS{} is kept" do
      html = html()
      on_change = attr_of(html, "#c-ruler", "data-moja-on-change")
      assert on_change =~ ~s("event":"toggle")
      assert on_change =~ ~s("target":"#panel")
      assert attr_of(html, "#c-grid", "data-moja-on-change") =~ ~s("event":"grid")
      assert attr_of(html, "#c-off", "data-moja-on-change") == nil
    end

    test "shadcn's box: room for the indicator at the start, accent highlight, no ring" do
      cls = classes(html(), "#c-ruler")

      for c <-
            ~w(relative flex cursor-default items-center gap-2 rounded-sm py-1.5 ps-8 pe-2 text-sm
                  outline-hidden select-none data-highlighted:bg-accent
                  data-highlighted:text-accent-foreground data-disabled:pointer-events-none
                  data-disabled:opacity-50) do
        assert c in cls, "missing #{c}"
      end

      refute Enum.any?(cls, &String.contains?(&1, "ring"))
    end

    test "the indicator is a Lucide check inside ui-menu-item-indicator, at the start edge" do
      html = html()

      assert attr_of(html, "#c-ruler > span > ui-menu-item-indicator > svg", "aria-hidden") ==
               "true"

      assert "start-2" in classes(html, "#c-ruler > span")
      assert "size-3.5" in classes(html, "#c-ruler > span")
      assert "size-4" in classes(html, "#c-ruler svg")
    end

    test "an event that is neither a name nor a %JS{} raises" do
      assigns = %{}

      assert_raise ArgumentError, ~r/on_change/, fn ->
        rendered_to_string(~H"""
        <.dropdown_menu_checkbox_item value="x" on_change={:oops}>x</.dropdown_menu_checkbox_item>
        """)
      end
    end
  end

  describe "radio group and radio item" do
    test "the group carries its name, its starting value and its on_change" do
      html = html()
      assert attr_of(html, "ui-menu-radio-group#g-theme", "data-moja-group") == "theme"
      assert attr_of(html, "#g-theme", "default-value") == "light"
      assert attr_of(html, "#g-theme", "data-moja-on-change") =~ ~s("event":"theme")
      assert attr_of(html, "#g-theme", "data-slot") == "dropdown-menu-radio-group"
    end

    test "an item has its value, the circle indicator at size-2 filled, and can be disabled" do
      html = html()
      assert attr_of(html, "ui-menu-radio-item#r-light", "value") == "light"
      assert attr_of(html, "#r-dark", "disabled") == ""
      assert attr_of(html, "#r-light", "data-slot") == "dropdown-menu-radio-item"
      assert ~w(size-2 fill-current) -- classes(html, "#r-light svg") == []
      assert "ps-8" in classes(html, "#r-light")
    end
  end

  describe "sub-menu" do
    test "sub, trigger and content parts" do
      html = html()
      assert attr_of(html, "ui-menu-sub#sub", "data-slot") == "dropdown-menu-sub"
      assert "contents" in classes(html, "#sub")
      assert attr_of(html, "ui-menu-sub-trigger#sub-trigger", "data-inset") == ""
      assert attr_of(html, "ui-menu-sub-content#sub-content", "side-offset") == "0"
    end

    test "the trigger ends with a Lucide chevron-right that turns around in right-to-left text" do
      html = html()
      cls = classes(html, "#sub-trigger > svg")
      assert ~w(ms-auto size-4 rtl:rotate-180) -- cls == []
      assert "gap-2" in classes(html, "#sub-trigger")
      assert "data-open:bg-accent" in classes(html, "#sub-trigger")
      assert "data-highlighted:bg-accent" in classes(html, "#sub-trigger")
      assert "data-inset:ps-8" in classes(html, "#sub-trigger")
    end

    test "the content is a popup box with shadcn's sub-content shadow" do
      cls = classes(html(), "#sub-content")

      for c <- ~w(z-50 min-w-[8rem] rounded-md border bg-popover p-1 text-popover-foreground
                  shadow-lg w-48) do
        assert c in cls, "missing #{c}"
      end

      refute "shadow-md" in cls
    end
  end

  describe "dropdown_menu_state/1" do
    test "encodes checked as booleans and values as text, on the wrapper" do
      html = html()

      assert JSON.decode!(attr_of(html, "#view", "data-moja-menu-checked")) ==
               %{"ruler" => true, "grid" => false}

      assert JSON.decode!(attr_of(html, "#view", "data-moja-menu-values")) == %{"theme" => "dark"}
    end

    test "a nil radio value chooses none, and atoms are keys as text" do
      attrs = dropdown_menu_state(checked: %{ruler: true}, values: %{theme: nil})
      assert JSON.decode!(attrs["data-moja-menu-checked"]) == %{"ruler" => true}
      assert JSON.decode!(attrs["data-moja-menu-values"]) == %{"theme" => nil}
    end

    test "only what is given is rendered" do
      assert dropdown_menu_state(checked: %{a: false}) |> Map.keys() == ["data-moja-menu-checked"]
      assert dropdown_menu_state([]) == %{}
    end
  end

  describe "text in both languages" do
    test "a checkbox example's own text, in English" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.DropdownMenuExtras.CheckboxItems, id: "ex")
        assert html =~ "Status Bar"
        assert html =~ "Nothing changed yet"
      end)
    end

    test "a checkbox example's own text, in Kiswahili" do
      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.DropdownMenuExtras.CheckboxItems, id: "ex")
        assert html =~ "Upau wa hali"
        assert html =~ "Hakuna kilichobadilika bado"
      end)
    end
  end
end
