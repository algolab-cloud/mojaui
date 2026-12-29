defmodule MojaUI.Examples.TimeChart.Totals do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.TimeChart

  def title, do: dgettext("examples", "A total on every column")

  def description,
    do: dgettext("examples", "For a chart with few columns, the total stands on each.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.time_chart
        id={"#{@id}-chart"}
        animate
        framed
        values="totals"
        height={150}
        max={32}
        title={dgettext("examples", "New customers this week")}
        x_label={dgettext("examples", "Day")}
        series={[%{name: dgettext("examples", "Customers"), color: "chart-3"}]}
        data={[
          %{label: dgettext("examples", "Mon"), values: [12]},
          %{label: dgettext("examples", "Tue"), values: [18]},
          %{label: dgettext("examples", "Wed"), values: [9]},
          %{label: dgettext("examples", "Thu"), values: [22]},
          %{label: dgettext("examples", "Fri"), values: [27]}
        ]}
      />
    </div>
    """
  end
end
