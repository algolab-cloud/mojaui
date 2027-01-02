defmodule Parity.Cases.TimeChart do
  use Parity.Cases
  import MojaUI.Components.TimeChart

  def cases do
    assigns = %{}

    [
      {"h2 with note and cap",
       ~H"""
       <.time_chart
         id="tc-1"
         title="Orders"
         title_tag="h2"
         x_label="Day"
         note="Count"
         framed
         height={200}
         max={50}
         every={2}
         series={[
           %{name: "Direct", color: "primary"},
           %{name: "Partner", color: "success"},
           %{name: "Refund", color: "destructive", hatch: true}
         ]}
         data={[
           %{label: "Mon", values: [10, 5, 2]},
           %{label: "Tue", values: [0, 0, 0]},
           %{label: "Wed", values: [15, 8, 1]}
         ]}
         cap={%{value: 30, label: "Limit 30"}}
         class="mt-2"
         data-kind="summary"
       />
       """},
      {"h4 decimals missing and negative",
       ~H"""
       <.time_chart
         title="Balance"
         title_tag="h4"
         x_label="Month"
         series={[
           %{name: "In", color: "chart-4"},
           %{name: "Out", color: "chart-5"}
         ]}
         data={[
           %{label: "Jan", values: [1200.5, nil]},
           %{label: "Feb", values: [-5, 3.25]},
           %{label: "Mar", values: [1000.0]}
         ]}
       />
       """},
      {"hover panel with one series",
       ~H"""
       <.time_chart
         id="tc-hover"
         title="Load"
         x_label="Hour"
         values="hover"
         hover="dim"
         animate
         series={[%{name: "CPU", color: "chart-2"}]}
         data={[
           %{label: "01", values: [10]},
           %{label: "02", values: [20]}
         ]}
       />
       """},
      {"totals with zero column",
       ~H"""
       <.time_chart
         id="tc-totals"
         title="Tickets"
         x_label="Day"
         values="totals"
         series={[%{name: "Open", color: "unknown"}]}
         data={[
           %{label: "A", values: [0]},
           %{label: "B", values: [4]}
         ]}
       />
       """},
      {"empty data",
       ~H"""
       <.time_chart
         title="Empty"
         x_label="Day"
         series={[%{name: "Calls", color: "chart-1"}]}
         data={[]}
       />
       """}
    ]
  end
end
