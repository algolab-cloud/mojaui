defmodule MojaUI.Examples.EventCalendar.TimeZone do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EventCalendar
  import MojaUI.Components.Segmented

  # Your app has a real database for every zone: `config :elixir, :time_zone_database, Tz.TimeZoneDatabase`.
  # This small one knows three places without summer time, so that the example needs no package.
  defmodule Zones do
    @moduledoc false
    @behaviour Calendar.TimeZoneDatabase

    @zones %{
      "Africa/Lagos" => {3600, "WAT"},
      "Africa/Nairobi" => {10_800, "EAT"},
      "Asia/Kolkata" => {19_800, "IST"}
    }

    @impl true
    def time_zone_period_from_utc_iso_days(_at, zone), do: period(zone)

    @impl true
    def time_zone_periods_from_wall_datetime(_at, zone), do: period(zone)

    defp period(zone) do
      case @zones do
        %{^zone => {offset, name}} ->
          {:ok, %{utc_offset: offset, std_offset: 0, zone_abbr: name}}

        _other ->
          {:error, :time_zone_not_found}
      end
    end
  end

  def title, do: dgettext("examples", "In the time zone of the reader")

  def description,
    do:
      dgettext(
        "examples",
        "The events are kept in UTC and shown by the clock of the chosen place. For your own zones your app needs a time zone database, because Elixir knows only UTC."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2027-03-10] end)
     |> assign_new(:view, fn -> "week" end)
     |> assign_new(:zone, fn -> "Africa/Nairobi" end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("zone", %{"zone" => zone}, socket)
      when zone in ["Africa/Lagos", "Africa/Nairobi", "Asia/Kolkata"],
      do: {:noreply, assign(socket, zone: zone)}

  def handle_event("move", params, socket) do
    {:noreply, update(socket, :events, &move(&1, params, time_zone_database: Zones))}
  end

  defp events do
    [
      %{
        value: "call",
        label: dgettext("examples", "Call the bank"),
        tone: "chart-1",
        start: ~U[2027-03-10 08:00:00Z],
        end: ~U[2027-03-10 09:00:00Z]
      },
      %{
        value: "standup",
        label: dgettext("examples", "Morning meeting"),
        tone: "chart-3",
        start: ~U[2027-03-01 05:30:00Z],
        end: ~U[2027-03-01 06:15:00Z],
        # Half past eight in Nairobi, whoever looks at it.
        repeat: %{every: "week", weekdays: [1, 2, 4], time_zone: "Africa/Nairobi"}
      },
      %{
        value: "fair",
        label: dgettext("examples", "Farm fair"),
        tone: "chart-2",
        start: ~D[2027-03-12],
        end: ~D[2027-03-13]
      }
    ]
  end

  defp places do
    [
      {"Africa/Lagos", dgettext("examples", "Lagos")},
      {"Africa/Nairobi", dgettext("examples", "Nairobi")},
      {"Asia/Kolkata", dgettext("examples", "Kolkata")}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-3">
      <.segmented_tabs
        label={dgettext("examples", "Time zone")}
        value={@zone}
        items={
          for {zone, name} <- places() do
            %{
              value: zone,
              label: name,
              rest: %{"phx-click": "zone", "phx-value-zone": zone, "phx-target": @myself}
            }
          end
        }
      />
      <.event_calendar
        id="diary-time-zone"
        label={dgettext("examples", "Diary")}
        events={@events}
        date={@date}
        view={@view}
        time_zone={@zone}
        time_zone_database={Zones}
        now={~U[2027-03-10 07:20:00Z]}
        on_navigate="show"
        on_move="move"
        target={@myself}
      />
    </div>
    """
  end
end
