defmodule MojaUI.Examples.DropdownMenu.Icons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Icons")

  def description,
    do: dgettext("examples", "An icon at the start of each item.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.dropdown_menu id="menu-icons">
        <.dropdown_menu_trigger>
          <.button variant="outline">{dgettext("examples", "Account")}</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-52">
          <.dropdown_menu_item>
            <.icon name="user" />{dgettext("examples", "Profile")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="credit-card" />{dgettext("examples", "Billing")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="settings" />{dgettext("examples", "Settings")}
          </.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>
            <.icon name="log-out" />{dgettext("examples", "Sign out")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
