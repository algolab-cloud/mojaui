defmodule MojaUI.Examples.Breadcrumb.Dropdown do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With a menu")

  def description,
    do: dgettext("examples", "A level that opens a menu of its sibling pages.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.breadcrumb>
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.dropdown_menu id="breadcrumb-dropdown-menu">
              <.dropdown_menu_trigger>
                <button
                  type="button"
                  id="breadcrumb-dropdown-button"
                  class="flex items-center gap-1 rounded-md hover:text-foreground"
                >
                  {dgettext("examples", "Components")} <.icon name="chevron-down" class="size-3.5" />
                </button>
              </.dropdown_menu_trigger>
              <.dropdown_menu_content align="start">
                <.dropdown_menu_item href="#">{dgettext("examples", "Guides")}</.dropdown_menu_item>
                <.dropdown_menu_item href="#">{dgettext("examples", "Blocks")}</.dropdown_menu_item>
                <.dropdown_menu_item href="#">{dgettext("examples", "Charts")}</.dropdown_menu_item>
              </.dropdown_menu_content>
            </.dropdown_menu>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_page>{dgettext("examples", "Breadcrumb")}</.breadcrumb_page>
          </.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>
    </div>
    """
  end
end
