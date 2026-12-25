defmodule MojaUI.Examples.Timeline.Compact do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Timeline

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Short lines only")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "One short line for each entry.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.timeline id="timeline-compact" label={dgettext("examples", "Sign-ins")}>
        <.timeline_item at={~N[2026-12-22 07:58:00]} today={~D[2026-12-22]}>
          {dgettext("examples", "Signed in on a phone")}
        </.timeline_item>
        <.timeline_item at={~N[2026-12-21 18:03:00]} today={~D[2026-12-22]}>
          {dgettext("examples", "Signed out")}
        </.timeline_item>
        <.timeline_item at={~N[2026-12-21 08:11:00]} today={~D[2026-12-22]}>
          {dgettext("examples", "Signed in on a computer")}
        </.timeline_item>
      </.timeline>
    </div>
    """
  end
end
