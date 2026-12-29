defmodule MojaUI.Examples.EventCalendar.Projects do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "Projects over many days")

  def description,
    do:
      dgettext(
        "examples",
        "A picture in place of the dot. Drag an end of a bar to make the project longer or shorter."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2026-12-29] end)}
  end

  @impl true
  def handle_event("show", %{"date" => date}, socket), do: {:noreply, assign(socket, date: date)}

  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :events, &move(&1, params))}

  def handle_event("add", %{"days" => days}, socket) do
    long = if days == "3", do: 2, else: 0

    new = %{
      value: "new-#{length(socket.assigns.events)}",
      label:
        if(long == 0,
          do: dgettext("examples", "Goal"),
          else: dgettext("examples", "New project")
        ),
      category: "plan",
      icon: if(long == 0, do: "star", else: "globe"),
      start: ~D[2026-12-29],
      end: Date.add(~D[2026-12-29], long)
    }

    {:noreply, socket |> assign(date: ~D[2026-12-29]) |> update(:events, &(&1 ++ [new]))}
  end

  defp events do
    [
      %{
        value: "welcome",
        label: dgettext("examples", "Welcome new members"),
        category: "plan",
        icon: "globe",
        start: ~D[2026-12-26],
        end: ~D[2026-12-28]
      },
      %{
        value: "drawings",
        label: dgettext("examples", "Drawings for the shop"),
        category: "design",
        icon: "palette",
        start: ~D[2026-12-29],
        end: ~D[2026-12-31]
      },
      %{
        value: "pump",
        label: dgettext("examples", "New water pump"),
        category: "build",
        icon: "file-code",
        start: ~D[2026-12-30],
        end: ~D[2027-01-02]
      },
      %{
        value: "radio",
        label: dgettext("examples", "On the radio"),
        category: "tell",
        icon: "bell",
        start: ~D[2026-12-31],
        end: ~D[2027-01-01]
      },
      %{
        value: "sign",
        label: dgettext("examples", "A new sign"),
        category: "design",
        icon: "palette",
        start: ~D[2027-01-05],
        end: ~D[2027-01-06]
      },
      %{
        value: "market",
        label: dgettext("examples", "Market week"),
        category: "tell",
        icon: "bell",
        start: ~D[2027-01-06],
        end: ~D[2027-01-09]
      }
    ]
  end

  defp kinds do
    [
      %{value: "design", label: dgettext("examples", "Design"), tone: "chart-5"},
      %{value: "build", label: dgettext("examples", "Building work"), tone: "chart-1"},
      %{value: "tell", label: dgettext("examples", "Telling people"), tone: "chart-2"},
      %{value: "plan", label: dgettext("examples", "Planning"), tone: "chart-3"}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-projects"
        label={dgettext("examples", "Projects")}
        events={@events}
        categories={kinds()}
        date={@date}
        views={["month"]}
        week_starts_on={1}
        now={~N[2026-12-29 07:42:00]}
        on_navigate="show"
        on_move="move"
        target={@myself}
      >
        <:actions>
          <.button
            size="sm"
            variant="outline"
            phx-click="add"
            phx-value-days="1"
            phx-target={@myself}
          >
            <.icon name="star" /> {dgettext("examples", "Goal")}
          </.button>
          <.button size="sm" phx-click="add" phx-value-days="3" phx-target={@myself}>
            <.icon name="plus" /> {dgettext("examples", "New project")}
          </.button>
        </:actions>
      </.event_calendar>
    </div>
    """
  end
end
