defmodule Parity.Cases.Timeline do
  use Parity.Cases
  import MojaUI.Components.Timeline

  def cases do
    assigns = %{}

    [
      {"custom labels and animate",
       ~H"""
       <.timeline id="tl" label="Log" class="gap-1">
         <.timeline_item
           id="tl-1"
           at={~N[2026-03-05 09:04:00]}
           today={~D[2026-12-22]}
           day_label="Earlier"
           time_label="just now"
           animate
           title="Saved"
         >
           All good
         </.timeline_item>
       </.timeline>
       """},
      {"default label",
       ~H"""
       <.timeline id="tl2">
         <.timeline_item at={~D[2026-07-01]} today={~D[2026-12-22]} title="July entry" />
       </.timeline>
       """}
    ]
  end
end
