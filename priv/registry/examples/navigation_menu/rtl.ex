defmodule MojaUI.Examples.NavigationMenu.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The list starts at the right and panels follow.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex min-h-56 w-full items-start justify-center">
      <.navigation_menu id={"#{@id}-nav"} label="الأقسام">
        <.navigation_menu_list for={"#{@id}-nav"}>
          <.navigation_menu_item for={"#{@id}-nav"} value="help">
            <.navigation_menu_trigger for={"#{@id}-nav"} value="help">
              {"المساعدة"}
            </.navigation_menu_trigger>
            <.navigation_menu_content for={"#{@id}-nav"} value="help">
              <ul class="grid w-48 gap-1">
                <li>
                  <.navigation_menu_link for={"#{@id}-nav"} href="#faq">{"الأسئلة الشائعة"}</.navigation_menu_link>
                </li>
                <li>
                  <.navigation_menu_link for={"#{@id}-nav"} href="#contact">{"اتصل بنا"}</.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
        </.navigation_menu_list>
      </.navigation_menu>
    </div>
    """
  end
end
