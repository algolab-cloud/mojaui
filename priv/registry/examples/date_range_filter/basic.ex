defmodule MojaUI.Examples.DateRangeFilter.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateRangeFilter
  alias MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Presets and a custom range")

  def description,
    do: dgettext("examples", "Presets, and two pickers when \"Custom\" is chosen.")

  def mount(socket) do
    {:ok,
     assign(socket,
       tick: 0,
       preset: "last_month",
       from: ~D[2026-09-01],
       to: ~D[2026-09-30],
       event_count: 0
     )}
  end

  def handle_event("date_range", %{"date_range" => params}, socket) do
    preset = params["range"] || socket.assigns.preset

    {from, to} =
      case preset do
        "this_month" -> {~D[2026-10-01], ~D[2026-10-31]}
        "last_month" -> {~D[2026-09-01], ~D[2026-09-30]}
        _ -> {parse(params["from"], socket.assigns.from), parse(params["to"], socket.assigns.to)}
      end

    {:noreply,
     assign(socket,
       preset: preset,
       from: from,
       to: to,
       event_count: socket.assigns.event_count + 1
     )}
  end

  defp in_words(date), do: Calendar.format_date(Date.to_iso8601(date), Calendar.date_pattern())

  defp parse(nil, default), do: default

  defp parse(iso, default) do
    case Date.from_iso8601(iso) do
      {:ok, d} -> d
      _ -> default
    end
  end

  def render(assigns) do
    assigns =
      assign(assigns,
        options: [
          {dgettext("examples", "This month"), "this_month"},
          {dgettext("examples", "Last month"), "last_month"},
          {dgettext("examples", "Custom"), "custom"}
        ]
      )

    ~H"""
    <div id={@id} class="p-6">
      <.date_range_filter
        id="range-filter"
        preset={@preset}
        from={@from}
        to={@to}
        options={@options}
        summary={"#{in_words(@from)} - #{in_words(@to)}"}
        on_change="date_range"
        target={@myself}
      />
      <p id="range-state" class="mt-4 text-sm text-muted-foreground">
        {@preset} {@from} {@to}
      </p>
    </div>
    """
  end
end
