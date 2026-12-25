defmodule MojaUI.Examples.DropdownMenu.Submenu do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenuExtras

  def title, do: dgettext("examples", "Submenu")

  def description,
    do: dgettext("examples", "An item that opens a second menu.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.dropdown_menu id="menu-submenu">
        <.dropdown_menu_trigger>
          <.button variant="outline">{dgettext("examples", "Actions")}</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-52">
          <.dropdown_menu_item>{dgettext("examples", "Assign to me")}</.dropdown_menu_item>
          <.dropdown_menu_sub>
            <.dropdown_menu_sub_trigger>{dgettext("examples", "Move to")}</.dropdown_menu_sub_trigger>
            <.dropdown_menu_sub_content class="w-44">
              <.dropdown_menu_item>{dgettext("examples", "Sales")}</.dropdown_menu_item>
              <.dropdown_menu_item>{dgettext("examples", "Support")}</.dropdown_menu_item>
            </.dropdown_menu_sub_content>
          </.dropdown_menu_sub>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>{dgettext("examples", "Archive")}</.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
