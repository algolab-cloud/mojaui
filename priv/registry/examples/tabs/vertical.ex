defmodule MojaUI.Examples.Tabs.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Vertical, manual activation")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Tabs down the side.")

  # Up and Down move focus; Enter or Space selects. Integrations is disabled.
  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.tabs id="tabs-vertical" value="general" orientation="vertical" activation="manual">
        <.tabs_list for="tabs-vertical" label={dgettext("examples", "Preferences")}>
          <.tabs_trigger for="tabs-vertical" value="general">
            {dgettext("examples", "General")}
          </.tabs_trigger>
          <.tabs_trigger for="tabs-vertical" value="security">
            {dgettext("examples", "Security")}
          </.tabs_trigger>
          <.tabs_trigger for="tabs-vertical" value="integrations" disabled>
            {dgettext("examples", "Integrations")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content for="tabs-vertical" value="general" class="text-sm" selected>
          {dgettext("examples", "Choose your language, time zone and the page you start on.")}
        </.tabs_content>
        <.tabs_content for="tabs-vertical" value="security" class="text-sm">
          {dgettext("examples", "Manage passkeys, signed-in sessions and recovery codes.")}
        </.tabs_content>
        <.tabs_content for="tabs-vertical" value="integrations" class="text-sm">
          {dgettext("examples", "Connect your calendar and chat apps.")}
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
