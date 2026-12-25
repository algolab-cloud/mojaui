defmodule MojaUI.Examples.FunnelChart.LargeNumbers do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FunnelChart

  def title, do: dgettext("examples", "Large numbers")

  def description,
    do:
      dgettext(
        "examples",
        "Where the stages are too narrow for their numbers, the numbers stand in a list under the drawing."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full items-start gap-8 p-6 md:grid-cols-[2fr_1fr]">
      <.funnel_chart
        :for={part <- ["wide", "narrow"]}
        id={"#{@id}-#{part}"}
        label={dgettext("examples", "Money from billed to received")}
        stages={[
          %{label: dgettext("examples", "Billed"), value: 1_248_500_000, color: "chart-1"},
          %{label: dgettext("examples", "Due by now"), value: 934_200_000, color: "chart-2"},
          %{label: dgettext("examples", "Promised"), value: 611_750_000, color: "chart-3"},
          %{label: dgettext("examples", "Received"), value: 548_900_000, color: "chart-4"}
        ]}
      />
    </div>
    """
  end
end
