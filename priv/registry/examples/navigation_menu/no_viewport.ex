defmodule MojaUI.Examples.NavigationMenu.NoViewport do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Without a viewport")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Each panel opens under its own trigger.")

  # `viewport={false}`: each panel is its own box under its own trigger, and the
  # indicator marks the open trigger.
  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-64 w-full items-start justify-center">
      <.navigation_menu id="nav-plain" label={dgettext("examples", "Site")}>
        <.navigation_menu_list for="nav-plain" class="flex-wrap">
          <.navigation_menu_item for="nav-plain" value="guides">
            <.navigation_menu_trigger for="nav-plain" value="guides">
              {dgettext("examples", "Guides")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-plain" value="guides">
              <ul class="grid w-[200px] gap-1">
                <li :for={{title, href} <- guides()}>
                  <.navigation_menu_link for="nav-plain" href={href}>{title}</.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-plain" value="reference">
            <.navigation_menu_trigger for="nav-plain" value="reference">
              {dgettext("examples", "Reference")}
            </.navigation_menu_trigger>
            <.navigation_menu_content for="nav-plain" value="reference">
              <ul class="grid w-[260px] gap-1">
                <li :for={{title, href} <- reference()}>
                  <.navigation_menu_link for="nav-plain" href={href}>{title}</.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="nav-plain" value="changelog">
            <.navigation_menu_link
              for="nav-plain"
              href="#changelog"
              class={navigation_menu_trigger_style()}
            >
              {dgettext("examples", "Changelog")}
            </.navigation_menu_link>
          </.navigation_menu_item>
        </.navigation_menu_list>
        <.navigation_menu_indicator for="nav-plain" />
      </.navigation_menu>
    </div>
    """
  end

  defp guides do
    [
      {dgettext("examples", "Getting started"), "#getting-started"},
      {dgettext("examples", "Installation"), "#installation"},
      {dgettext("examples", "Theming"), "#theming"}
    ]
  end

  defp reference do
    [
      {dgettext("examples", "Components"), "#components"},
      {dgettext("examples", "Keyboard shortcuts"), "#shortcuts"},
      {dgettext("examples", "Browser support"), "#browsers"}
    ]
  end
end
