defmodule Parity.Cases.BarList do
  use Parity.Cases
  import MojaUI.Components.BarList

  def cases do
    assigns = %{}

    [
      {"no share and tones",
       ~H"""
       <.bar_list
         title="Channels"
         show_share={false}
         animate
         hover="dim"
         items={[
           %{label: "A", value: 1200, tone: "chart-2"},
           %{label: "B", value: 0, tone: "chart-3"},
           %{label: "C", value: -5, tone: "chart-4"},
           %{label: "D", value: nil, tone: "chart-5"}
         ]}
       />
       """},
      {"custom empty", ~H|<.bar_list title="Nothing" empty="Empty here" items={[]} />|},
      {"small share and decimal",
       ~H"""
       <.bar_list
         title="Small"
         items={[
           %{label: "Big", value: 1000},
           %{label: "Tiny", value: 1.5}
         ]}
       />
       """}
    ]
  end
end
