defmodule MojaUI.Examples.ButtonGroup.WithDropdown do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With a dropdown menu")

  def description,
    do: dgettext("examples", "A main action with more in a menu.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.button_group id="group-dropdown" label={dgettext("examples", "Follow")}>
        <.button variant="outline">{dgettext("examples", "Follow")}</.button>
        <.dropdown_menu id="group-dropdown-menu">
          <.dropdown_menu_trigger>
            <.button variant="outline" size="icon" label={dgettext("examples", "More options")}>
              <.icon name="chevron-down" />
            </.button>
          </.dropdown_menu_trigger>
          <.dropdown_menu_content class="w-52">
            <.dropdown_menu_item>{dgettext("examples", "Mute conversation")}</.dropdown_menu_item>
            <.dropdown_menu_item>{dgettext("examples", "Mark as read")}</.dropdown_menu_item>
            <.dropdown_menu_separator />
            <.dropdown_menu_item variant="destructive">
              {dgettext("examples", "Block user")}
            </.dropdown_menu_item>
          </.dropdown_menu_content>
        </.dropdown_menu>
      </.button_group>
    </div>
    """
  end
end
