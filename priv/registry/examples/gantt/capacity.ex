defmodule MojaUI.Examples.Gantt.Capacity do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Gantt

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Who is free")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Several bars on one row for each person. Work that overlaps stands under each other."
      )

  defp job(id, label, from, to, tone, more \\ []) do
    Map.merge(%{id: id, label: label, start: from, end: to, tone: tone}, Map.new(more))
  end

  defp people do
    kitchen = dgettext("examples", "Kitchen")
    stairs = dgettext("examples", "Stairs")
    garden = dgettext("examples", "Garden wall")
    leave = dgettext("examples", "Leave")

    [
      %{
        id: "p1",
        label: dgettext("examples", "Carpenter 1"),
        days: 9,
        bars: [
          job("p1-a", stairs, ~D[2026-10-05], ~D[2026-10-09], "chart-1"),
          job("p1-b", kitchen, ~D[2026-10-12], ~D[2026-10-15], "chart-3")
        ]
      },
      %{
        id: "p2",
        label: dgettext("examples", "Carpenter 2"),
        days: 13,
        bars: [
          job("p2-a", kitchen, ~D[2026-10-05], ~D[2026-10-13], "chart-3"),
          job("p2-b", stairs, ~D[2026-10-12], ~D[2026-10-16], "chart-1"),
          job("p2-c", garden, ~D[2026-10-19], ~D[2026-10-21], "chart-2", tentative: true)
        ]
      },
      %{
        id: "p3",
        label: dgettext("examples", "Mason"),
        days: 6,
        bars: [
          job("p3-a", leave, ~D[2026-10-05], ~D[2026-10-08], "muted"),
          job("p3-b", garden, ~D[2026-10-09], ~D[2026-10-16], "chart-2")
        ]
      },
      %{
        id: "p4",
        label: dgettext("examples", "Painter"),
        days: 0,
        bars: []
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.gantt
        id="gantt-capacity"
        label={dgettext("examples", "Work in October")}
        tasks={people()}
        scale="day"
        from={~D[2026-10-05]}
        to={~D[2026-10-30]}
        today={~D[2026-10-07]}
        holidays={[~D[2026-10-20]]}
        scroll_to="start"
        name_label={dgettext("examples", "Person")}
        name_width="15rem"
      >
        <:name :let={row}>
          <span class="flex items-center justify-between gap-2">
            <span class="truncate">{row.task.label}</span>
            <span class={[
              "text-xs tabular-nums",
              if(row.task.days > 10,
                do: "font-medium text-destructive",
                else: "text-muted-foreground"
              )
            ]}>
              {dgettext("examples", "%{days} of 10 days", days: row.task.days)}
            </span>
          </span>
        </:name>
      </.gantt>
    </div>
    """
  end
end
