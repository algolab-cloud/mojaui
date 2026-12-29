defmodule MojaUI.Examples.CellChart.Bars do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CellChart

  def title, do: dgettext("examples", "A bar with a target")

  def description,
    do:
      dgettext(
        "examples",
        "The mark is the target. A bar on the wrong side of it loses its colour, and the words say it too."
      )

  def render(assigns) do
    ~H"""
    <dl
      id={@id}
      class="grid w-full max-w-md grid-cols-[auto_1fr] items-center gap-x-8 gap-y-4 p-6 text-sm"
    >
      <dt class="text-muted-foreground">{dgettext("examples", "Target reached")}</dt>
      <dd><.cell_bar value={86} max={100} target={75} tone="chart-3" /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Below the target")}</dt>
      <dd><.cell_bar value={52} max={100} target={75} tone="chart-3" /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Less is better")}</dt>
      <dd><.cell_bar value={52} max={100} target={75} good="under" tone="chart-3" /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Your own text")}</dt>
      <dd><.cell_bar value={1.2} max={2} display="TZS 1.2M" tone="primary" /></dd>
    </dl>
    """
  end
end
