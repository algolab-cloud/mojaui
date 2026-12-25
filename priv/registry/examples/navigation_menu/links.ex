defmodule MojaUI.Examples.NavigationMenu.Links do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu

  def title, do: dgettext("examples", "With LiveView links")

  def description,
    do:
      dgettext(
        "examples",
        "A link takes patch, navigate or href. The current one is marked for screen readers."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center">
      <.navigation_menu id={"#{@id}-nav"} label={dgettext("examples", "Sections")}>
        <.navigation_menu_list for={"#{@id}-nav"}>
          <.navigation_menu_item
            :for={
              {value, label, current} <- [
                {"overview", dgettext("examples", "Overview"), true},
                {"orders", dgettext("examples", "Orders"), false},
                {"help", dgettext("examples", "Help"), false}
              ]
            }
            for={"#{@id}-nav"}
            value={value}
          >
            <.navigation_menu_link
              for={"#{@id}-nav"}
              href={"##{value}"}
              current={current}
              class={navigation_menu_trigger_style()}
            >{label}</.navigation_menu_link>
          </.navigation_menu_item>
        </.navigation_menu_list>
      </.navigation_menu>
    </div>
    """
  end
end
