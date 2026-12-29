defmodule MojaUI.Examples.NavigationMenu.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "In a panel, links with a title and a text can go up a little, or move their arrow."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center">
      <.navigation_menu id="nav-hover" label={dgettext("examples", "Sections")}>
        <.navigation_menu_list for="nav-hover">
          <.navigation_menu_item for="nav-hover" value="orders">
            <.navigation_menu_trigger for="nav-hover" value="orders">
              {dgettext("examples", "Orders")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-hover" value="orders">
              <ul class="grid w-72 gap-2">
                <li>
                  <.navigation_menu_link for="nav-hover" href="#lift" hover="lift">
                    <span class="font-medium">{dgettext("examples", "Overview")}</span>
                    <span class="text-muted-foreground">
                      {dgettext("examples", "Added to the main account")}
                    </span>
                  </.navigation_menu_link>
                </li>
                <li>
                  <.navigation_menu_link for="nav-hover" href="#nudge" hover="nudge">
                    <span class="flex items-center gap-1 font-medium">
                      {dgettext("examples", "Help")}
                      <.icon name="arrow-right" class="rtl:-scale-x-100" />
                    </span>
                  </.navigation_menu_link>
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
