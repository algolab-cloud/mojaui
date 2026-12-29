defmodule MojaUI.Examples.Gantt.Compact do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Gantt

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Small, for a glance")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Low rows, full colours and names beside the bars, over a year in quarters."
      )

  defp tasks do
    [
      {"t1", dgettext("examples", "New website"), ~D[2026-01-12], ~D[2026-04-17], 100, "chart-1"},
      {"t2", dgettext("examples", "Second shop"), ~D[2026-03-02], ~D[2026-08-28], 60, "chart-3"},
      {"t3", dgettext("examples", "Delivery by bicycle"), ~D[2026-06-01], ~D[2026-09-25], 25,
       "chart-2"},
      {"t4", dgettext("examples", "Staff training"), ~D[2026-08-03], ~D[2026-11-13], nil,
       "chart-5"},
      {"t5", dgettext("examples", "Solar roof"), ~D[2026-10-05], ~D[2026-12-18], nil, "chart-4"}
    ]
    |> Enum.map(fn {id, label, from, to, progress, tone} ->
      %{
        id: id,
        label: label,
        start: from,
        end: to,
        progress: progress,
        tone: tone,
        tentative: id == "t5"
      }
    end)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.gantt
        id="gantt-compact"
        label={dgettext("examples", "This year")}
        tasks={tasks()}
        scale="quarter"
        size="sm"
        variant="solid"
        today={~D[2026-07-08]}
        scroll_to="start"
        name_width="11rem"
      />
    </div>
    """
  end
end
