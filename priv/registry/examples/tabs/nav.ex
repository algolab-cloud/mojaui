defmodule MojaUI.Examples.Tabs.Nav do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Links that change the URL")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Tab-shaped links for pages with their own address.")

  # Each link patches the URL (`?section=…`). The example route passes the
  # query to the example as `params`; the current link gets aria-current.
  @impl true
  def render(assigns) do
    assigns = assign(assigns, :section, section(assigns[:params]))

    ~H"""
    <div id={@id} class="flex flex-col gap-4">
      <.nav_tabs id="tabs-nav" label={dgettext("examples", "Settings")} value={@section}>
        <:item value="profile" patch="?section=profile">{dgettext("examples", "Profile")}</:item>
        <:item value="billing" patch="?section=billing">{dgettext("examples", "Billing")}</:item>
        <:item value="team" patch="?section=team">{dgettext("examples", "Team")}</:item>
      </.nav_tabs>
      <p id="tabs-nav-section" class="text-sm text-muted-foreground">
        {dgettext("examples", "Section: %{name}", name: @section)}
      </p>
    </div>
    """
  end

  defp section(%{"section" => s}) when s in ~w(profile billing team), do: s
  defp section(_params), do: "profile"
end
