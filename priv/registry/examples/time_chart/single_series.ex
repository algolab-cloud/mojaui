defmodule MojaUI.Examples.TimeChart.SingleSeries do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.TimeChart

  def title, do: dgettext("examples", "One series, framed")

  def description,
    do: dgettext("examples", "One series in a frame.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.time_chart
        id={"#{@id}-chart"}
        framed
        height={140}
        title={dgettext("examples", "New customers this week")}
        x_label={dgettext("examples", "Day")}
        series={[%{name: dgettext("examples", "Customers"), color: "chart-1"}]}
        data={[
          %{label: dgettext("examples", "Mon"), values: [12]},
          %{label: dgettext("examples", "Tue"), values: [18]},
          %{label: dgettext("examples", "Wed"), values: [9]},
          %{label: dgettext("examples", "Thu"), values: [22]},
          %{label: dgettext("examples", "Fri"), values: [27]},
          %{label: dgettext("examples", "Sat"), values: [14]},
          %{label: dgettext("examples", "Sun"), values: [6]}
        ]}
      />
    </div>
    """
  end
end
