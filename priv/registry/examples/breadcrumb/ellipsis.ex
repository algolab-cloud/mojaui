defmodule MojaUI.Examples.Breadcrumb.Ellipsis do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb
  import MojaUI.Components.DropdownMenu

  def title, do: dgettext("examples", "With an ellipsis and a menu")

  def description,
    do: dgettext("examples", "Levels left out, opened from a menu.")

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
            <.dropdown_menu id="breadcrumb-levels" class="flex items-center">
              <.dropdown_menu_trigger>
                <button
                  type="button"
                  id="breadcrumb-levels-button"
                  class="flex items-center gap-1 rounded-md hover:text-foreground"
                >
                  <.breadcrumb_ellipsis
                    class="size-4"
                    label={dgettext("examples", "Show hidden levels")}
                  />
                </button>
              </.dropdown_menu_trigger>
              <.dropdown_menu_content align="start">
                <.dropdown_menu_item href="#">
                  {dgettext("examples", "Documentation")}
                </.dropdown_menu_item>
                <.dropdown_menu_item href="#">{dgettext("examples", "Themes")}</.dropdown_menu_item>
                <.dropdown_menu_item href="#">{dgettext("examples", "GitHub")}</.dropdown_menu_item>
              </.dropdown_menu_content>
            </.dropdown_menu>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Components")}</.breadcrumb_link>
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
