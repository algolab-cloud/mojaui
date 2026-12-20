defmodule MojaUI.Examples.Chart.Bar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Calls per day")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-2xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Calls per day")}
        headers={[dgettext("examples", "Day"), dgettext("examples", "Calls")]}
        rows={[
          [dgettext("examples", "Mon"), 12],
          [dgettext("examples", "Tue"), 18],
          [dgettext("examples", "Wed"), 9],
          [dgettext("examples", "Thu"), 22],
          [dgettext("examples", "Fri"), 27]
        ]}
        options={
          %{
            tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
            xAxis: %{
              type: "category",
              data: [
                dgettext("examples", "Mon"),
                dgettext("examples", "Tue"),
                dgettext("examples", "Wed"),
                dgettext("examples", "Thu"),
                dgettext("examples", "Fri")
              ]
            },
            yAxis: %{type: "value"},
            series: [
              %{
                name: dgettext("examples", "Calls"),
                type: "bar",
                data: [12, 18, 9, 22, 27],
                barMaxWidth: 36,
                itemStyle: %{borderRadius: [4, 4, 0, 0]}
              }
            ]
          }
        }
      />
    </div>
    """
  end
end
