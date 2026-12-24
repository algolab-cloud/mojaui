defmodule MojaUI.Examples.DropdownMenu.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The menu reads from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex justify-center p-6">
      <.dropdown_menu id="menu-rtl">
        <.dropdown_menu_trigger>
          <.button variant="outline">{dgettext("examples", "Actions")}</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-52">
          <.dropdown_menu_item>
            <.icon name="user" />{dgettext("examples", "Profile")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="settings" />{dgettext("examples", "Settings")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
