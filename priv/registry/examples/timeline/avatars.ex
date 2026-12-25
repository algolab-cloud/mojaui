defmodule MojaUI.Examples.Timeline.Avatars do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Timeline

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Who did what")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Each entry shows who did it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.timeline id="timeline-avatars" label={dgettext("examples", "Team activity")}>
        <.timeline_item
          at={~N[2026-12-22 11:20:00]}
          today={~D[2026-12-22]}
          title={dgettext("examples", "A colleague closed the ticket")}
        >
          <:avatar>
            <.avatar size="default">
              <.avatar_fallback>{"AM"}</.avatar_fallback>
            </.avatar>
          </:avatar>
          {dgettext("examples", "The part was replaced and tested.")}
        </.timeline_item>
        <.timeline_item
          at={~N[2026-12-22 08:02:00]}
          today={~D[2026-12-22]}
          title={dgettext("examples", "A colleague added a note")}
        >
          <:avatar>
            <.avatar size="default">
              <.avatar_fallback>{"JK"}</.avatar_fallback>
            </.avatar>
          </:avatar>
          {dgettext("examples", "Please call before visiting.")}
        </.timeline_item>
      </.timeline>
    </div>
    """
  end
end
