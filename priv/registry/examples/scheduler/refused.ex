defmodule MojaUI.Examples.Scheduler.Refused do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Scheduler

  def title, do: dgettext("examples", "The server says no")

  def description,
    do:
      dgettext(
        "examples",
        "The browser lets you drop it anywhere, but the server keeps a table for one party at a time. A booking that does not fit goes back."
      )

  def full?, do: true

  def mount(socket), do: {:ok, assign(socket, tables: tables(), parties: parties())}

  def handle_event("move", params, socket) do
    if free?(socket.assigns.parties, socket.assigns.tables, params),
      do: {:noreply, update(socket, :parties, &move(&1, params))},
      else: {:noreply, socket}
  end

  defp tables,
    do: for(n <- 1..3, do: %{value: n, label: dgettext("examples", "Table %{n}", n: n)})

  defp parties do
    [
      %{
        value: "a",
        label: "Asha, 4",
        resource: 1,
        start: ~N[2026-12-29 18:00:00],
        end: ~N[2026-12-29 20:00:00]
      },
      %{
        value: "b",
        label: "Juma, 2",
        resource: 2,
        start: ~N[2026-12-29 18:30:00],
        end: ~N[2026-12-29 20:00:00]
      },
      %{
        value: "c",
        label: "Neema, 6",
        resource: 2,
        start: ~N[2026-12-29 20:30:00],
        end: ~N[2026-12-29 22:30:00]
      },
      %{
        value: "d",
        label: dgettext("examples", "Fixed"),
        resource: 3,
        start: ~N[2026-12-29 19:00:00],
        end: ~N[2026-12-29 21:00:00],
        disabled: true,
        tone: "muted"
      }
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-4">
      <.scheduler
        id={"#{@id}-board"}
        label={dgettext("examples", "Tables tonight")}
        resources={@tables}
        events={@parties}
        date={~D[2026-12-29]}
        view="day"
        now_line={false}
        first_hour={17}
        last_hour={24}
        step={30}
        name_width="7rem"
        variant="edge"
        on_move="move"
        target={@myself}
      />
    </div>
    """
  end
end
