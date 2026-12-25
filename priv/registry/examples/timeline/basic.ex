defmodule MojaUI.Examples.Timeline.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Timeline

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A case history")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "What happened on a case, newest or oldest first as you give it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.timeline id="timeline-basic" label={dgettext("examples", "Case history")}>
        <.timeline_item
          at={~N[2026-12-22 14:05:00]}
          today={~D[2026-12-22]}
          icon="phone"
          title={dgettext("examples", "Call answered")}
        >
          {dgettext("examples", "Asked when the water comes back.")}
        </.timeline_item>
        <.timeline_item
          at={~N[2026-12-22 09:30:00]}
          today={~D[2026-12-22]}
          icon="mail"
          title={dgettext("examples", "Message sent")}
        >
          {dgettext("examples", "The repair starts today.")}
        </.timeline_item>
        <.timeline_item
          at={~N[2026-12-21 16:48:00]}
          today={~D[2026-12-22]}
          icon="circle-alert"
          title={dgettext("examples", "Burst pipe reported")}
        />
        <.timeline_item
          at={~D[2026-12-18]}
          today={~D[2026-12-22]}
          icon="circle-check"
          title={dgettext("examples", "Account opened")}
        />
      </.timeline>
    </div>
    """
  end
end
