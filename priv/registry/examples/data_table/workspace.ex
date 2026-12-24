defmodule MojaUI.Examples.DataTable.Workspace do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable
  import MojaUI.Components.DateRangeFilter
  import MojaUI.Components.Input
  import MojaUI.Components.Label
  import MojaUI.Components.Select
  import MojaUI.Components.Stat
  import MojaUI.Components.TimeChart
  import MojaUI.Components.Toolbar

  alias MojaUI.Components.Calendar, as: Cal
  alias MojaUI.TableQuery

  @callers ~w(Amina Baraka Chausiku Daudi Eshe Faraji Goma Hadija)
  @agents ~w(Neema Joel Rehema)

  def title, do: dgettext("examples", "Calls: filters, pages and a bulk action")

  def description,
    do: dgettext("examples", "A full screen of calls with filters, pages and bulk actions.")

  # One page, many parts. The toolbar, the date range and the table all change the
  # same list; the figures and the chart above are worked out from that list, so
  # they follow it. The table pages the rows it is given.
  def mount(socket) do
    table =
      TableQuery.new(
        page_size: 5,
        sort_by: "date",
        sort_dir: "desc",
        sort_keys: ~w(caller date minutes)
      )

    {:ok,
     assign(socket,
       tick: 0,
       calls: calls(),
       table: table,
       q: "",
       status: nil,
       agent: "",
       preset: "this_month",
       from: ~D[2026-10-01],
       to: ~D[2026-10-31],
       archived: 0
     )}
  end

  def handle_event("filter", %{"filters" => f}, socket) do
    {:noreply,
     socket
     |> assign(q: f["q"] || "", status: blank(f["status"]), agent: f["agent"] || "")
     |> first_page()}
  end

  def handle_event("filter", _params, socket), do: {:noreply, socket}

  def handle_event("clear", _params, socket),
    do: {:noreply, socket |> assign(q: "", status: nil, agent: "") |> first_page()}

  def handle_event("date_range", %{"date_range" => params}, socket) do
    preset = params["range"] || socket.assigns.preset

    {from, to} =
      case preset do
        "this_month" -> {~D[2026-10-01], ~D[2026-10-31]}
        "last_month" -> {~D[2026-09-01], ~D[2026-09-30]}
        _ -> {parse(params["from"], socket.assigns.from), parse(params["to"], socket.assigns.to)}
      end

    {:noreply, socket |> assign(preset: preset, from: from, to: to) |> first_page()}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  # The selection holds across pages and filters, so it can hold calls the list
  # no longer shows. `keep/2` cuts it to the calls on the list now.
  def handle_event("archive", _params, socket) do
    %{table: table, calls: calls} = socket.assigns

    keys =
      table
      |> TableQuery.keep(Enum.map(filtered(socket.assigns), & &1.id))
      |> TableQuery.selected()

    {:noreply,
     assign(socket,
       calls: Enum.reject(calls, &(to_string(&1.id) in keys)),
       table: %{table | selected: MapSet.difference(table.selected, MapSet.new(keys))},
       archived: socket.assigns.archived + length(keys)
     )}
  end

  defp first_page(socket), do: update(socket, :table, &TableQuery.paginate(&1, 1))

  defp blank(""), do: nil
  defp blank(value), do: value

  defp parse(nil, default), do: default

  defp parse(iso, default) do
    case Date.from_iso8601(iso) do
      {:ok, date} -> date
      _ -> default
    end
  end

  defp in_words(date), do: Cal.format_date(Date.to_iso8601(date), Cal.date_pattern())

  defp filtered(a) do
    q = String.downcase(a.q)
    agent = String.downcase(a.agent)

    Enum.filter(a.calls, fn c ->
      Date.compare(c.date, a.from) != :lt and Date.compare(c.date, a.to) != :gt and
        (q == "" or String.contains?(String.downcase(c.caller <> " " <> c.phone), q)) and
        (agent == "" or String.contains?(String.downcase(c.agent), agent)) and
        (a.status == nil or a.status == "missed" == c.missed)
    end)
  end

  defp by_weekday(rows) do
    days = [
      dgettext("examples", "Mon"),
      dgettext("examples", "Tue"),
      dgettext("examples", "Wed"),
      dgettext("examples", "Thu"),
      dgettext("examples", "Fri"),
      dgettext("examples", "Sat"),
      dgettext("examples", "Sun")
    ]

    for {label, n} <- Enum.with_index(days, 1) do
      day = Enum.filter(rows, &(Date.day_of_week(&1.date) == n))
      missed = Enum.count(day, & &1.missed)
      %{label: label, values: [length(day) - missed, missed]}
    end
  end

  def render(assigns) do
    rows = filtered(assigns)
    missed = Enum.count(rows, & &1.missed)
    total = length(rows)

    assigns =
      assign(assigns,
        form: to_form(%{}, as: :filters),
        rows: rows,
        total: total,
        missed: missed,
        rate:
          if(total == 0, do: "0", else: Integer.to_string(round((total - missed) * 100 / total))),
        weekdays: by_weekday(rows),
        more_count: if(assigns.agent == "", do: 0, else: 1),
        statuses: [
          {dgettext("examples", "Answered"), "answered"},
          {dgettext("examples", "Missed"), "missed"}
        ],
        presets: [
          {dgettext("examples", "This month"), "this_month"},
          {dgettext("examples", "Last month"), "last_month"},
          {dgettext("examples", "Custom"), "custom"}
        ]
      )

    ~H"""
    <div id={@id} class="flex w-full flex-col gap-8 p-6">
      <.stat_band id="workspace-stats" cols={3}>
        <.stat id="workspace-total" label={dgettext("examples", "Calls")} value={@total} />
        <.stat id="workspace-missed" label={dgettext("examples", "Missed")} value={@missed} />
        <.stat
          id="workspace-rate"
          label={dgettext("examples", "Answer rate")}
          value={@rate}
          unit="%"
          tone="accent"
        />
      </.stat_band>
      <.time_chart
        id="workspace-chart"
        title={dgettext("examples", "Calls by weekday")}
        x_label={dgettext("examples", "Day")}
        series={[
          %{name: dgettext("examples", "Answered"), color: "chart-1"},
          %{name: dgettext("examples", "Missed"), color: "destructive", hatch: true}
        ]}
        data={@weekdays}
      />
      <div class="flex flex-col gap-4">
        <.date_range_filter
          id="workspace-range"
          preset={@preset}
          from={@from}
          to={@to}
          options={@presets}
          summary={"#{in_words(@from)} - #{in_words(@to)}"}
          on_change="date_range"
          target={@myself}
        />
        <.toolbar
          for={@form}
          id="workspace-toolbar"
          phx-change="filter"
          phx-target={@myself}
          more_count={@more_count}
          active={@q != "" or @status != nil or @agent != ""}
          on_clear="clear"
          target={@myself}
        >
          <.toolbar_search
            id="workspace-q"
            name="filters[q]"
            value={@q}
            label={dgettext("examples", "Search calls")}
            placeholder={dgettext("examples", "Search calls")}
            on_clear="clear"
            target={@myself}
            phx-debounce="100"
          />
          <div class="w-44">
            <.select
              id="workspace-status"
              name="filters[status]"
              value={@status}
              label={dgettext("examples", "Status")}
              placeholder={dgettext("examples", "All statuses")}
              options={@statuses}
            />
          </div>
          <:more>
            <div class="grid gap-2">
              <.label for="workspace-agent">{dgettext("examples", "Agent")}</.label>
              <.input id="workspace-agent" name="filters[agent]" value={@agent} />
            </div>
          </:more>
        </.toolbar>
        <.data_table
          id="calls"
          label={dgettext("examples", "Calls")}
          rows={@rows}
          query={@table}
          on_sort="sort"
          on_page="page"
          on_select="select"
          target={@myself}
        >
          <:col :let={c} label={dgettext("examples", "Caller")} sort_key="caller" class="font-medium">
            {c.caller}
          </:col>
          <:col :let={c} label={dgettext("examples", "Phone number")}>{c.phone}</:col>
          <:col :let={c} label={dgettext("examples", "Agent")}>{c.agent}</:col>
          <:col :let={c} label={dgettext("examples", "Status")}>
            <.badge variant={if c.missed, do: "outline", else: "secondary"}>
              {if c.missed,
                do: dgettext("examples", "Missed call"),
                else: dgettext("examples", "Answered call")}
            </.badge>
          </:col>
          <:col :let={c} label={dgettext("examples", "Date")} sort_key="date">
            {Cal.format_date(Date.to_iso8601(c.date), Cal.date_pattern())}
          </:col>
          <:col :let={c} label={dgettext("examples", "Minutes")} sort_key="minutes" align="end">
            {c.minutes}
          </:col>
          <:bulk>
            <.button
              variant="outline"
              size="sm"
              phx-click={JS.push("archive") |> JS.focus(to: "#calls-select-all")}
              phx-target={@myself}
            >
              {dgettext("examples", "Archive")}
            </.button>
          </:bulk>
          <:empty title={dgettext("examples", "No calls match these filters")} />
        </.data_table>
        <p id="workspace-archived" role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "Archived: %{count}", count: @archived)}
        </p>
      </div>
    </div>
    """
  end

  defp calls do
    for n <- 1..48 do
      missed = rem(n, 4) == 0

      %{
        id: n,
        caller: Enum.at(@callers, rem(n * 3, 8)),
        phone: "0712 000 " <> String.pad_leading("#{n}", 3, "0"),
        agent: Enum.at(@agents, rem(n, 3)),
        missed: missed,
        minutes: if(missed, do: 0, else: rem(n * 5, 17) + 1),
        date: Date.add(~D[2026-09-01], rem(n * 7, 60))
      }
    end
  end
end
