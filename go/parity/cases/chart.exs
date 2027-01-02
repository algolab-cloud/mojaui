defmodule Parity.Cases.Chart do
  use Parity.Cases
  import MojaUI.Components.Chart

  def cases do
    assigns = %{}

    [
      {"minimal",
       ~H"""
       <.chart
         id="ch-min"
         label="Calls"
         options={%{series: [%{type: "bar", data: [1, 2, 3]}]}}
       />
       """},
      {"canvas with looks and table",
       ~H"""
       <.chart
         id="ch-full"
         label="Monthly revenue"
         renderer="canvas"
         fill="gradient"
         stroke="flowing"
         glow
         dots="halo"
         reveal="sweep"
         highlight
         trace
         legend="top"
         legend_shape="ring"
         tooltip="glass"
         background="grid"
         brush
         group="sales"
         on_select="pick"
         headers={["Month", "Direct", "Partner"]}
         rows={[["Jan", 12, nil], ["Feb", 18, 5]]}
         options={
           %{
             xAxis: %{type: "category", data: ["Jan", "Feb"]},
             yAxis: %{type: "value"},
             series: [
               %{
                 name: "Direct",
                 type: "line",
                 data: [12, 18],
                 fill: "hatched",
                 stroke: "dashed",
                 dots: "square"
               },
               %{name: "Partner", type: "line", data: [nil, 5]}
             ]
           }
         }
         class="h-80"
         data-kind="summary"
       />
       """},
      {"loading with dots background",
       ~H"""
       <.chart
         id="ch-load"
         label="Pending metrics"
         loading
         background="dots"
         tooltip="inverse"
         legend="none"
         legend_shape="bar"
         options={%{}}
       />
       """},
      {"background lines",
       ~H"""
       <.chart
         id="ch-lines"
         label="Lines background"
         background="lines"
         reveal="edges"
         legend="start"
         legend_shape="square"
         tooltip="none"
         options={%{}}
       />
       """},
      {"background checks",
       ~H"""
       <.chart
         id="ch-checks"
         label="Checks background"
         background="checks"
         fill="blocks"
         dots="diamond"
         reveal="up"
         legend="end"
         options={%{}}
       />
       """},
      {"empty table",
       ~H"""
       <.chart
         id="ch-empty-table"
         label="Empty"
         headers={[]}
         rows={[]}
         options={%{}}
       />
       """}
    ]
  end
end
