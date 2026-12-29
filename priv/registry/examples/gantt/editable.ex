defmodule MojaUI.Examples.Gantt.Editable do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Gantt
  import MojaUI.Components.Icon

  @last ~D[2026-10-30]

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Change it by hand")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Move a bar, stretch its ends or set its progress. The server refuses what ends after 30 October."
      )

  # The tick shows that a bar in the hand survives the server's patches.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, tasks: tasks(), refused: nil)}

  @impl true
  def handle_event("change", %{"end" => last} = params, socket) do
    if last > Date.to_iso8601(@last) do
      {:noreply, assign(socket, refused: params["value"])}
    else
      {:noreply, socket |> update(:tasks, &put_change(&1, params)) |> assign(refused: nil)}
    end
  end

  # Something else changes while a bar is held.
  def handle_event("add", _params, socket) do
    extra = %{
      id: "extra",
      label: dgettext("examples", "Thank the helpers"),
      start: ~D[2026-10-29],
      end: ~D[2026-10-30]
    }

    {:noreply, update(socket, :tasks, &Enum.uniq_by(&1 ++ [extra], fn task -> task.id end))}
  end

  def handle_event("reset", _params, socket),
    do: {:noreply, assign(socket, tasks: tasks(), refused: nil)}

  defp tasks do
    [
      %{
        id: "menu",
        label: dgettext("examples", "Choose the menu"),
        start: ~D[2026-10-05],
        end: ~D[2026-10-08],
        progress: 100
      },
      %{
        id: "shop",
        label: dgettext("examples", "Buy the food"),
        start: ~D[2026-10-12],
        end: ~D[2026-10-16],
        progress: 50,
        after: ["menu"],
        tone: "chart-3"
      },
      %{
        id: "cook",
        label: dgettext("examples", "Cook"),
        start: ~D[2026-10-19],
        end: ~D[2026-10-22],
        progress: 0,
        after: ["shop"],
        tone: "chart-2"
      },
      %{
        id: "party",
        label: dgettext("examples", "The meal"),
        start: ~D[2026-10-23],
        milestone: true,
        after: ["cook"],
        tone: "chart-4"
      },
      %{
        id: "hall",
        label: dgettext("examples", "Hall booked"),
        start: ~D[2026-10-21],
        end: ~D[2026-10-24],
        locked: true,
        tone: "muted"
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full gap-3">
      <.gantt
        id="gantt-editable"
        label={dgettext("examples", "A shared meal")}
        tasks={@tasks}
        scale="day"
        from={~D[2026-10-02]}
        to={~D[2026-11-06]}
        today={~D[2026-10-14]}
        scroll_to="start"
        narrow="timeline"
        on_change="change"
        target={@myself}
      >
        <:actions>
          <.button id="gantt-editable-add" phx-click="add" phx-target={@myself}>
            <.icon name="plus" /> {dgettext("examples", "Add a task")}
          </.button>
        </:actions>
      </.gantt>
      <div class="flex min-h-6 flex-wrap items-center gap-4 text-sm">
        <p id="gantt-editable-note" role="status" class="me-auto text-destructive">
          {@refused && dgettext("examples", "All must be done by 30 October. It went back.")}
        </p>
        <button
          type="button"
          id="gantt-editable-reset"
          class="min-h-6 rounded-md underline underline-offset-4"
          phx-click="reset"
          phx-target={@myself}
        >
          {dgettext("examples", "Start again")}
        </button>
        <span id="gantt-editable-tick" class="sr-only">{@tick}</span>
      </div>
    </div>
    """
  end
end
