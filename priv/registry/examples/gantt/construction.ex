defmodule MojaUI.Examples.Gantt.Construction do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Gantt

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Planned and real")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "A building plan in months. The thin line under a bar is the first plan; a task that ends later is marked."
      )

  defp task(id, label, from, to, planned, more) do
    Map.merge(%{id: id, label: label, start: from, end: to, planned: planned}, Map.new(more))
  end

  defp tasks do
    [
      %{
        id: "ground",
        label: dgettext("examples", "Ground"),
        who: "",
        children: [
          task(
            "clear",
            dgettext("examples", "Clear the site"),
            ~D[2026-05-04],
            ~D[2026-05-22],
            {~D[2026-05-04], ~D[2026-05-22]},
            progress: 100,
            who: dgettext("examples", "Team A")
          ),
          task(
            "footing",
            dgettext("examples", "Foundations"),
            ~D[2026-05-25],
            ~D[2026-07-10],
            {~D[2026-05-25], ~D[2026-06-26]},
            progress: 100,
            after: ["clear"],
            who: dgettext("examples", "Team A")
          )
        ]
      },
      %{
        id: "shell",
        label: dgettext("examples", "Building"),
        who: "",
        children: [
          task(
            "walls",
            dgettext("examples", "Walls"),
            ~D[2026-07-13],
            ~D[2026-09-11],
            {~D[2026-06-29], ~D[2026-08-28]},
            progress: 70,
            after: ["footing"],
            tone: "chart-2",
            who: dgettext("examples", "Team B")
          ),
          task(
            "roof",
            dgettext("examples", "Roof"),
            ~D[2026-09-14],
            ~D[2026-10-09],
            {~D[2026-08-31], ~D[2026-10-09]},
            progress: 0,
            after: ["walls"],
            tone: "chart-2",
            who: dgettext("examples", "Team B")
          ),
          %{
            id: "dry",
            label: dgettext("examples", "Roof closed"),
            start: ~D[2026-10-12],
            milestone: true,
            after: ["roof"],
            tone: "chart-2",
            who: ""
          }
        ]
      },
      %{
        id: "inside",
        label: dgettext("examples", "Inside"),
        who: "",
        children: [
          task(
            "pipes",
            dgettext("examples", "Water and power"),
            ~D[2026-10-13],
            ~D[2026-11-20],
            {~D[2026-10-12], ~D[2026-11-20]},
            after: ["dry"],
            tone: "chart-3",
            who: dgettext("examples", "Team C")
          ),
          task(
            "floors",
            dgettext("examples", "Floors and paint"),
            ~D[2026-11-23],
            ~D[2026-12-18],
            {~D[2026-11-23], ~D[2026-12-18]},
            after: ["pipes"],
            tentative: true,
            tone: "chart-3",
            who: dgettext("examples", "Team C")
          )
        ]
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.gantt
        id="gantt-construction"
        label={dgettext("examples", "A school kitchen")}
        tasks={tasks()}
        scale="month"
        size="lg"
        today={~D[2026-08-19]}
        scroll_to="start"
        baseline
        class="max-h-[30rem]"
      >
        <:col :let={row} label={dgettext("examples", "Who")} width="5rem">{row.task[:who]}</:col>
        <:col :let={row} label={dgettext("examples", "Done")} width="4rem" class="text-end">
          {row.progress && "#{row.progress}%"}
        </:col>
      </.gantt>
    </div>
    """
  end
end
