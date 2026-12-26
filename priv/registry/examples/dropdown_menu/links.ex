defmodule MojaUI.Examples.DropdownMenu.Links do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Links")

  def description,
    do: dgettext("examples", "Items that navigate are real links.")

  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.dropdown_menu id="links-menu">
        <.dropdown_menu_trigger>
          <.button variant="outline" id="links-menu-button">
            {dgettext("examples", "Go to")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content>
          <.dropdown_menu_item navigate="/">{dgettext("examples", "Home")}</.dropdown_menu_item>
          <.dropdown_menu_item navigate="/components/icon">
            {dgettext("examples", "Icon docs")}
          </.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item href="/r/registry.json">
            {dgettext("examples", "Registry file")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
