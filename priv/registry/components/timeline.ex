defmodule MojaUI.Components.Timeline do
  @moduledoc """
  Events in order of time, grouped by day.

  Class B: markup plus a colocated hook (`phx-hook=".Timeline"`), no UI SDK.
  Put one `timeline_item` per event inside `timeline`, in the order to show:

      <.timeline id="history" label="History">
        <.timeline_item :for={event <- @events} id={"event-\#{event.id}"} at={event.at}
          icon="phone" title={event.title}>
          {event.text}
        </.timeline_item>
      </.timeline>

  With a LiveView stream, set `phx-update="stream"` on the `timeline` and give
  each item the stream's DOM id:

      <.timeline id="history" label="History" phx-update="stream">
        <.timeline_item :for={{dom_id, event} <- @streams.events} id={dom_id} at={event.at}>
          {event.text}
        </.timeline_item>
      </.timeline>

  Every item carries the heading of its day, and the hook shows it only on the
  first item of each day, also after items are added, moved or taken away.

  Times are shown as they are given: hand over `at` in the reader's time zone,
  and `today` too when that zone's date may differ from UTC's.

  ## Keyboard

  Pattern: none

  No keys of its own. Links and buttons inside an item are reached with `Tab`.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "timeline"

  attr :id, :string, required: true

  attr :label, :string,
    default: nil,
    doc: "The name of the list. Defaults to the translated word for \"Timeline\"."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the `<ol>`: `phx-update=\"stream\"`, `phx-viewport-top`."
  slot :inner_block, required: true, doc: "The `timeline_item` parts."

  def timeline(assigns) do
    ~H"""
    <ol
      id={@id}
      phx-hook=".Timeline"
      data-slot="timeline"
      aria-label={@label || dgettext("moja_ui", "Timeline")}
      class={cn(["flex w-full flex-col", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ol>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Timeline">
      // Shows each day's heading once. It watches the list itself, so it also
      // sees what a stream adds, moves or removes.
      export default {
        mounted() {
          this.observer = new MutationObserver(() => this.mark());
          this.observer.observe(this.el, {
            subtree: true,
            childList: true,
            attributes: true,
            attributeFilter: ["data-day", "hidden"],
          });
          this.mark();
        },
        updated() {
          this.mark();
        },
        destroyed() {
          this.observer.disconnect();
        },
        mark() {
          let day = null;
          for (const item of this.el.children) {
            const heading = item.querySelector(":scope > [data-slot=timeline-day]");
            if (!heading) continue;
            const hide = item.dataset.day === day;
            day = item.dataset.day;
            if (heading.hidden !== hide) heading.hidden = hide;
          }
        },
      };
    </script>
    """
  end

  @doc "One event: its time, an icon or an avatar, a title and text."
  attr :id, :string, default: nil, doc: "Needed in a stream."

  attr :at, :any,
    required: true,
    doc: "A `DateTime`, `NaiveDateTime` or `Date`. A date shows no time."

  attr :today, Date,
    default: nil,
    doc: "The reader's date, for \"Today\" and \"Yesterday\". Defaults to today in UTC."

  attr :day_label, :string, default: nil, doc: "Replaces the day heading."
  attr :time_label, :string, default: nil, doc: "Replaces the time, such as \"just now\"."
  attr :icon, :string, default: nil, doc: "A Lucide icon name for the marker."
  attr :title, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :avatar, doc: "An avatar in place of the icon."
  slot :inner_block, doc: "The text of the event."

  def timeline_item(assigns) do
    {date, time} = split(assigns.at)

    assigns =
      assigns
      |> assign(:day, Date.to_iso8601(date))
      |> assign(:heading, assigns.day_label || day_label(date, assigns.today || Date.utc_today()))
      |> assign(:time, assigns.time_label || time)
      |> assign(:datetime, datetime(assigns.at))

    ~H"""
    <li id={@id} data-slot="timeline-item" data-day={@day} class={cn(["group/event", @class])} {@rest}>
      <h3
        data-slot="timeline-day"
        class="pb-3 text-xs font-medium text-muted-foreground group-not-first/event:pt-1"
      >
        {@heading}
      </h3>
      <div class="relative flex gap-3 pb-5">
        <span
          aria-hidden="true"
          data-slot="timeline-line"
          class="absolute start-4 top-9 bottom-1 w-px bg-border [li:has(+li>h3:not([hidden]))_&]:hidden [li:last-child_&]:hidden"
        />
        <span
          data-slot="timeline-marker"
          class="relative flex size-8 shrink-0 items-center justify-center rounded-full bg-muted text-muted-foreground"
        >
          <%= if @avatar != [] do %>
            {render_slot(@avatar)}
          <% else %>
            <.icon :if={@icon} name={@icon} />
            <span :if={!@icon} aria-hidden="true" class="size-2 rounded-full bg-muted-foreground" />
          <% end %>
        </span>
        <div class="min-w-0 flex-1 pt-1.5 text-sm leading-5">
          <div class="flex items-baseline gap-3">
            <p :if={@title} class="min-w-0 flex-1 font-medium">{@title}</p>
            <div :if={!@title} class="min-w-0 flex-1">{render_slot(@inner_block)}</div>
            <time
              :if={@time}
              datetime={@datetime}
              class="shrink-0 text-xs text-muted-foreground tabular-nums"
            >
              {@time}
            </time>
          </div>
          <div :if={@title && @inner_block != []} class="text-muted-foreground">
            {render_slot(@inner_block)}
          </div>
        </div>
      </div>
    </li>
    """
  end

  defp split(%Date{} = date), do: {date, nil}

  defp split(%module{} = at) when module in [DateTime, NaiveDateTime],
    do: {Date.new!(at.year, at.month, at.day), pad(at.hour) <> ":" <> pad(at.minute)}

  defp split(other) do
    raise ArgumentError,
          "timeline_item expects at to be a DateTime, NaiveDateTime or Date, got: #{inspect(other)}"
  end

  defp pad(n), do: n |> Integer.to_string() |> String.pad_leading(2, "0")

  defp datetime(%module{} = at), do: module.to_iso8601(at)

  defp day_label(date, today) do
    case Date.diff(today, date) do
      0 -> dgettext("moja_ui", "Today")
      1 -> dgettext("moja_ui", "Yesterday")
      _ -> "#{date.day} #{month(date.month)} #{date.year}"
    end
  end

  defp month(1), do: dgettext("moja_ui", "January")
  defp month(2), do: dgettext("moja_ui", "February")
  defp month(3), do: dgettext("moja_ui", "March")
  defp month(4), do: dgettext("moja_ui", "April")
  defp month(5), do: dgettext("moja_ui", "May")
  defp month(6), do: dgettext("moja_ui", "June")
  defp month(7), do: dgettext("moja_ui", "July")
  defp month(8), do: dgettext("moja_ui", "August")
  defp month(9), do: dgettext("moja_ui", "September")
  defp month(10), do: dgettext("moja_ui", "October")
  defp month(11), do: dgettext("moja_ui", "November")
  defp month(12), do: dgettext("moja_ui", "December")
end
