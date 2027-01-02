defmodule Parity.Cases.FilterChip do
  use Parity.Cases
  import MojaUI.Components.FilterChip

  def cases do
    assigns = %{}

    [
      {"chip inactive", ~H|<.filter_chip label="Status" />|},
      {"chip active with value",
       ~H|<.filter_chip label="Status" value="Paid" active class="px-4" />|},
      {"chip disabled", ~H|<.filter_chip label="Status" disabled />|},
      {"active filters empty", ~H|<.active_filters id="af" />|},
      {"active filters count only", ~H|<.active_filters id="af" count={0} />|},
      {"active filters no clear path",
       ~H|<.active_filters id="af" filters={[{"Status", "Open", "?s=open"}]} />|}
    ]
  end
end
