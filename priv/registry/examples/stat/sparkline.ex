defmodule MojaUI.Examples.Stat.Sparkline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stat

  def title, do: dgettext("examples", "Sparkline on its own")

  def description,
    do: dgettext("examples", "A small line chart without axes.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <div class="flex items-center gap-4 text-sm">
        <span class="w-32 text-muted-foreground">{dgettext("examples", "With area")}</span>
        <.sparkline
          id={"#{@id}-area"}
          points={[3, 5, 4, 8, 6, 9, 12]}
          width={160}
          label={dgettext("examples", "Rising, from 3 to 12")}
          class="text-chart-1"
        />
      </div>
      <div class="flex items-center gap-4 text-sm">
        <span class="w-32 text-muted-foreground">{dgettext("examples", "Line only")}</span>
        <.sparkline
          id={"#{@id}-line"}
          points={[9, 7, 8, 4, 5, 2]}
          width={160}
          area={false}
          label={dgettext("examples", "Falling, from 9 to 2")}
          class="text-destructive"
        />
      </div>
    </div>
    """
  end
end
