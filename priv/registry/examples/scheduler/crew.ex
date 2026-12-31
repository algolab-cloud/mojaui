defmodule MojaUI.Examples.Scheduler.Crew do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Scheduler

  def title, do: dgettext("examples", "A crew for a week")

  def description,
    do:
      dgettext(
        "examples",
        "Drag a job from the list into a row, move it, or stretch it. The bar under a name shows how much of the week is booked."
      )

  def full?, do: true

  def mount(socket),
    do: {:ok, assign(socket, date: ~D[2026-12-29], view: "week", people: people(), jobs: jobs())}

  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :jobs, &move(&1, params))}

  defp people do
    electric = dgettext("examples", "Electricity")
    water = dgettext("examples", "Water")

    [
      %{
        value: "amina",
        label: "Amina Said",
        note: dgettext("examples", "Leads the team"),
        group: electric
      },
      %{
        value: "baraka",
        label: "Baraka John",
        note: dgettext("examples", "Electrician"),
        group: electric,
        off: [%{start: ~D[2026-12-31], end: ~D[2027-01-01], label: dgettext("examples", "Leave")}]
      },
      %{
        value: "eshe",
        label: "Eshe Omari",
        note: dgettext("examples", "Electrician"),
        group: electric
      },
      %{
        value: "daudi",
        label: "Daudi Peter",
        note: dgettext("examples", "Plumber"),
        group: water
      },
      %{
        value: "hadija",
        label: "Hadija Rajabu",
        note: dgettext("examples", "Plumber"),
        group: water
      }
    ]
    |> Enum.map(&Map.merge(%{avatar: true, hours: {8, 17}, days: 1..6}, &1))
  end

  defp jobs do
    [
      job(
        "a",
        dgettext("examples", "Wire the shop"),
        "install",
        "amina",
        ~N[2026-12-28 08:00:00],
        7
      ),
      job("b", dgettext("examples", "Meter check"), "visit", "amina", ~N[2026-12-29 09:00:00], 5),
      job(
        "c",
        dgettext("examples", "New fuse box"),
        "install",
        "baraka",
        ~N[2026-12-28 09:00:00],
        8
      ),
      job(
        "d",
        dgettext("examples", "Lights at the school"),
        "repair",
        "baraka",
        ~N[2026-12-30 08:00:00],
        9
      ),
      job(
        "e",
        dgettext("examples", "Street lamps"),
        "repair",
        "eshe",
        ~N[2026-12-29 10:00:00],
        7
      ),
      job("f", dgettext("examples", "Safety visit"), "visit", "eshe", ~N[2026-12-29 13:00:00], 4),
      job(
        "g",
        dgettext("examples", "Water tank"),
        "install",
        "daudi",
        ~N[2026-12-28 08:00:00],
        9
      ),
      job(
        "h",
        dgettext("examples", "Leaking pipe"),
        "repair",
        "daudi",
        ~N[2026-12-30 08:00:00],
        6
      ),
      job("i", dgettext("examples", "Two taps"), "repair", "hadija", ~N[2026-12-29 08:00:00], 6),
      job(
        "j",
        dgettext("examples", "Pump service"),
        "visit",
        "hadija",
        ~N[2026-12-31 09:00:00],
        8
      ),
      %{
        value: "k",
        label: dgettext("examples", "Broken socket"),
        category: "repair",
        minutes: 240
      },
      %{
        value: "l",
        label: dgettext("examples", "New kitchen"),
        category: "install",
        minutes: 540
      },
      %{
        value: "m",
        label: dgettext("examples", "Meter reading"),
        category: "visit",
        minutes: 180,
        badge: dgettext("examples", "Urgent")
      }
    ]
  end

  defp job(value, label, category, person, start, hours) do
    %{
      value: value,
      label: label,
      category: category,
      resource: person,
      start: start,
      end: NaiveDateTime.add(start, hours * 3600)
    }
  end

  defp categories do
    [
      %{value: "install", label: dgettext("examples", "Installation"), tone: "chart-1"},
      %{value: "repair", label: dgettext("examples", "Repair"), tone: "chart-2"},
      %{value: "visit", label: dgettext("examples", "Visit"), tone: "chart-4"}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-4">
      <.scheduler
        id={"#{@id}-board"}
        label={dgettext("examples", "Jobs of the crew")}
        name_label={dgettext("examples", "Crew")}
        resources={@people}
        events={@jobs}
        categories={categories()}
        date={@date}
        view={@view}
        now={~N[2026-12-29 10:40:00]}
        week_starts_on={1}
        waiting="always"
        load
        on_navigate="show"
        on_move="move"
        target={@myself}
      />
    </div>
    """
  end
end
