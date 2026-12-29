defmodule MojaUI.Examples.Badge.Dot do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "With a dot")

  def description,
    do:
      dgettext(
        "examples",
        "A dot in the colour of the status; the pulsing one is for something live."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap gap-2">
      <.badge variant="success" dot="pulse">{dgettext("examples", "Online")}</.badge>
      <.badge variant="warning" dot="still">{dgettext("examples", "Waiting")}</.badge>
      <.badge variant="destructive-soft" dot="still">{dgettext("examples", "Offline")}</.badge>
      <.badge variant="outline" dot="still">{dgettext("examples", "Draft")}</.badge>
    </div>
    """
  end
end
