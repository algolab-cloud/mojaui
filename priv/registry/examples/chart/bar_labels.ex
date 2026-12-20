defmodule MojaUI.Examples.Chart.BarLabels do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar with labels")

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

    series = [{dgettext("examples", "Visitors"), [186, 305, 237, 73, 209, 214]}]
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
          tooltip: %{trigger: "item"},
          xAxis: %{type: "category", data: months},
          yAxis: %{type: "value", splitLine: %{show: false}},
          series:
            Enum.map(series, fn {name, values} ->
              %{
                name: name,
                type: "bar",
                data: values,
                barMaxWidth: 32,
                itemStyle: %{borderRadius: [4, 4, 0, 0]},
                label: %{show: true, position: "top", color: "var(--foreground)"}
              }
            end)
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Visitors per month, labelled")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
