defmodule MojaUI.Examples.DropdownMenu.WithShortcuts do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Groups and shortcuts")

  def description,
    do: dgettext("examples", "Each item shows its key combination.")

  # Shortcut hints are key symbols, the same in every language, so they are
  # not translated.
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.dropdown_menu id="shortcuts-menu">
        <.dropdown_menu_trigger>
          <.button variant="outline" id="shortcuts-menu-button">
            {dgettext("examples", "Open")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_group>
            <.dropdown_menu_label>{dgettext("examples", "My Account")}</.dropdown_menu_label>
            <.dropdown_menu_item>
              {dgettext("examples", "Profile")}
              <.dropdown_menu_shortcut>{"⇧⌘P"}</.dropdown_menu_shortcut>
            </.dropdown_menu_item>
            <.dropdown_menu_item>
              {dgettext("examples", "Billing")}
              <.dropdown_menu_shortcut>{"⌘B"}</.dropdown_menu_shortcut>
            </.dropdown_menu_item>
            <.dropdown_menu_item>
              {dgettext("examples", "Settings")}
              <.dropdown_menu_shortcut>{"⌘S"}</.dropdown_menu_shortcut>
            </.dropdown_menu_item>
            <.dropdown_menu_item>
              {dgettext("examples", "Keyboard shortcuts")}
              <.dropdown_menu_shortcut>{"⌘K"}</.dropdown_menu_shortcut>
            </.dropdown_menu_item>
          </.dropdown_menu_group>
          <.dropdown_menu_separator />
          <.dropdown_menu_group>
            <.dropdown_menu_item>{dgettext("examples", "Team")}</.dropdown_menu_item>
            <.dropdown_menu_item>
              {dgettext("examples", "New Team")}
              <.dropdown_menu_shortcut>{"⌘T"}</.dropdown_menu_shortcut>
            </.dropdown_menu_item>
          </.dropdown_menu_group>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>{dgettext("examples", "Support")}</.dropdown_menu_item>
          <.dropdown_menu_item disabled>{dgettext("examples", "API")}</.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>
            {dgettext("examples", "Log out")}
            <.dropdown_menu_shortcut>{"⇧⌘Q"}</.dropdown_menu_shortcut>
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
