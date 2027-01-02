defmodule Parity.Cases.FunnelChart do
  use Parity.Cases
  import MojaUI.Components.FunnelChart

  def cases do
    assigns = %{}

    [
      {"empty", ~H|<.funnel_chart id="f0" stages={[]} />|},
      {"zero first", ~H|<.funnel_chart id="f0" stages={[%{label: "A", value: 0}]} />|},
      {"animate and missing",
       ~H"""
       <.funnel_chart
         id="f1"
         layers={2}
         gap={0}
         animate
         stages={[
           %{label: "Start", value: 1000},
           %{label: "Tiny", value: 2},
           %{label: "Missing", value: nil}
         ]}
       />
       """}
    ]
  end
end
