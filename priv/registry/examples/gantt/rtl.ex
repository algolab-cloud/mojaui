defmodule MojaUI.Examples.Gantt.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Gantt

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Right to left")

  @impl MojaUIDocs.Example
  def description, do: dgettext("examples", "Time runs from right to left.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, tasks: tasks())}

  @impl true
  def handle_event("change", params, socket),
    do: {:noreply, update(socket, :tasks, &put_change(&1, params))}

  defp tasks do
    [
      %{
        id: "garden",
        label: dgettext("examples", "Garden"),
        children: [
          %{
            id: "dig",
            label: dgettext("examples", "Dig the beds"),
            start: ~D[2026-10-05],
            end: ~D[2026-10-14],
            progress: 60
          },
          %{
            id: "plant",
            label: dgettext("examples", "Plant the trees"),
            start: ~D[2026-10-19],
            end: ~D[2026-10-30],
            after: ["dig"],
            tone: "chart-3"
          },
          %{
            id: "water",
            label: dgettext("examples", "First watering"),
            start: ~D[2026-10-31],
            milestone: true,
            after: ["plant"],
            tone: "chart-3"
          }
        ]
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full">
      <.gantt
        id="gantt-rtl"
        label={dgettext("examples", "Garden")}
        tasks={@tasks}
        today={~D[2026-10-12]}
        scroll_to="start"
        on_change="change"
        target={@myself}
      />
    </div>
    """
  end
end
