defmodule MojaUI.Examples.Gantt.Project do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Gantt

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A small project")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Tasks in three parts, with progress and what waits for what. One task starts too early."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, scale: "week", chosen: nil)}

  @impl true
  def handle_event("scale", %{"value" => scale}, socket),
    do: {:noreply, assign(socket, scale: scale)}

  def handle_event("choose", %{"value" => task}, socket),
    do: {:noreply, assign(socket, chosen: task)}

  defp tasks do
    [
      %{
        id: "plan",
        label: dgettext("examples", "Planning"),
        children: [
          %{
            id: "ask",
            label: dgettext("examples", "Ask the readers"),
            start: ~D[2026-09-28],
            end: ~D[2026-10-06],
            progress: 100
          },
          %{
            id: "budget",
            label: dgettext("examples", "Budget"),
            start: ~D[2026-10-07],
            end: ~D[2026-10-09],
            progress: 100,
            after: ["ask"]
          },
          %{
            id: "go",
            label: dgettext("examples", "Go-ahead"),
            start: ~D[2026-10-12],
            milestone: true,
            after: ["budget"]
          }
        ]
      },
      %{
        id: "rooms",
        label: dgettext("examples", "Rooms"),
        children: [
          %{
            id: "paint",
            label: dgettext("examples", "Paint the walls"),
            start: ~D[2026-10-13],
            end: ~D[2026-10-20],
            progress: 40,
            after: ["go"],
            tone: "chart-3"
          },
          %{
            id: "shelves",
            label: dgettext("examples", "Put up the shelves"),
            start: ~D[2026-10-19],
            end: ~D[2026-10-28],
            progress: 0,
            after: ["paint"],
            tone: "chart-3"
          },
          %{
            id: "light",
            label: dgettext("examples", "New lamps"),
            start: ~D[2026-10-26],
            end: ~D[2026-10-30],
            after: ["paint"],
            tentative: true,
            tone: "chart-3"
          }
        ]
      },
      %{
        id: "opening",
        label: dgettext("examples", "Opening"),
        children: [
          %{
            id: "books",
            label: dgettext("examples", "Bring in the books"),
            start: ~D[2026-11-02],
            end: ~D[2026-11-10],
            after: ["shelves", "light"],
            tone: "chart-5"
          },
          %{
            id: "invite",
            label: dgettext("examples", "Invitations"),
            start: ~D[2026-10-22],
            end: ~D[2026-10-27],
            after: ["go"],
            tone: "chart-5"
          },
          %{
            id: "open",
            label: dgettext("examples", "Doors open"),
            start: ~D[2026-11-14],
            milestone: true,
            after: ["books", "invite"],
            tone: "chart-5"
          }
        ]
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.gantt
        id="gantt-project"
        label={dgettext("examples", "A new reading room")}
        tasks={tasks()}
        scale={@scale}
        today={~D[2026-10-16]}
        on_scale_change="scale"
        value={@chosen}
        on_select="choose"
        target={@myself}
      />
    </div>
    """
  end
end
