defmodule MojaUI.Examples.CellChart.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CellChart

  def title, do: dgettext("examples", "Each kind")

  def description,
    do:
      dgettext(
        "examples",
        "The number is always there as text, on the screen or for a screen reader."
      )

  def render(assigns) do
    ~H"""
    <dl
      id={@id}
      class="grid w-full max-w-md grid-cols-[auto_1fr] items-center gap-x-8 gap-y-4 p-6 text-sm"
    >
      <dt class="text-muted-foreground">{dgettext("examples", "Visits")}</dt>
      <dd>
        <.cell_line
          points={[12, 18, 15, nil, 22, 30, 28]}
          label={dgettext("examples", "Visits, last 7 days")}
        />
      </dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Budget used")}</dt>
      <dd><.cell_bar value={640} max={1000} /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Done")}</dt>
      <dd><.cell_ring value={45} /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Change")}</dt>
      <dd><.cell_change value={12.5} /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Quality")}</dt>
      <dd><.cell_score value={4} /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "Orders")}</dt>
      <dd><.cell_heat value={1240} max={1500} /></dd>
      <dt class="text-muted-foreground">{dgettext("examples", "No value")}</dt>
      <dd><.cell_ring value={nil} /></dd>
    </dl>
    """
  end
end
