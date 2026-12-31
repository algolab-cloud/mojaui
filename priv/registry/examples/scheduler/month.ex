defmodule MojaUI.Examples.Scheduler.Month do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Scheduler

  def title, do: dgettext("examples", "Cars for a month")

  def description,
    do:
      dgettext(
        "examples",
        "Whole days, in low rows. A car that is away for repair cannot be hired out."
      )

  def full?, do: true

  def mount(socket),
    do: {:ok, assign(socket, date: ~D[2026-12-29], view: "month", hires: hires())}

  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("move", params, socket) do
    if free?(socket.assigns.hires, cars(), params),
      do: {:noreply, update(socket, :hires, &move(&1, params))},
      else: {:noreply, socket}
  end

  defp cars do
    small = dgettext("examples", "Small cars")
    vans = dgettext("examples", "Vans")

    [
      %{value: "s1", label: dgettext("examples", "Small %{n}", n: 1), group: small},
      %{value: "s2", label: dgettext("examples", "Small %{n}", n: 2), group: small},
      %{
        value: "s3",
        label: dgettext("examples", "Small %{n}", n: 3),
        group: small,
        off: [
          %{start: ~D[2026-12-10], end: ~D[2026-12-16], label: dgettext("examples", "Repair")}
        ]
      },
      %{value: "v1", label: dgettext("examples", "Van %{n}", n: 1), group: vans},
      %{value: "v2", label: dgettext("examples", "Van %{n}", n: 2), group: vans}
    ]
  end

  defp hires do
    [
      hire("a", "Asha K.", "out", "s1", 1, 5),
      hire("b", "Neema J.", "out", "s1", 8, 15),
      hire("c", "Juma R.", "booked", "s1", 21, 30),
      hire("d", "Rehema S.", "out", "s2", 3, 12),
      hire("e", "Baraka M.", "booked", "s2", 18, 24),
      hire("f", "Amina S.", "out", "s3", 2, 8),
      hire("g", "Daudi P.", "booked", "s3", 19, 28),
      hire("h", "Eshe O.", "out", "v1", 5, 19),
      hire("i", "Goma H.", "booked", "v1", 22, 27),
      hire("j", "Hadija R.", "out", "v2", 9, 11),
      hire("k", "Faraji M.", "booked", "v2", 15, 29)
    ]
  end

  defp hire(value, label, category, car, from, to) do
    %{
      value: value,
      label: label,
      category: category,
      resource: car,
      start: Date.new!(2026, 12, from),
      end: Date.new!(2026, 12, to)
    }
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-4">
      <.scheduler
        id={"#{@id}-board"}
        label={dgettext("examples", "Hired cars")}
        name_label={dgettext("examples", "Car")}
        resources={cars()}
        events={@hires}
        categories={[
          %{value: "out", label: dgettext("examples", "Hired out"), tone: "chart-2"},
          %{value: "booked", label: dgettext("examples", "Booked"), tone: "chart-1"}
        ]}
        date={@date}
        view={@view}
        views={~w(weeks month)}
        now={~N[2026-12-17 09:00:00]}
        size="sm"
        name_width="9rem"
        refuse={~w(overlap off)}
        on_navigate="show"
        on_move="move"
        target={@myself}
      />
    </div>
    """
  end
end
