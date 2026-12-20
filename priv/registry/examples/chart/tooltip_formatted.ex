defmodule MojaUI.Examples.Chart.TooltipFormatted do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Tooltip with formatted values")

  @impl true
  def render(assigns) do
    months = [
      dgettext("examples", "Jan"),
      dgettext("examples", "Feb"),
      dgettext("examples", "Mar"),
      dgettext("examples", "Apr"),
      dgettext("examples", "May"),
      dgettext("examples", "Jun")
    ]

    series = [
      {dgettext("examples", "Desktop"), [1860, 3050, 2370, 730, 2090, 2140]},
      {dgettext("examples", "Mobile"), [800, 2000, 1200, 1900, 1300, 1400]}
    ]

    x_label = dgettext("examples", "Month")

    assigns =
      assign(assigns,
        headers: [x_label | Enum.map(series, &elem(&1, 0))],
        rows:
          months
          |> Enum.with_index()
          |> Enum.map(fn {month, i} ->
            [month | Enum.map(series, fn {_, v} -> Enum.at(v, i) end)]
          end),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}, valueKind: "compact"},
          xAxis: %{type: "category", data: months},
          yAxis: %{type: "value", axisLabel: %{formatterKind: "compact"}},
          legend: %{bottom: 0},
          grid: %{bottom: 40},
          series:
            Enum.map(series, fn {name, values} ->
              %{
                name: name,
                type: "bar",
                data: values,
                barMaxWidth: 28,
                stack: "total",
                itemStyle: %{borderColor: "var(--background)", borderWidth: 1}
              }
            end)
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Visitors by device, in thousands")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
