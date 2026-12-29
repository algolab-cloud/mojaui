defmodule MojaUI.Components.EventCalendar do
  @moduledoc """
  Events in a month, a week, some days, a day, a list or side by side in lanes, drawn by the server.

      <.event_calendar id="diary" label="Diary" date={@date} view={@view} events={@events}
        on_navigate="show" />

      def handle_event("show", %{"date" => date, "view" => view}, socket),
        do: {:noreply, assign(socket, date: date, view: view)}

  To choose a date in a form use `calendar` or `date_picker`; this one shows what happens when.
  It is 640 px high, and `class` gives it another height, such as `h-full`.

  ## Events

  `events` is a list of maps (atom or string keys). Give those of the period on screen,
  see `period/3`; others are left out.

    * `value` (unique) and `label`;
    * `start` and `end`: a `NaiveDateTime`, a `DateTime` (shown in its own time zone) or an ISO
      string. Without `end` it lasts an hour;
    * an event of whole days has a `Date` for `start` and `end`, which is its last day, or
      `all_day: true`;
    * `category`: one of `categories`, which gives the colour and the legend; or `tone`, a
      chart or a status colour of the theme. A colour is never the only sign: the name of the
      category is read out too;
    * before the text there is a dot, or the `icon` that you name, or small `avatars`: maps with
      `name`, and `src` or `tone` if you like. The names are read out;
    * `badge`: a few letters at the end, such as `"30m"`. In a month it takes the place of the time;
    * `note`: a second line, such as a place;
    * `disabled`: it cannot be moved;
    * `repeat`: a rule for an event that comes again, see below;
    * `lane`: one of `lanes`, see below.

  ## Views

  `month` shows as many events as a day has room for, or `max_events`, and then "+2 more", which opens the
  rest. On a phone a day shows dots, and pressing it opens the day. `week`, `days` (`day_count` of
  them) and `day` place events by the hour, with whole days in a row above. Events that overlap lie partly
  over each other, or side by side when they begin together. `agenda` lists `agenda_days` days from
  the date. `lanes` is a day with a column for each lane. `views` says which ones the person may choose.

  `on_navigate` is sent for the arrows, "Today", the views and the number of a day, always with `date`
  (ISO 8601) and `view`. Without it there are no such buttons. The title is a button too: it opens a
  month to go to a date from, and sends the same.

  While you fetch the events of another month, set `loading`. Without events their place is held, and
  events that are there become faint. `period/3` says which days to fetch.

  An event whose text or time is cut off shows all of it when it is pointed at or has the focus.

  While the focus is in the calendar, and not in a field, the keys that the menu of views shows choose
  one: `M`, `W`, `D`, `5`, `A` and `G`. `shortcuts={false}` turns them off.

  ## Choosing

  `on_select` is sent with `item` when an event is pressed. `on_slot_select` makes
  every free time a button, and is sent with `start`, `end` and `all_day` (`"true"` or
  `"false"`), and with `lanes` the `lane`, to begin a new event there. Drag over free times or days, or
  hold `Shift` and press the arrow keys, for a longer one. With `add_button` a day of the month
  also has a small button with a plus.

  ## Moving

  With `on_move` an event is dragged to another day or time, by a step of `step` minutes, and
  its two ends are dragged to make it longer or shorter. The event has `item`, `start`,
  `end` and `all_day`, and `move/2` writes it into your list. The copy waits
  at its new place for the answer; if the server does not move the event, it goes back.
  A patch in the middle of a drag does not end it. `movable`, `resizable` and `drawable` turn a part off.

  `overlap={false}` says while dragging that a time is taken, in the same lane. The browser only knows the
  events on screen, so check it on the server too.

  ## Settings

  With `on_settings` the bar has the button "Settings", where a person chooses what is shown, what can be moved and
  the clock. The server owns every setting. The event has `setting` and `to`, or `reset`, and `settings/2`
  puts it into a map that you spread on the component and may keep for the person:

      <.event_calendar id="diary" … on_settings="settings" {@settings} />

      def handle_event("settings", params, socket),
        do: {:noreply, update(socket, :settings, &settings(&1, params))}

  Each one is an attribute too: `weekends`, `week_numbers`, `now_line`, `mark_days_off`,
  `add_button`, `week_starts_on`, `movable`, `resizable`, `drawable`, `time_format` and `time_zone`,
  and for the hours `first_hour`, `last_hour`, `interval`, `slot_minutes` and `step`.
  The time zone is there when you give `time_zones`.

  ## Events that repeat

  Give the event a rule, and it is on every day of it. `MojaUI.Repeat` has all of the
  rule, and works the days out for a range of your own:

      %{value: "standup", label: "Morning meeting", start: ~N[2027-03-01 08:30:00],
        repeat: %{every: "week", weekdays: [1, 3], count: 20, except: [~D[2027-03-10]]}}

  Give a series whenever its days may be on screen, however long ago it began. Such an event has a
  small sign, and "Repeats" is read out. In the slot `event` you have the event of that day, with its
  own `start` and `end`; the sign is yours to draw there.

  `on_select` and `on_move` then also have `repeat_day`, the day in the series, such as
  `"2027-03-10"`. That is how you know that there are others and can ask: this one, or all. Until you
  answer the event goes back. `move/3` changes this one day, and with `repeat: "all"` the series.

  ## Lanes

  With `lanes` the view `lanes` has a column for each person, room or vehicle: maps with `value`,
  `label` and, if you like, `note`. An event is in the one that its `lane` names; those with none
  are in a last column, "Not assigned", which is there only when it is needed. The columns are at least
  `lane_width` wide and scroll sideways, and the hours stay. With `lanes_in={["lanes", "week"]}` every day of the
  week is divided into the lanes, which suits two or three of them. The other views have no columns, but the
  lane is read out there too. The slot `lane` draws a heading of your own.

  `on_move` then has `lane`, a string, which is `""` for "Not assigned". To refuse a lane, leave the
  events as they were.

  ## Time zones

  With `time_zone`, such as `"Africa/Nairobi"`, every event with a `DateTime`, or an ISO string with an
  offset, is shown by the clock of that zone, and the line of the present time too. A
  `NaiveDateTime` has no zone and a `Date` is a whole day anywhere: they stay as they are.

  **Elixir knows only UTC.** For any other zone your app needs a time zone database, such
  as the package `tz`: add it to `mix.exs` and name it in `config/config.exs`:

      config :elixir, :time_zone_database, Tz.TimeZoneDatabase

  Without it, and for a zone that it does not know, the calendar raises an `ArgumentError` that says so. So
  check a zone that a person typed with `DateTime.now/1` first.

  `on_move` and `on_slot_select` send the times of that zone, with `time_zone`. `move/3` turns them
  back into the zone that the event is kept in; `MojaUI.Repeat.in_zone/3` does it for one time.

  ## Time and language

  The line of the present time starts from `now`, which you should give in the person's own
  time zone; without it the clock of `time_zone` is used, or else the server's. The names of days and months follow the
  language of the page, `time_format` is `24` or `12`, and the week starts on Monday, in English
  on Sunday, or on `week_starts_on`.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves between the buttons, the events and, as one stop, the free days or times |
  | `ArrowUp`, `ArrowDown` | On a free day, a week back or on; on a free time, the one before or after |
  | `ArrowLeft`, `ArrowRight` | Moves to the day before or after |
  | `Home`, `End` | Moves to the first or the last free time of the day, or day of the week |
  | `Enter`, `Space` | Chooses the event, the day or the time |
  | `Shift + ArrowUp`, `Shift + ArrowDown` | Moves an event by one step, in the month by a week; on a free time or day, takes in the next one |
  | `Shift + ArrowLeft`, `Shift + ArrowRight` | Moves an event by a day, or to the lane before or after; on a free day, takes in the next one |
  | `Alt + Shift + ArrowUp`, `Alt + Shift + ArrowDown` | Moves the end of an event by one step, in the month by a week |
  | `Alt + Shift + ArrowLeft`, `Alt + Shift + ArrowRight` | Moves the last day of an event of whole days |
  | `Ctrl + Shift + ArrowUp`, `Ctrl + Shift + ArrowDown` | Moves the start of an event by one step, in the month by a week |
  | `Ctrl + Shift + ArrowLeft`, `Ctrl + Shift + ArrowRight` | Moves the first day of an event of whole days |
  | `M`, `W`, `D`, `5`, `A`, `G` | Shows the month, the week, the day, the days, the agenda or the lanes |
  | `Escape` | Ends a drag, and the event goes back; closes a menu or a hint |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1, button_variants: 1]
  import MojaUI.Components.Calendar, only: [calendar: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.NativeSelect, only: [native_select: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]
  import MojaUI.Components.Switch, only: [switch: 1]

  alias MojaUI.Repeat

  @moja_ui_name "event_calendar"

  # The look follows the event calendar of ReUI (MIT), see THIRD_PARTY_NOTICES.md.

  @views ~w(month week day days agenda lanes)

  # The dot, and the token that tints the box. A status is a colour of dots and
  # edges; the text is always the foreground.
  @tones %{
    "primary" => {"bg-primary", "primary"},
    "muted" => {"bg-muted-foreground", "muted-foreground"},
    "chart-1" => {"bg-chart-1", "chart-1"},
    "chart-2" => {"bg-chart-2", "chart-2"},
    "chart-3" => {"bg-chart-3", "chart-3"},
    "chart-4" => {"bg-chart-4", "chart-4"},
    "chart-5" => {"bg-chart-5", "chart-5"},
    "success" => {"bg-success", "success"},
    "warning" => {"bg-warning", "warning"},
    "info" => {"bg-info", "info"},
    "destructive" => {"bg-destructive", "destructive"}
  }

  # The bar is one row of small controls, and larger ones under a finger. The buttons of
  # the slot `actions` get the same height, whatever size they were given.
  @control "h-7 px-2.5 text-[0.8125rem] pointer-coarse:h-9"
  @square "size-7 pointer-coarse:size-9"
  @controls "**:data-[slot=button]:h-7 **:data-[slot=button]:gap-1.5 **:data-[slot=button]:px-2.5 " <>
              "**:data-[slot=button]:text-[0.8125rem] pointer-coarse:**:data-[slot=button]:h-9"

  @popup "fixed inset-auto m-0 max-h-[calc(100dvh-1rem)] max-w-[calc(100vw-1rem)] overflow-y-auto " <>
           "rounded-md border bg-popover text-popover-foreground shadow-md open:animate-enter"

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The calendar's name for a screen reader."
  attr :events, :list, default: [], doc: "The events, see above."

  attr :date, :any,
    default: nil,
    doc: "The day that is shown, or any day of the month or the week. Defaults to today."

  attr :view, :string, default: "month", values: @views

  attr :views, :list,
    default: nil,
    doc:
      "The views a person may choose. Defaults to all of them, `lanes` only when there are lanes. One hides the choice."

  attr :shortcuts, :boolean,
    default: true,
    doc: "Whether a key chooses a view while the focus is in the calendar."

  attr :now, :any,
    default: nil,
    doc: "The present time in the person's time zone. Defaults to the server's clock."

  attr :categories, :list,
    default: [],
    doc: "Maps with `value`, `label` and `tone`; shown as a legend."

  attr :marker, :string,
    default: "box",
    values: ~w(box dot),
    doc: "In the month an event is a tinted box, or plain text after a dot."

  attr :max_events, :integer,
    default: nil,
    doc: "How many lines a day of the month has. Defaults to as many as there is room for."

  attr :week_starts_on, :integer,
    default: nil,
    values: [nil, 0, 1, 2, 3, 4, 5, 6],
    doc: "0 is Sunday. Defaults to Sunday in English and Monday otherwise."

  attr :weekends, :boolean, default: true, doc: "Whether Saturday and Sunday are shown."
  attr :week_numbers, :boolean, default: false, doc: "The ISO number of each week."
  attr :now_line, :boolean, default: true, doc: "The line of the present time."
  attr :mark_days_off, :boolean, default: false, doc: "Whether `days_off` have a light ground."

  attr :days_off, :list,
    default: [6, 7],
    doc: "Days of the week, 1 is Monday, and dates, such as a public holiday."

  attr :add_button, :boolean,
    default: false,
    doc: "A button with a plus on every day of the month. Needs `on_slot_select`."

  attr :fixed_weeks, :boolean,
    default: true,
    doc:
      "Six weeks in every month, so that a week keeps its height; with `false` as many as it has."

  attr :time_format, :string, default: "24", values: ~w(24 12)
  attr :first_hour, :integer, default: 0, doc: "Where a day begins in the views with hours."
  attr :last_hour, :integer, default: 24, doc: "Where it ends."
  attr :scroll_to, :integer, default: 7, doc: "The hour that is at the top at first."
  attr :hour_height, :integer, default: 64, doc: "The height of an hour, in pixels."

  attr :interval, :integer,
    default: 60,
    values: [15, 30, 60],
    doc: "The minutes between two lines and their times."

  attr :slot_minutes, :integer,
    default: 30,
    values: [15, 30, 60],
    doc: "The length of a free time."

  attr :step, :integer, default: 15, doc: "The step of a move, in minutes."
  attr :day_count, :integer, default: 5, doc: "How many days the view `days` has."
  attr :agenda_days, :integer, default: 30, doc: "How many days `agenda` looks ahead."

  attr :lanes, :list,
    default: [],
    doc: "Maps with `value`, `label` and `note`: a column each in the view `lanes`."

  attr :lanes_in, :list,
    default: ["lanes"],
    doc: "The views with hours that are divided into the lanes."

  attr :lane_width, :integer, default: 144, doc: "The least width of a lane, in pixels."

  attr :time_zone, :string,
    default: nil,
    doc: "Shows the events in this zone, such as `Africa/Nairobi`. Needs a time zone database."

  attr :time_zones, :list,
    default: [],
    doc: "The zones to choose from in the settings: strings or `{label, zone}`."

  attr :time_zone_database, :any,
    default: nil,
    doc: "The module of the database. Defaults to the one of your app."

  attr :on_navigate, :any, default: nil, doc: "Event name or `%JS{}`; receives `date` and `view`."

  attr :on_select, :any,
    default: nil,
    doc: "Event name or `%JS{}`; receives `item`, and `repeat_day` when it repeats."

  attr :on_slot_select, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`; receives `start`, `end` and `all_day`, and `lane` and `time_zone` when set."

  attr :on_move, :any,
    default: nil,
    doc:
      "Lets a person move and stretch events; receives `item`, `start`, `end` and `all_day`, and `repeat_day`, `lane` and `time_zone` when set."

  attr :on_settings, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`; shows \"Settings\" and receives `setting` and `to`, or `reset`. See `settings/2`."

  attr :movable, :boolean, default: true, doc: "Whether events can be moved, with `on_move`."

  attr :resizable, :boolean,
    default: true,
    doc: "Whether they can be made longer or shorter, with `on_move`."

  attr :drawable, :boolean,
    default: true,
    doc: "Whether dragging over free times takes them all, with `on_slot_select`."

  attr :overlap, :boolean,
    default: true,
    doc: "With `false` a time that is taken in the same lane is refused while dragging."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."

  attr :loading, :boolean,
    default: false,
    doc: "The events are on their way: placeholders, or the old events made faint."

  attr :class, :any, default: nil, doc: "On the frame. Gives another height, such as `h-full`."
  attr :rest, :global
  slot :actions, doc: "At the end of the bar, such as a button for a new event."
  slot :footer, doc: "In a row below, after the legend."

  slot :event,
    doc:
      "What an event shows in the views with hours and in `agenda`; `:let` is the event as you gave it."

  slot :lane, doc: "The heading of a lane; `:let` is the lane as you gave it."

  def event_calendar(assigns) do
    zone = zone(assigns.time_zone, assigns.time_zone_database)
    now = naive(assigns.now, zone) || clock_now(zone)
    date = to_date(assigns.date, zone) || NaiveDateTime.to_date(now)
    starts = assigns.week_starts_on || default_week_start()
    lanes = Enum.map(assigns.lanes, &lane/1)
    first_hour = assigns.first_hour |> max(0) |> min(23)

    known = %{
      zone: zone,
      categories: Map.new(assigns.categories, &{to_string(get(&1, :value)), &1}),
      lanes: Map.new(lanes, &{&1.value, &1})
    }

    assigns =
      assign(assigns,
        now: now,
        today: NaiveDateTime.to_date(now),
        date: date,
        starts: starts,
        lanes: lanes,
        zone: zone,
        # Of a person's settings one may come before the other fits it.
        first_hour: first_hour,
        last_hour: assigns.last_hour |> max(first_hour + 1) |> min(24),
        views: assigns.views || if(lanes == [], do: @views -- ["lanes"], else: @views),
        days_off: if(assigns.mark_days_off, do: assigns.days_off, else: []),
        list:
          assigns
          |> days_of_series(date, starts)
          |> Enum.map(&event(&1, known))
          |> Enum.sort_by(&order/1),
        legend: Enum.map(assigns.categories, &{get(&1, :label), tone(get(&1, :tone))}),
        push_go: to_js(assigns.on_navigate, assigns.target),
        push_move: to_js(assigns.on_move, assigns.target),
        push_slot: assigns.drawable && to_js(assigns.on_slot_select, assigns.target),
        text: JSON.encode!(announcements()),
        popup: @popup,
        # What every event needs to know.
        ui: %{
          id: assigns.id,
          format: assigns.time_format,
          marker: assigns.marker,
          on_select: assigns.on_select,
          target: assigns.target,
          moves: assigns.on_move != nil and assigns.movable,
          stretches: assigns.on_move != nil and assigns.resizable
        }
      )

    ~H"""
    <section
      id={@id}
      phx-hook=".EventCalendar"
      aria-label={@label}
      aria-busy={@loading && "true"}
      data-slot="event-calendar"
      data-view={@view}
      data-now={NaiveDateTime.to_iso8601(NaiveDateTime.truncate(@now, :second))}
      data-step={@step}
      data-slot-minutes={@slot_minutes}
      data-time-zone={@time_zone}
      data-shortcuts={@shortcuts}
      data-no-overlap={!@overlap}
      data-twelve={@time_format == "12"}
      data-on-go={@push_go}
      data-on-move={@push_move}
      data-on-slot={@push_slot}
      data-text={@text}
      class={
        cn([
          "relative flex h-160 min-w-0 flex-col overflow-hidden rounded-lg border bg-card text-xs text-card-foreground",
          @class
        ])
      }
      {@rest}
    >
      <.bar {bar_assigns(assigns)} />
      <.month
        :if={@view == "month"}
        {Map.take(assigns, ~w(id ui date today list starts weekends week_numbers days_off fixed_weeks max_events add_button loading on_navigate on_select on_slot_select target)a)}
      />
      <.hours
        :if={@view in ["week", "days", "day", "lanes"]}
        {Map.take(assigns, ~w(id ui view date today now now_line list starts weekends week_numbers days_off day_count time_format first_hour last_hour scroll_to hour_height interval slot_minutes on_slot_select target event lanes lanes_in lane lane_width time_zone zone loading)a)}
      />
      <.agenda
        :if={@view == "agenda"}
        {Map.take(assigns, ~w(id ui date today list agenda_days time_format loading on_select event)a)}
      />
      <div
        :if={@legend != [] or @footer != []}
        data-slot="event-calendar-footer"
        class="flex shrink-0 flex-wrap items-center gap-x-4 gap-y-2 border-t px-4 py-3 text-muted-foreground"
      >
        <ul :if={@legend != []} class="flex flex-wrap gap-x-4 gap-y-2">
          <li :for={{label, {dot, _token}} <- @legend} class="flex items-center gap-1.5">
            <span aria-hidden="true" class={["size-2 rounded-full", dot]}></span>{label}
          </li>
        </ul>
        {render_slot(@footer)}
      </div>
      <p :if={@ui.moves or @ui.stretches} id={"#{@id}-help"} hidden>
        <%= if @ui.moves do %>
          {dgettext("moja_ui", "Hold Shift and press the arrow keys to move it.")}
        <% end %>
        <%= if @ui.stretches do %>
          {dgettext("moja_ui", "With Alt and Shift they move its end, with Ctrl and Shift its start.")}
        <% end %>
      </p>
      <p id={"#{@id}-status"} role="status" phx-update="ignore" class="sr-only"></p>
      <p id={"#{@id}-loading"} role="status" class="sr-only">
        {if @loading, do: dgettext("moja_ui", "Loading")}
      </p>
      <div
        id={"#{@id}-hint"}
        popover="manual"
        phx-update="ignore"
        aria-hidden="true"
        class="fixed inset-auto m-0 max-w-72 rounded-md border-0 bg-foreground px-3 py-1.5 text-xs text-background open:animate-enter"
      >
      </div>
      <div
        :if={@view == "month"}
        id={"#{@id}-more"}
        popover
        data-popup="start"
        role="dialog"
        tabindex="-1"
        aria-labelledby={"#{@id}-more-title"}
        phx-update="ignore"
        class={[@popup, "w-64 p-2"]}
      >
        <p id={"#{@id}-more-title"} class="px-1 pb-1.5 font-medium"></p>
        <div role="list" class="grid gap-1"></div>
      </div>
      <div
        id={"#{@id}-layer"}
        popover="manual"
        phx-update="ignore"
        class="pointer-events-none fixed inset-0 m-0 size-full max-h-none max-w-none list-none overflow-visible border-0 bg-transparent p-0 text-xs text-foreground duration-(--motion-base) ease-enter"
      >
      </div>
    </section>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".EventCalendar">
      // The line of the present time, one tab stop for the free times, the menus, how many
      // events a day of the month has room for, and moving, stretching and drawing an event.
      // The server draws everything. While something is dragged nothing in the page changes: a
      // copy and a box for the new place are drawn in a layer that patches leave alone, and
      // the event itself is made faint with an animation, which a patch cannot take off.
      const DAY = 86400000;
      const HOLD = 250;
      const EDGE = 40;
      const ms = (iso) => Date.parse(`${iso.length === 10 ? `${iso}T00:00:00` : iso}Z`);
      const iso = (time, whole) => new Date(time).toISOString().slice(0, whole ? 10 : 19);
      const day = (time) => iso(time, true);

      export default {
        mounted() {
          this.layer = document.getElementById(`${this.el.id}-layer`);
          this.status = document.getElementById(`${this.el.id}-status`);
          this.listening = new AbortController();
          this.sizes = new ResizeObserver(() => this.fit());
          const { signal } = this.listening;
          const on = (target, type, fn, options) =>
            target.addEventListener(type, fn.bind(this), { signal, ...options });
          on(this.el, "keydown", this.key);
          on(this.el, "focusin", (e) => this.stop(e.target.closest("[data-cell]")));
          on(this.el, "focusout", (e) => this.range && !e.relatedTarget?.closest("[data-cell]") && this.unrange());
          on(this.el, "click", this.tap, { capture: true });
          on(this.el, "beforetoggle", (e) => {
            // The browser shows it next; the frame comes after that and before it is painted.
            if (e.newState === "open" && e.target.dataset.popup) requestAnimationFrame(() => this.open(e.target));
          }, { capture: true });
          on(this.el, "pointerdown", this.press);
          on(this.el, "pointerover", (e) => e.pointerType !== "touch" && this.near(e.target, 500));
          on(this.el, "pointerout", () => this.quiet(150));
          on(this.el, "focusin", (e) => e.target.matches(":focus-visible") && this.near(e.target, 0));
          on(this.el, "focusout", () => this.quiet());
          on(this.el, "moja:change", (e) => e.target.closest("[data-go]") && this.go(e.detail.value));
          on(this.el, "dragstart", (e) => this.pressed && e.preventDefault());
          on(this.el, "contextmenu", (e) => (this.pressed?.touch || this.drag) && e.preventDefault());
          on(this.el, "touchmove", (e) => this.drag && e.preventDefault(), { passive: false });
          on(window, "pointermove", this.follow);
          on(window, "pointerup", this.release);
          on(window, "pointercancel", (e) => {
            this.unpress();
            if (this.drag && !this.drag.waiting && e.pointerId === this.drag.id) this.back();
          });
          on(window, "scroll", this.moved, { capture: true, passive: true });
          on(window, "resize", this.moved);
          on(window, "blur", () => this.drag && !this.drag.waiting && this.back());
          on(window, "keydown", (e) => {
            if (e.key !== "Escape") return;
            this.quiet();
            if (this.range) this.unrange();
            else if (this.drag && !this.drag.waiting) this.back();
            else return;
            e.preventDefault();
            e.stopImmediatePropagation();
          }, { capture: true });
          on(window, "click", (e) => {
            if (!this.dragged) return;
            e.preventDefault();
            e.stopPropagation();
          }, { capture: true });
          this.clock();
          this.timer = setInterval(() => this.tick(), 20000);
          this.shown();
        },

        beforeUpdate() {
          const focus = document.activeElement;
          const cell = focus?.closest?.("[data-cell], [data-event]");
          this.focused = this.el.contains(cell) ? cell.id : null;
          this.inside = this.el.contains(focus);
        },

        updated() {
          this.clock();
          this.shown();
          this.show(this.tab);
          if (this.popup?.matches(":popover-open")) {
            if (this.popup.id.endsWith("-more")) this.rest();
            this.anchor();
          }
          if (this.range) this.unrange();
          if (this.drag && !this.drag.waiting) {
            const el = this.drag.data.event === undefined
              ? document.getElementById(this.drag.el.id)
              : this.event(this.drag.data);
            if (el && this.drag.mode !== "draw") this.fade(el);
            else if (el) this.drag.el = el;
            else this.finish();
          }
          const focused = this.focused && document.getElementById(this.focused);
          if (focused && document.activeElement === document.body) focused.focus({ preventScroll: true });
          // Another view has other parts: the keys go on from the bar.
          if (this.inside && document.activeElement === document.body)
            document.getElementById(`${this.el.id}-view`)?.focus({ preventScroll: true });
          this.stop(focused?.closest("[data-cell]"));
        },

        disconnected() {
          this.unpress();
          if (this.drag) this.back();
        },

        destroyed() {
          this.listening.abort();
          this.ack?.disconnect();
          this.sizes.disconnect();
          clearInterval(this.timer);
          clearTimeout(this.wait);
          clearTimeout(this.pressed?.timer);
          cancelAnimationFrame(this.raf);
        },

        text(name, values = {}) {
          const text = JSON.parse(this.el.dataset.text)[name];
          return Object.entries(values).reduce((all, [key, value]) => all.replace(`{${key}}`, value), text);
        },

        rtl() {
          return getComputedStyle(this.el).direction === "rtl";
        },

        // -- The time ------------------------------------------------------------

        clock() {
          if (this.el.dataset.now !== this.now) {
            this.now = this.el.dataset.now;
            this.since = Date.now();
          }
          this.tick();
        },

        tick() {
          const time = ms(this.now) + Date.now() - this.since;
          for (const line of this.el.querySelectorAll("[data-slot=event-calendar-now]")) {
            const { from, to, day } = line.dataset;
            const share = ((time - ms(day)) / 60000 - from) / (to - from);
            line.style.top = `${share * 100}%`;
            line.hidden = share < 0 || share > 1;
          }
        },

        // The hours begin at `scroll_to` when they are first shown.
        shown() {
          const weeks = this.el.querySelector("[data-weeks]");
          if (weeks !== this.weeks) {
            this.sizes.disconnect();
            if (weeks) this.sizes.observe(weeks);
            this.weeks = weeks;
          }
          this.fit();
          const hours = this.el.querySelector("[data-scroll-to]");
          if (hours === this.hours) return;
          this.hours = hours;
          if (hours) hours.scrollTop = Number(hours.dataset.scrollTo);
        },

        // -- How much a day has room for ------------------------------------------

        fit() {
          if (!this.weeks) return;
          for (const week of this.weeks.children) {
            // The row with the number is as high as an event: 6.5 steps, with 0.5 between
            // two of them and 1.5 above.
            const unit = week.querySelector("[data-foot]").offsetHeight / 6.5;
            const room = Math.floor((week.clientHeight - 7.5 * unit) / (7 * unit));
            const lines = Number(this.weeks.dataset.lines) || Math.max(1, room);
            const items = [...week.querySelectorAll("[data-line]")];
            for (const item of items) item.hidden = item.dataset.line >= lines;
            for (const cell of week.querySelectorAll("[data-day]")) {
              const count = this.behind(items, cell).length;
              const more = cell.querySelector("[data-more]");
              if (more.hidden !== !count) more.hidden = !count;
              if (!count || more.dataset.count === `${count}`) continue;
              more.dataset.count = count;
              more.firstElementChild.textContent = this.text("more", { count });
              more.setAttribute("aria-label", this.text("more_on", { count, day: cell.dataset.name }));
            }
          }
        },

        behind(items, { dataset: { column } }) {
          return items.filter(
            ({ hidden, dataset }) => hidden && +dataset.first <= +column && +column <= +dataset.last,
          );
        },

        // The events of a day that are not shown, as copies: they are chosen and moved as the others.
        rest() {
          const cell = document.getElementById(this.invoker?.id)?.closest("[data-day]");
          const items = cell ? this.behind([...cell.parentElement.querySelectorAll("[data-line]")], cell) : [];
          if (!items.length) return this.popup.hidePopover();
          const [title, list] = this.popup.children;
          title.textContent = cell.dataset.name;
          const at = [...list.children].findIndex((item) => item.contains(document.activeElement));
          list.replaceChildren(
            ...items.map((item) => {
              const copy = document.createElement("div");
              copy.setAttribute("role", "listitem");
              const event = item.querySelector("[data-event]").cloneNode(true);
              for (const node of [event, ...event.querySelectorAll("[id]")]) node.removeAttribute("id");
              for (const grip of event.querySelectorAll("[data-resize]")) grip.remove();
              event.classList.add("rounded-s-xs", "rounded-e-xs");
              copy.append(event);
              return copy;
            }),
          );
          if (at >= 0) list.children[Math.min(at, items.length - 1)].firstElementChild.focus();
        },

        // -- The menus -------------------------------------------------------------

        tap(e) {
          const button = e.target.closest("[popovertarget]");
          if (button) {
            this.invoker = button;
            // Safari gives a pressed button no focus, and the popup gives it back to who had it.
            button.focus({ preventScroll: true });
          }
          const tab = e.target.closest("[role=tab]");
          if (tab) this.show(tab.id);
          // It has none after a press in the popup either, and Escape gives it back from inside only.
          const popup = e.target.closest("[data-popup]");
          if (popup && !popup.contains(document.activeElement))
            (e.target.closest("button, input, select, [tabindex]") ?? popup.querySelector("button"))?.focus({ preventScroll: true });
          if (e.target.closest("[role=menuitemradio], [data-popup] [data-event]")) this.popup?.hidePopover();
        },

        open(popup) {
          this.popup = popup;
          this.quiet();
          if (popup.id.endsWith("-more")) this.rest();
          if (!popup.matches(":popover-open")) return;
          this.anchor();
          const first = popup.querySelector("[data-go] [role=grid] [tabindex='0']") ?? popup.querySelector("[aria-checked=true], [aria-selected=true]") ?? popup.querySelector("button");
          (first ?? popup).focus({ preventScroll: true });
        },

        moved() {
          this.quiet();
          this.anchor();
          if (this.range) this.mark(this.range);
        },

        // The date that was chosen under the title, sent as the arrows send theirs.
        go(date) {
          this.popup?.hidePopover();
          if (date) this.push(this.el.dataset.onGo, { date, view: this.el.dataset.view });
        },

        // -- The hints -------------------------------------------------------------

        // Under a button its name, and under an event what it has no room for.
        near(target, delay) {
          clearTimeout(this.wait);
          const hint = document.getElementById(`${this.el.id}-hint`);
          if (hint.contains(target)) return;
          const el = target.closest("[data-hint], [data-event]");
          if (!el || this.drag || el.closest("[data-ghost]")) return;
          this.wait = setTimeout(() => {
            if (!el.isConnected || this.drag || this.pressed || this.popup?.contains(el) === false && this.popup.matches(":popover-open")) return;
            const lines = el.dataset.hint ? [el.dataset.hint] : this.cut(el) ? this.full(el) : [];
            if (!lines.length) return this.quiet();
            hint.replaceChildren(
              ...lines.map((text, index) => {
                const line = document.createElement("div");
                if (!index && lines.length > 1) line.className = "font-medium";
                line.textContent = text;
                return line;
              }),
            );
            if (!hint.matches(":popover-open")) hint.showPopover();
            const at = el.getBoundingClientRect();
            const { clientWidth, clientHeight } = document.documentElement;
            const { offsetWidth: width, offsetHeight: height } = hint;
            const under = at.bottom + 6;
            const y = under + height > clientHeight - 8 ? at.top - height - 6 : under;
            hint.style.left = `${Math.max(8, Math.min(at.x + (at.width - width) / 2, clientWidth - width - 8))}px`;
            hint.style.top = `${Math.max(8, y)}px`;
          }, delay);
        },

        quiet(delay) {
          clearTimeout(this.wait);
          const hint = document.getElementById(`${this.el.id}-hint`);
          const hide = () => hint?.matches(":popover-open") && hint.hidePopover();
          if (delay) this.wait = setTimeout(hide, delay);
          else hide();
        },

        // Whether some of the text of an event is cut off, or its time has no room.
        cut(event) {
          const parts = [...event.querySelectorAll("[data-body], .truncate, [class*=line-clamp]")];
          const time = event.querySelector("[data-time]");
          return (
            parts.some((el) => el.scrollWidth > el.clientWidth + 1 || el.scrollHeight > el.clientHeight + 1) ||
            (!!time && !time.offsetWidth)
          );
        },

        // Its name, and what is read out after it: when it is, and more.
        full(event) {
          const more = event.querySelector(":scope > .sr-only")?.textContent.replace(/^[\s,]+/, "").trim();
          return [event.dataset.label, more].filter(Boolean);
        },

        // Under its button, above it when there is more room, and never off the screen.
        anchor() {
          const { popup } = this;
          const button = document.getElementById(this.invoker?.id);
          if (!button || !popup?.matches(":popover-open")) return;
          const at = button.getBoundingClientRect();
          const { clientWidth, clientHeight } = document.documentElement;
          const [width, height] = [popup.offsetWidth, popup.offsetHeight];
          const x = (popup.dataset.popup === "end") !== this.rtl() ? at.right - width : at.left;
          const under = at.bottom + 4;
          const y = under + height > clientHeight - 8 && at.top - 4 - height >= 8 ? at.top - 4 - height : under;
          popup.style.left = `${Math.max(8, Math.min(x, clientWidth - width - 8))}px`;
          popup.style.top = `${Math.max(8, Math.min(y, clientHeight - height - 8))}px`;
        },

        // The part of the settings that is shown. The server does not know it.
        show(id) {
          const own = id && document.getElementById(id);
          if (!own) return;
          this.tab = id;
          for (const tab of own.parentElement.children) {
            const chosen = tab === own;
            tab.setAttribute("aria-selected", chosen);
            tab.tabIndex = chosen ? 0 : -1;
            document.getElementById(tab.getAttribute("aria-controls")).hidden = !chosen;
          }
        },

        // The arrows in the menu and in the row of tabs.
        walk(e, item) {
          const items = [...item.parentElement.querySelectorAll(`[role=${item.getAttribute("role")}]`)];
          const tab = item.getAttribute("role") === "tab";
          const flip = this.rtl() ? -1 : 1;
          const by = tab ? { ArrowRight: flip, ArrowLeft: -flip } : { ArrowDown: 1, ArrowUp: -1 };
          const to = by[e.key]
            ? items.at((items.indexOf(item) + by[e.key]) % items.length)
            : { Home: items[0], End: items.at(-1) }[e.key];
          if (e.key === "Tab" && !tab) this.popup?.hidePopover();
          if (!to) return false;
          e.preventDefault();
          to.focus();
          if (tab) this.show(to.id);
          return true;
        },

        // -- Keys ----------------------------------------------------------------

        cells() {
          return [...this.el.querySelectorAll("[data-cell]")];
        },

        // The free days and times are one tab stop: the last one that had the focus.
        stop(cell) {
          if (!cell) return;
          for (const el of this.cells()) el.tabIndex = el === cell ? 0 : -1;
        },

        key(e) {
          if (e.metaKey) return;
          const item = e.target.closest("[role=menuitemradio], [role=tab]");
          if (item && !e.altKey && !e.ctrlKey && !e.shiftKey && this.walk(e, item)) return;
          if (this.view(e)) return;
          const flip = this.rtl() ? -1 : 1;
          const side = { ArrowRight: flip, ArrowLeft: -flip }[e.key];
          const down = { ArrowDown: 1, ArrowUp: -1 }[e.key];
          const event = e.target.closest("[data-event]");
          if (event && e.shiftKey && (side || down)) {
            const { movable, stretch } = event.dataset;
            if (e.altKey !== e.ctrlKey && stretch !== undefined) {
              e.preventDefault();
              return this.stretch(event, e.altKey ? "end" : "start", side, down);
            }
            if (e.altKey || e.ctrlKey || movable === undefined) return;
            e.preventDefault();
            return this.nudge(event, side, down);
          }
          if (e.altKey || e.ctrlKey) return;
          const cell = e.target.closest("[data-cell]");
          if (!cell) return;
          if (this.range && (e.key === "Enter" || e.key === " ")) {
            e.preventDefault();
            const range = this.range;
            this.unrange();
            return this.slot(range);
          }
          if (e.shiftKey && !(this.el.dataset.onSlot && (side || down))) return;
          const cells = this.cells();
          const row = cells.filter((el) => el.dataset.row === cell.dataset.row);
          const column = cells.filter((el) => el.dataset.column === cell.dataset.column);
          const hours = !this.weeks;
          const line = side ? row : column;
          let to;
          if (e.shiftKey && side && hours) return e.preventDefault();
          if (side || down) {
            to = line[line.indexOf(cell) + (side || down)];
            // Off the end of a week the month goes on in the next one.
            if (!to && side && !hours) to = cells[cells.indexOf(cell) + side];
          } else if (e.key === "Home") to = (hours ? column : row)[0];
          else if (e.key === "End") to = (hours ? column : row).at(-1);
          else return;
          e.preventDefault();
          const from = e.shiftKey && (this.from ?? cell);
          if (!from) this.unrange();
          to?.focus();
          if (from && to) this.take(from, to);
        },

        // The key of a view, unless a person is typing.
        view(e) {
          if (this.el.dataset.shortcuts === undefined || e.altKey || e.ctrlKey || e.shiftKey || e.repeat) return false;
          if (this.drag || e.target.closest("input:not([type=checkbox]), select, textarea, [contenteditable]")) return false;
          const other = e.target.closest("[role=dialog], dialog");
          if (other && !other.dataset.popup) return false;
          const item = [...this.el.querySelectorAll("[data-key]")].find((el) => el.dataset.key === e.key.toLowerCase());
          if (!item || !item.dataset.key) return false;
          e.preventDefault();
          if (item.getAttribute("aria-checked") !== "true") item.click();
          return true;
        },

        // The free times or days from one to another, before Enter sends them.
        take(from, to) {
          this.from = from;
          this.range = this.between(this.free(from), this.free(to));
          this.mark(this.range);
          this.status.textContent = this.words(this.range);
        },

        unrange() {
          if (this.range && !this.drag) this.finish();
          this.range = this.from = null;
        },

        free(cell) {
          const read = (name) => cell.getAttribute(`phx-value-${name}`) ?? undefined;
          return { start: read("start"), end: read("end"), all_day: read("all_day") === "true", lane: read("lane") };
        },

        between(one, other) {
          const [start, end] = [one.start < other.start ? one.start : other.start, one.end > other.end ? one.end : other.end];
          return { ...one, start, end };
        },

        nudge(el, side, down) {
          if (this.drag || this.ack) return;
          const { start, end, allDay } = el.dataset;
          const whole = allDay !== undefined;
          const month = !!this.weeks;
          if (down && whole && !month) return;
          const lane = side && !month && el.dataset.lane !== undefined && this.beside(el, side);
          if (lane === null) return;
          const by = lane ? lane.by : side
            ? side * this.day(el, side)
            : down * (month ? 7 * DAY : Number(this.el.dataset.step) * 60000);
          const to = { start: iso(ms(start) + by, whole), end: iso(ms(end) + by, whole), all_day: whole };
          if (lane) to.lane = lane.lane;
          this.try(el, to);
        },

        // One end of the event, by days where it is a bar and by steps by the hour.
        stretch(el, edge, side, down) {
          if (this.drag || this.ack) return;
          const { start, end, allDay, stretch } = el.dataset;
          const whole = allDay !== undefined;
          const step = Number(this.el.dataset.step) * 60000;
          if (stretch === "height" ? side : down && !this.weeks) return;
          const by = stretch === "height" ? down * step : side ? side * DAY : down * 7 * DAY;
          const times = { start: ms(start), end: ms(end) };
          times[edge] += by;
          if (times.end - times.start < (whole ? 0 : step)) return;
          this.try(el, { start: iso(times.start, whole), end: iso(times.end, whole), all_day: whole });
        },

        try(el, to) {
          if (!this.taken(to, el.dataset)) return this.send(el, to);
          this.status.textContent = this.text("taken");
        },

        // The column beside, which in a week may be on the next day. None at the edge.
        beside(el, side) {
          const own = el.closest("[data-day]");
          const columns = [...own.parentElement.children].filter((c) => c.dataset.lane !== undefined);
          const next = columns[columns.indexOf(own) + side];
          return next ? { lane: next.dataset.lane, by: ms(next.dataset.day) - ms(own.dataset.day) } : null;
        },

        // Moved by keys it may be where it cannot be seen: under the head, or in a lane further on.
        reveal(el) {
          const hours = this.el.querySelector("[data-scroll-to]");
          if (!hours?.contains(el)) return;
          const box = hours.getBoundingClientRect();
          const own = el.getBoundingClientRect();
          const flip = this.rtl();
          const gutter = hours.querySelector("[data-gutter]").offsetWidth;
          const head = el.closest("[data-head]") ? 0 : hours.querySelector("[data-head]").offsetHeight;
          const by = (from, to, lo, hi) => (from < lo ? from - lo : to > hi ? Math.min(to - hi, from - lo) : 0);
          hours.scrollBy({
            left: by(own.left, own.right, box.left + (flip ? 0 : gutter), box.right - (flip ? gutter : 0)),
            top: head && by(own.top, own.bottom, box.top + head, box.bottom),
            behavior: "instant",
          });
        },

        // A day on, over the days that are not shown.
        day(el, side) {
          const days = [...new Set([...this.el.querySelectorAll("[data-day]")].map((d) => d.dataset.day))].sort();
          const own = el.dataset.start.slice(0, 10);
          const next = days[days.indexOf(own) + side];
          return days.includes(own) && next ? Math.abs(ms(next) - ms(own)) : DAY;
        },

        // -- Dragging ------------------------------------------------------------

        // The events on the calendar itself, not their copies.
        events() {
          return [...this.el.querySelectorAll("[data-event]")].filter((el) => !el.closest("[data-popup]"));
        },

        // An event is found by its value, and in a series by its day too.
        event({ event, repeatDay }) {
          return this.events().find((el) => el.dataset.event === event && el.dataset.repeatDay === repeatDay);
        },

        press(e) {
          this.quiet();
          if (this.drag || this.ack || e.button !== 0 || !e.isPrimary) return;
          const edge = e.target.closest("[data-resize]");
          const event = e.target.closest("[data-event]");
          const cell = !event && this.el.dataset.onSlot ? e.target.closest("[data-cell]") : null;
          const el = cell ?? (edge || event?.dataset.movable !== undefined ? event : null);
          if (!el) return;
          const mode = cell ? "draw" : (edge?.dataset.resize ?? "move");
          const pressed = { el, mode, id: e.pointerId, x: e.clientX, y: e.clientY };
          this.pressed = pressed;
          if (e.pointerType !== "touch") return;
          pressed.touch = true;
          pressed.timer = setTimeout(() => this.lift(pressed), HOLD);
        },

        unpress() {
          clearTimeout(this.pressed?.timer);
          this.pressed = null;
        },

        follow(e) {
          const p = this.pressed;
          if (p?.id === e.pointerId) {
            const far = Math.hypot(e.clientX - p.x, e.clientY - p.y);
            if (p.touch) {
              if (far > 10) this.unpress();
            } else if (far > 4) this.lift(p);
          }
          if (this.drag?.id === e.pointerId) this.point = { x: e.clientX, y: e.clientY };
        },

        lift({ el, mode, id, x, y }) {
          this.unpress();
          this.unrange();
          if (!el.isConnected) return;
          const box = el.getBoundingClientRect();
          this.point = { x, y };
          this.paced = undefined;
          this.drag = { id, el, mode, grab: { x: x - box.x, y: y - box.y }, data: { ...el.dataset } };
          this.layer.style.setProperty("--tone", mode === "draw" ? "var(--primary)" : el.style.getPropertyValue("--tone"));
          if (mode === "draw") this.drag.free = this.free(el);
          else this.fade(this.event(el.dataset) ?? el);
          if (mode === "move") this.copy(el, box);
          this.popup?.matches(":popover-open") && this.popup.hidePopover();
          this.layer.showPopover();
          this.drag.offset = mode === "move" ? this.offset() : 0;
          this.frame();
        },

        copy(el, box) {
          const ghost = el.cloneNode(true);
          for (const node of [ghost, ...ghost.querySelectorAll("*")])
            for (const { name } of [...node.attributes])
              if (/^(id|phx-|data-(event|movable|stretch|start|end|all-day|lane|repeat-day)|aria-describedby)/.test(name)) node.removeAttribute(name);
          ghost.classList.add("shadow-lg", "rounded-s-xs", "rounded-e-xs");
          ghost.inert = true;
          ghost.setAttribute("aria-hidden", "true");
          Object.assign(ghost.style, {
            position: "absolute", inset: "0 auto auto 0", margin: "0", cursor: "grabbing", pointerEvents: "auto",
            width: `${box.width}px`, height: `${box.height}px`,
            backgroundColor: "color-mix(in oklab, var(--tone) 20%, var(--card))",
          });
          ghost.setAttribute("data-ghost", "");
          this.drag.ghost = ghost;
          this.drag.when = this.when(ghost, box);
          this.layer.replaceChildren(ghost);
        },

        // Where the copy shows its new time, by the hour. It is made wide and high enough for
        // it, however little of the event could be seen.
        when(ghost, box) {
          const day = this.el.querySelector("[data-from]");
          if (!day) return null;
          const whole = this.drag.data.allDay !== undefined;
          const body = ghost.querySelector("[data-body]");
          let time = ghost.querySelector("[data-time]");
          const room = Math.max(box.width, day.getBoundingClientRect().width - 16, 120);
          ghost.style.width = `${whole ? box.width : room}px`;
          if (time) {
            body.className = "flex min-w-0 flex-1 flex-col px-1.5 pt-1 leading-4.5";
            time.className = "block whitespace-nowrap text-foreground/70 tabular-nums";
            ghost.style.height = `${Math.max(box.height, 42)}px`;
          } else {
            time = document.createElement("span");
            time.className = whole
              ? "ms-auto shrink-0 px-1.5 tabular-nums"
              : "absolute inset-x-0 bottom-0 px-1.5 tabular-nums";
            ghost.append(time);
          }
          return time;
        },

        places() {
          return [...this.el.querySelectorAll("[data-day]:not([data-slot])")];
        },

        // The place under the pointer. The head with the whole days lies over the hours.
        place() {
          const { x, y } = this.point;
          const within = (el) => {
            const b = el.getBoundingClientRect();
            return x >= b.left && x < b.right && y >= b.top && y < b.bottom;
          };
          const places = this.places();
          return places.filter((el) => el.dataset.from === undefined).find(within) || places.find(within);
        },

        // The place of the same kind that the pointer is over or beside: while an end or a
        // free time is dragged the pointer may leave the calendar.
        nearest(timed) {
          const own = this.place();
          if (own && (own.dataset.from !== undefined) === timed) return own;
          const far = (el) => {
            const b = el.getBoundingClientRect();
            const off = (n, lo, hi) => Math.max(lo - n, 0, n - hi + 1);
            return off(this.point.x, b.left, b.right) + off(this.point.y, b.top, b.bottom) * 3;
          };
          return this.places()
            .filter((el) => (el.dataset.from !== undefined) === timed)
            .reduce((best, el) => (!best || far(el) < far(best) ? el : best), null);
        },

        // The time at the pointer, in a day with hours.
        moment(place) {
          const { day, from, to } = place.dataset;
          const box = place.getBoundingClientRect();
          return ms(day) + (Number(from) + ((this.point.y - box.y) / box.height) * (to - from)) * 60000;
        },

        // How far into the event it was taken hold of, in days or in time.
        offset() {
          const place = this.place();
          const { start, allDay } = this.drag.data;
          // A copy in the list of the rest is not on its own day.
          if (!place || !this.event(this.drag.data)?.checkVisibility()) return 0;
          if (place.dataset.from === undefined) return ms(place.dataset.day) - ms(start.slice(0, 10));
          return allDay === undefined ? this.moment(place) - ms(start) : 0;
        },

        fade(el) {
          if (this.faded?.effect.target === el) return;
          this.faded?.cancel();
          this.faded = el.animate({ opacity: [0.35, 0.35] }, { duration: 1, fill: "forwards" });
          this.drag.el = el;
        },

        frame() {
          if (!this.drag || this.drag.waiting) return;
          this.carry();
          this.scroll();
          this.aim();
          this.raf = requestAnimationFrame(() => this.frame());
        },

        carry() {
          const { grab, ghost } = this.drag;
          if (ghost) ghost.style.translate = `${this.point.x - grab.x}px ${this.point.y - grab.y}px`;
        },

        // How many frames of 60 in a second have gone by, so that a slow or a fast screen
        // scrolls at the same speed. After a long halt it does not leap.
        elapsed() {
          const now = performance.now();
          const gone = Math.min((now - (this.paced ?? now)) / (1000 / 60), 6);
          this.paced = now;
          return gone;
        },

        scroll() {
          const frames = this.elapsed();
          const hours = this.el.querySelector("[data-scroll-to]") ?? this.weeks;
          if (!hours) return;
          const box = hours.getBoundingClientRect();
          const { x, y } = this.point;
          const top = box.top + Number(this.el.querySelector("[data-head]")?.offsetHeight || 0);
          const speed = (n, lo, hi) => (n < lo ? 0 : n < lo + EDGE ? -Math.ceil(8 * frames) : n > hi - EDGE ? Math.ceil(8 * frames) : 0);
          hours.scrollBy({ left: speed(x, box.left, box.right), top: speed(y, top, box.bottom), behavior: "instant" });
        },

        // Where the event would go, and whether it may.
        aim() {
          const { mode, data } = this.drag;
          const to = mode === "draw" ? this.drawn() : mode === "move" ? this.carried() : this.stretched(mode);
          this.drag.to = to;
          this.drag.bad = !!to && this.taken(to, data);
          this.mark(to, this.drag.bad);
          this.tell(to ?? { ...data, all_day: data.allDay !== undefined });
        },

        // From the free time or day that was pressed to the one at the pointer.
        drawn() {
          const { free } = this.drag;
          if (free.all_day) {
            const { day } = this.nearest(false).dataset;
            return this.between(free, { start: day, end: day });
          }
          // It stays in the column where it began.
          const place = document.getElementById(this.drag.el.id)?.closest("[data-day]");
          if (!place) return null;
          const { day, from, to } = place.dataset;
          const slot = Number(this.el.dataset.slotMinutes) * 60000;
          const [first, last] = [ms(day) + from * 60000, ms(day) + to * 60000];
          const at = first + Math.floor((this.moment(place) - first) / slot) * slot;
          const start = Math.max(first, Math.min(at, last - slot));
          return this.between(free, { start: iso(start), end: iso(Math.min(start + slot, last)) });
        },

        stretched(edge) {
          const { start, end, allDay, stretch } = this.drag.data;
          const whole = allDay !== undefined;
          const times = { start: ms(start), end: ms(end) };
          const step = Number(this.el.dataset.step) * 60000;
          if (stretch === "height") {
            times[edge] = Math.round(this.moment(this.nearest(true)) / step) * step;
            if (edge === "end") times.end = Math.max(times.end, times.start + step);
            else times.start = Math.min(times.start, times.end - step);
          } else {
            const at = ms(this.nearest(false).dataset.day);
            // An event with times keeps the time of its end.
            const keep = whole ? 0 : times[edge] % DAY;
            times[edge] = at + keep;
            if (times.end - times.start < (whole ? 0 : step)) times[edge] = ms(edge === "end" ? end : start);
            if (whole && edge === "end") times.end = Math.max(at, times.start);
          }
          return { start: iso(times.start, whole), end: iso(times.end, whole), all_day: whole };
        },

        carried() {
          const { data, offset } = this.drag;
          const place = this.place();
          if (!place) return null;
          const whole = data.allDay !== undefined;
          const span = ms(data.end) - ms(data.start);
          const { day, from, to: until } = place.dataset;
          let to;
          if (from === undefined) {
            // A month keeps the time of an event; the row of whole days takes it off.
            const all = whole || place.hasAttribute("data-whole");
            const start = ms(day) - (offset % DAY ? 0 : offset) + (all ? 0 : ms(data.start) % DAY);
            to = { start: iso(start, all), end: iso(start + (whole || !all ? span : 0), all), all_day: all };
          } else {
            const step = Number(this.el.dataset.step) * 60000;
            const first = ms(day) + from * 60000;
            const last = ms(day) + until * 60000;
            const length = whole ? 3600000 : span;
            const at = Math.round((this.moment(place) - (whole ? 0 : offset)) / step) * step;
            // One that began on the day before may do so again.
            const start = Math.min(offset > this.moment(place) - first ? at : Math.max(at, first), last - step);
            to = { start: iso(start), end: iso(start + length), all_day: false };
          }
          if (place.dataset.lane !== undefined) to.lane = place.dataset.lane;
          return to;
        },

        // Whether another event has that time, where that is not allowed.
        taken(to, { event, repeatDay, lane }) {
          if (this.el.dataset.noOverlap === undefined || !to) return false;
          const own = to.lane ?? lane;
          const last = (end, whole) => ms(end) + (whole ? DAY : 0);
          return this.events().some(({ dataset: d }) => {
            const whole = d.allDay !== undefined;
            return (
              whole === to.all_day && !(d.event === event && d.repeatDay === repeatDay) &&
              (d.lane === undefined || d.lane === own) &&
              ms(d.start) < last(to.end, to.all_day) && ms(to.start) < last(d.end, whole)
            );
          });
        },

        // The boxes that show where it would be: one by the hour, one for each week in a month.
        boxes({ start, end, all_day, lane }) {
          const own = lane ?? this.drag?.data.lane;
          const places = this.places().filter((el) => el.dataset.lane === undefined || el.dataset.lane === own);
          const timed = places.filter((el) => el.dataset.from !== undefined);
          const gap = this.rtl() ? 14 : 0;
          if (timed.length && !all_day && ms(end) - ms(start) < DAY) {
            return timed.flatMap((el) => {
              const first = ms(el.dataset.day) + el.dataset.from * 60000;
              const last = ms(el.dataset.day) + el.dataset.to * 60000;
              const [top, bottom] = [Math.max(ms(start), first), Math.min(ms(end), last)];
              if (bottom <= top) return [];
              const box = el.getBoundingClientRect();
              const pixel = box.height / (last - first);
              return [{ x: box.x + 2 + gap, y: box.y + (top - first) * pixel, width: box.width - 16, height: (bottom - top) * pixel }];
            });
          }
          const [from, to] = [start.slice(0, 10), day(all_day ? ms(end) : Math.max(ms(start), ms(end) - 1))];
          const rows = new Map();
          for (const el of places) {
            if (el.dataset.from !== undefined || el.dataset.day < from || el.dataset.day > to) continue;
            const box = el.getBoundingClientRect();
            const row = rows.get(box.y) ?? { left: box.left, right: box.right };
            rows.set(box.y, { left: Math.min(row.left, box.left), right: Math.max(row.right, box.right) });
          }
          return [...rows].map(([y, { left, right }]) => ({ x: left + 4, y: y + 6, width: right - left - 8, height: 26 }));
        },

        mark(to, bad = false) {
          const boxes = to ? this.boxes(to) : [];
          const spots = [...this.layer.querySelectorAll("[data-spot]")];
          while (spots.length > boxes.length) spots.pop().remove();
          while (spots.length < boxes.length) {
            const spot = document.createElement("div");
            spot.setAttribute("data-spot", "");
            this.layer.prepend(spot);
            spots.push(spot);
          }
          boxes.forEach(({ x, y, width, height }, index) => {
            const spot = spots[index];
            spot.className =
              "absolute overflow-hidden rounded-xs border border-dashed px-1.5 py-1 text-[0.6875rem] leading-none font-medium tabular-nums " +
              (bad ? "border-destructive bg-destructive/10 text-destructive" : "border-(color:--tone)/60 bg-(color:--tone)/10 text-foreground");
            Object.assign(spot.style, { translate: `${x}px ${y}px`, width: `${width}px`, height: `${height}px` });
            const moves = this.drag?.mode === "move";
            const text = index ? "" : bad ? this.text("taken") : to.all_day || moves ? "" : this.span(to);
            if (spot.textContent !== text) spot.textContent = text;
          });
          if (!this.drag && boxes.length) {
            this.layer.style.setProperty("--tone", "var(--primary)");
            if (!this.layer.matches(":popover-open")) this.layer.showPopover();
          }
        },

        tell({ start, end, all_day }) {
          const { when, bad } = this.drag;
          const text = bad ? this.text("taken") : all_day ? this.text("whole") : this.span({ start, end });
          if (when && when.textContent !== text) when.textContent = text;
        },

        span({ start, end }) {
          return `${this.time(start)} – ${this.time(end)}`;
        },

        time(at) {
          const [hour, minute] = at.slice(11, 16).split(":");
          if (this.el.dataset.twelve === undefined) return `${hour}:${minute}`;
          return `${hour % 12 || 12}:${minute} ${this.text(hour < 12 ? "am" : "pm")}`;
        },

        release(e) {
          this.unpress();
          if (this.drag?.id !== e.pointerId || this.drag.waiting) return;
          this.dragged = true;
          setTimeout(() => (this.dragged = false));
          // A quick hand, or a slow machine: no frame has seen the last place yet.
          this.point = { x: e.clientX, y: e.clientY };
          this.carry();
          this.aim();
          const { to, bad, data, el, mode } = this.drag;
          if (bad) this.status.textContent = this.text("taken");
          if (mode === "draw") {
            this.finish();
            return bad || !to || this.slot(to);
          }
          const same =
            to?.start === data.start && to.end === data.end && to.all_day === (data.allDay !== undefined);
          if (!to || bad || (same && (to.lane ?? data.lane) === data.lane)) return this.back();
          this.drag.waiting = true;
          this.send(el, to);
        },

        push(ops, value) {
          const all = JSON.parse(ops || "[]").map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...value } }] : [op, args],
          );
          this.liveSocket.execJS(this.el, JSON.stringify(all));
        },

        // Free times, as a press on one of them sends them.
        slot({ start, end, all_day, lane }) {
          this.push(this.el.dataset.onSlot, {
            start, end, all_day: `${all_day}`, lane, time_zone: all_day ? undefined : this.el.dataset.timeZone,
          });
        },

        send(el, to) {
          const before = { ...el.dataset };
          const { event: item, label } = before;
          // What is not there is left out of the message.
          const value = {
            id: this.el.id, item, lane: before.lane, repeat_day: before.repeatDay,
            time_zone: this.el.dataset.timeZone, ...to,
          };
          this.push(this.el.dataset.onMove, value);
          const sent = "data-phx-ref-src";
          const answered = () => {
            if (this.el.hasAttribute(sent)) return;
            this.ack?.disconnect();
            this.ack = null;
            const there = (e) => e?.dataset.start === to.start && e.dataset.end === to.end && e.dataset.lane === value.lane;
            // When all of a series was moved, its days have new names.
            const now = this.event(before) || this.events().find((e) => e.dataset.event === item && there(e));
            // An event that went to a day that is not shown was moved too, and so was one that
            // the server put in another place than the one it was dropped at.
            const moved =
              !now || there(now) || ["start", "end", "lane"].some((name) => now.dataset[name] !== before[name]);
            const longer = ms(to.end) - ms(to.start) !== ms(before.end) - ms(before.start) && (before.allDay !== undefined) === to.all_day;
            const when = now ? now.dataset.when : this.words(to);
            this.status.textContent = this.text(!moved ? "refused" : longer ? "stretched" : "moved", { label, when });
            if (!this.drag && now) {
              if (document.activeElement === document.body) now.focus({ preventScroll: true });
              if (document.activeElement === now) this.reveal(now);
            }
            if (!this.drag) return;
            if (moved) this.finish();
            else this.back();
          };
          this.ack = new MutationObserver(answered);
          this.ack.observe(this.el, { attributeFilter: [sent] });
          if (!this.el.hasAttribute(sent)) requestAnimationFrame(answered);
        },

        // A time in words. The server has the name of a day that is shown.
        words({ start, end, all_day }) {
          const shown = this.places().filter((el) => el.dataset.name);
          const name = (at) => shown.find((el) => el.dataset.day === at.slice(0, 10))?.dataset.name ?? new Intl.DateTimeFormat(document.documentElement.lang || undefined, {
            weekday: "long", day: "numeric", month: "long", timeZone: "UTC",
          }).format(ms(at));
          if (!all_day) return `${name(start)}, ${this.span({ start, end })}`;
          return start === end ? name(start) : `${name(start)} – ${name(end)}`;
        },

        // The copy goes back to where the event is.
        back() {
          const { data, ghost, mode } = this.drag;
          const el = mode !== "draw" && this.event(data);
          const { transitionDuration, transitionTimingFunction: easing } = getComputedStyle(this.layer);
          const duration = parseFloat(transitionDuration) * 1000;
          this.drag.waiting = true;
          this.mark(null);
          if (!ghost || !el || !el.checkVisibility() || !duration) return this.finish();
          ghost.style.pointerEvents = "none";
          const from = ghost.getBoundingClientRect();
          const to = el.getBoundingClientRect();
          this.glide?.cancel();
          this.glide = ghost.animate(
            [{ translate: `${from.x}px ${from.y}px` }, { translate: `${to.x}px ${to.y}px` }],
            { duration, easing, fill: "forwards" },
          );
          this.glide.onfinish = () => this.finish();
        },

        finish() {
          this.glide?.cancel();
          this.glide = null;
          this.faded?.cancel();
          this.faded = this.drag = null;
          this.layer.replaceChildren();
          if (this.layer.matches(":popover-open")) this.layer.hidePopover();
        },
      };
    </script>
    """
  end

  # -- The bar -------------------------------------------------------------------

  defp bar_assigns(assigns) do
    assigns
    |> Map.take(
      ~w(id view date today views day_count shortcuts target actions weekends week_numbers
         now_line mark_days_off add_button starts movable resizable drawable time_format time_zone
         time_zones first_hour last_hour interval slot_minutes step on_move on_slot_select on_settings)a
    )
    |> Map.merge(%{
      title: title(assigns),
      nav: assigns.on_navigate,
      previous: step(assigns, -1),
      next: step(assigns, 1),
      views: if(length(assigns.views) > 1, do: assigns.views, else: []),
      control: @control,
      square: @square,
      controls: @controls
    })
  end

  defp bar(assigns) do
    assigns = assign(assigns, :names, step_names(assigns.view))

    ~H"""
    <div
      data-slot="event-calendar-bar"
      class="flex shrink-0 flex-wrap items-center gap-x-2 gap-y-1 border-b px-2 py-2 text-xs"
    >
      <div class="flex min-w-0 flex-wrap items-center gap-1 max-sm:contents">
        <.button
          :if={@nav}
          variant="ghost"
          size="sm"
          id={"#{@id}-today"}
          class={@control}
          {go(@nav, @target, @today, @view)}
        >
          {dgettext("moja_ui", "Today")}
        </.button>
        <.view_menu :if={@nav && @views != []} {assigns} />
        <div :if={@nav} class="flex items-center">
          <.button
            variant="ghost"
            size="icon-sm"
            id={"#{@id}-previous"}
            class={@square}
            label={elem(@names, 0)}
            data-hint={elem(@names, 0)}
            {go(@nav, @target, @previous, @view)}
          >
            <.icon name="chevron-left" class="rtl:-scale-x-100" />
          </.button>
          <.button
            variant="ghost"
            size="icon-sm"
            id={"#{@id}-next"}
            class={@square}
            label={elem(@names, 1)}
            data-hint={elem(@names, 1)}
            {go(@nav, @target, @next, @view)}
          >
            <.icon name="chevron-right" class="rtl:-scale-x-100" />
          </.button>
        </div>
        <p
          id={"#{@id}-title"}
          data-slot="event-calendar-title"
          aria-live="polite"
          class={["py-1 text-sm font-semibold", if(@nav, do: "ms-3", else: "ms-2")]}
        >
          <button
            :if={@nav}
            type="button"
            id={"#{@id}-go"}
            class="-mx-1.5 -my-1 rounded-sm px-1.5 py-1 text-start transition-colors duration-(--motion-fast) hover:bg-accent aria-expanded:bg-accent pointer-coarse:min-h-9"
            popovertarget={"#{@id}-dates"}
            aria-haspopup="dialog"
            aria-describedby={"#{@id}-go-help"}
            data-hint={dgettext("moja_ui", "Go to a date")}
          >{@title}</button>
          <%= if !@nav do %>
            {@title}
          <% end %>
        </p>
        <.dates :if={@nav} {assigns} />
      </div>
      <div
        :if={@on_settings || @actions != []}
        class="ms-auto flex flex-wrap items-center gap-2"
      >
        <.settings_menu :if={@on_settings} {assigns} />
        <span
          :if={@actions != []}
          class={["flex flex-wrap items-center gap-2", @controls]}
        >
          {render_slot(@actions)}
        </span>
      </div>
    </div>
    """
  end

  # The month to choose a date from, under the title. The hook sends the date.
  defp dates(assigns) do
    assigns = assign(assigns, :popup, @popup)

    ~H"""
    <span id={"#{@id}-go-help"} hidden>{dgettext("moja_ui", "Go to a date")}</span>
    <div
      id={"#{@id}-dates"}
      popover
      data-popup="start"
      data-go
      role="dialog"
      aria-label={dgettext("moja_ui", "Go to a date")}
      class={[@popup, "w-auto"]}
    >
      <.calendar
        id={"#{@id}-date"}
        value={@date}
        month={@date}
        today={@today}
        week_starts_on={rem(@starts, 7)}
        caption="dropdown"
        min={Date.new!(@date.year - 50, 1, 1)}
        max={Date.new!(@date.year + 50, 12, 31)}
      />
    </div>
    """
  end

  defp step_names(view) do
    case view do
      "month" ->
        {dgettext("moja_ui", "Previous month"), dgettext("moja_ui", "Next month")}

      "week" ->
        {dgettext("moja_ui", "Previous week"), dgettext("moja_ui", "Next week")}

      view when view in ["day", "lanes"] ->
        {dgettext("moja_ui", "Previous day"), dgettext("moja_ui", "Next day")}

      _some_days ->
        {dgettext("moja_ui", "Previous"), dgettext("moja_ui", "Next")}
    end
  end

  # The browser opens and closes it (`popover`); the hook puts it at the button and moves
  # the focus in it.
  defp view_menu(assigns) do
    assigns = assign(assigns, :popup, @popup)

    ~H"""
    <button
      type="button"
      data-slot="button"
      id={"#{@id}-view"}
      class={cn([button_variants(variant: "ghost", size: "sm"), @control, "gap-1"])}
      popovertarget={"#{@id}-views"}
      aria-haspopup="menu"
    >
      <span class="sr-only">{dgettext("moja_ui", "View")}:</span>
      {view_name(@view, @day_count)}
      <.icon name="chevron-down" class="size-4 opacity-60" />
    </button>
    <div
      id={"#{@id}-views"}
      popover
      data-popup="start"
      role="menu"
      aria-labelledby={"#{@id}-views-title"}
      class={[@popup, "min-w-44 p-1"]}
    >
      <p id={"#{@id}-views-title"} role="presentation" class="px-2 py-1.5 text-muted-foreground">
        {dgettext("moja_ui", "Select view")}
      </p>
      <button
        :for={view <- @views}
        type="button"
        role="menuitemradio"
        id={"#{@id}-view-#{view}"}
        tabindex="-1"
        aria-checked={to_string(view == @view)}
        aria-keyshortcuts={@shortcuts && view_key(view, @day_count)}
        data-key={@shortcuts && String.downcase(view_key(view, @day_count) || "")}
        class="flex h-7 w-full cursor-default items-center gap-4 rounded-sm px-2 text-start text-sm outline-hidden select-none hover:bg-accent hover:text-accent-foreground focus:bg-accent focus:text-accent-foreground aria-checked:font-medium pointer-coarse:h-9"
        {go(@nav, @target, @date, view)}
      >
        {view_name(view, @day_count)}
        <kbd
          :if={@shortcuts && view_key(view, @day_count)}
          aria-hidden="true"
          class="ms-auto inline-flex size-5 items-center justify-center rounded-xs border bg-card font-sans text-xs font-normal text-muted-foreground"
        >
          {view_key(view, @day_count)}
        </kbd>
      </button>
    </div>
    """
  end

  defp settings_menu(assigns) do
    assigns =
      assign(assigns,
        popup: @popup,
        tabs:
          [
            {"view", dgettext("moja_ui", "View")},
            {"hours", dgettext("moja_ui", "Hours")},
            (assigns.on_move || assigns.on_slot_select) &&
              {"behaviour", dgettext("moja_ui", "Behaviour")},
            {"region", dgettext("moja_ui", "Region")}
          ]
          |> Enum.filter(& &1)
      )

    ~H"""
    <button
      type="button"
      data-slot="button"
      id={"#{@id}-settings"}
      class={cn([button_variants(variant: "outline", size: "sm"), @control])}
      popovertarget={"#{@id}-settings-panel"}
      aria-haspopup="dialog"
    >
      <.sliders /> <span class="max-sm:sr-only">{dgettext("moja_ui", "Settings")}</span>
    </button>
    <div
      id={"#{@id}-settings-panel"}
      popover
      data-popup="end"
      role="dialog"
      aria-labelledby={"#{@id}-settings"}
      class={[@popup, "w-80 p-2.5 text-sm"]}
    >
      <div
        role="tablist"
        aria-labelledby={"#{@id}-settings"}
        class="flex gap-0.5 rounded-md bg-muted p-0.5"
      >
        <button
          :for={{{tab, name}, index} <- Enum.with_index(@tabs)}
          type="button"
          role="tab"
          id={"#{@id}-settings-tab-#{tab}"}
          aria-controls={"#{@id}-settings-#{tab}"}
          aria-selected={to_string(index == 0)}
          tabindex={if index == 0, do: 0, else: -1}
          class="h-7 flex-auto rounded-sm px-1.5 font-medium text-muted-foreground transition-colors duration-(--motion-fast) hover:text-foreground aria-selected:bg-background aria-selected:text-foreground aria-selected:shadow-xs pointer-coarse:h-9"
        >
          {name}
        </button>
      </div>
      <.panel id={@id} tab="view" first>
        <.toggle name="weekends" on={@weekends} text={dgettext("moja_ui", "Weekends")} {assigns} />
        <.toggle
          name="week_numbers"
          on={@week_numbers}
          text={dgettext("moja_ui", "Week numbers")}
          {assigns}
        />
        <.toggle
          name="now_line"
          on={@now_line}
          text={dgettext("moja_ui", "Line of the present time")}
          {assigns}
        />
        <.toggle
          name="mark_days_off"
          on={@mark_days_off}
          text={dgettext("moja_ui", "Mark days off")}
          {assigns}
        />
        <.toggle
          :if={@on_slot_select}
          name="add_button"
          on={@add_button}
          text={dgettext("moja_ui", "Button to add on a day")}
          {assigns}
        />
        <.pick
          name="week_starts_on"
          value={rem(@starts, 7)}
          options={for day <- [7, 1, 2, 3, 4, 5, 6], do: {day_name(day), rem(day, 7)}}
          text={dgettext("moja_ui", "Week starts on")}
          {assigns}
        />
      </.panel>
      <.panel id={@id} tab="hours">
        <.pick
          name="first_hour"
          value={@first_hour}
          options={for hour <- 0..(@last_hour - 1), do: {clock(hour * 60, @time_format), hour}}
          text={dgettext("moja_ui", "Day begins at")}
          {assigns}
        />
        <.pick
          name="last_hour"
          value={@last_hour}
          options={for hour <- (@first_hour + 1)..24, do: {clock(hour * 60, @time_format), hour}}
          text={dgettext("moja_ui", "Day ends at")}
          {assigns}
        />
        <.pick
          name="interval"
          value={@interval}
          options={lengths([15, 30, 60], @interval)}
          text={dgettext("moja_ui", "A line every")}
          {assigns}
        />
        <.pick
          :if={@on_slot_select}
          name="slot_minutes"
          value={@slot_minutes}
          options={lengths([15, 30, 60], @slot_minutes)}
          text={dgettext("moja_ui", "Length of a free time")}
          {assigns}
        />
        <.pick
          :if={@on_move}
          name="step"
          value={@step}
          options={lengths([5, 10, 15, 30, 60], @step)}
          text={dgettext("moja_ui", "Moves in steps of")}
          {assigns}
        />
      </.panel>
      <.panel :if={@on_move || @on_slot_select} id={@id} tab="behaviour">
        <.toggle
          :if={@on_move}
          name="movable"
          on={@movable}
          text={dgettext("moja_ui", "Drag to move")}
          {assigns}
        />
        <.toggle
          :if={@on_move}
          name="resizable"
          on={@resizable}
          text={dgettext("moja_ui", "Drag the ends to change the length")}
          {assigns}
        />
        <.toggle
          :if={@on_slot_select}
          name="drawable"
          on={@drawable}
          text={dgettext("moja_ui", "Drag over free time to add")}
          {assigns}
        />
      </.panel>
      <.panel id={@id} tab="region">
        <.pick
          name="time_format"
          value={@time_format}
          options={[
            {dgettext("moja_ui", "24 hours"), "24"},
            {dgettext("moja_ui", "12 hours"), "12"}
          ]}
          text={dgettext("moja_ui", "Clock")}
          {assigns}
        />
        <.pick
          :if={@time_zones != []}
          name="time_zone"
          value={@time_zone}
          options={@time_zones}
          prompt={!@time_zone && "–"}
          text={dgettext("moja_ui", "Time zone")}
          {assigns}
        />
      </.panel>
      <.button
        variant="outline"
        size="sm"
        id={"#{@id}-settings-reset"}
        class="mt-4 h-7 w-full text-[0.8125rem] pointer-coarse:h-9"
        phx-click={@on_settings}
        phx-target={@target}
        phx-value-reset="true"
      >
        {dgettext("moja_ui", "Reset to defaults")}
      </.button>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :tab, :string, required: true
  attr :first, :boolean, default: false
  slot :inner_block, required: true

  defp panel(assigns) do
    ~H"""
    <div
      role="tabpanel"
      id={"#{@id}-settings-#{@tab}"}
      aria-labelledby={"#{@id}-settings-tab-#{@tab}"}
      hidden={!@first}
      class="mt-2.5"
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp toggle(assigns) do
    ~H"""
    <label class="flex min-h-7.5 items-center justify-between gap-4 pointer-coarse:min-h-9">
      {@text}
      <.switch
        id={"#{@id}-set-#{@name}"}
        checked={@on}
        hidden_input={false}
        phx-click={@on_settings}
        phx-target={@target}
        phx-value-setting={@name}
        phx-value-to={to_string(not @on)}
      />
    </label>
    """
  end

  defp pick(assigns) do
    assigns = assign_new(assigns, :prompt, fn -> nil end)

    ~H"""
    <form
      id={"#{@id}-set-#{@name}-form"}
      phx-change={@on_settings}
      phx-target={@target}
      phx-auto-recover="ignore"
      class="flex min-h-10 items-center justify-between gap-4"
    >
      <label for={"#{@id}-set-#{@name}"} class="min-w-0">{@text}</label>
      <input type="hidden" name="setting" value={@name} />
      <.native_select
        id={"#{@id}-set-#{@name}"}
        name="to"
        value={@value}
        options={@options}
        prompt={@prompt || nil}
        size="sm"
        class="h-7 py-0 pointer-coarse:h-9"
        wrapper_class="w-36 shrink-0"
      />
    </form>
    """
  end

  # The caller may have set a length that is not one of ours.
  defp lengths(minutes, own) do
    for minute <- Enum.sort(Enum.uniq([own | minutes])) do
      name =
        if minute == 60,
          do: dgettext("moja_ui", "1 hour"),
          else: dgettext("moja_ui", "%{count} minutes", count: minute)

      {name, minute}
    end
  end

  defp sliders(assigns) do
    ~H"""
    <svg
      aria-hidden="true"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      class="size-4"
    >
      <path d="M14 17H5" /><path d="M19 7h-9" />
      <circle cx="17" cy="17" r="3" /><circle cx="7" cy="7" r="3" />
    </svg>
    """
  end

  # -- Month ---------------------------------------------------------------------

  # The weeks share the height. The server draws every event of a day and the hook hides
  # those that have no room; until it runs there are two, or `max_events`.
  defp month(assigns) do
    weeks = weeks(assigns.date, assigns.starts, assigns.weekends, assigns.fixed_weeks)
    lines = assigns.max_events || 2

    assigns =
      assign(assigns,
        weeks: Enum.map(weeks, &{&1, lanes(assigns.list, &1)}),
        lines: lines,
        template:
          "grid-template-columns: #{if assigns.week_numbers, do: "2.75rem "}repeat(#{length(hd(weeks))}, minmax(0, 1fr))",
        rows:
          "--weeks: #{length(weeks)}; --least: calc(var(--spacing) * #{if assigns.max_events, do: 8 + lines * 7, else: 15})",
        # Something in it can have the focus, so that it can be scrolled by keys.
        still:
          !(assigns.on_navigate || assigns.on_slot_select || assigns.on_select || assigns.ui.moves)
      )

    ~H"""
    <div
      id={"#{@id}-month"}
      data-slot="event-calendar-month"
      class="flex min-h-0 flex-1 animate-enter flex-col"
    >
      <div
        aria-hidden="true"
        class="grid shrink-0 border-b font-medium text-muted-foreground"
        style={@template}
      >
        <span :if={@week_numbers} class="border-e"></span>
        <span
          :for={day <- @weeks |> hd() |> elem(0)}
          class="truncate px-2 py-1.5 max-sm:px-0 max-sm:text-center"
        >
          {short_day(day)}
        </span>
      </div>
      <div
        id={"#{@id}-weeks"}
        data-weeks
        data-lines={@max_events}
        style={@rows}
        tabindex={@still && "0"}
        role={@still && "group"}
        aria-labelledby={@still && "#{@id}-title"}
        class={[
          "grid min-h-0 flex-1 grid-rows-[repeat(var(--weeks),minmax(var(--min),1fr))] overflow-y-auto transition-opacity duration-(--motion-base) [--min:var(--least)] [scrollbar-width:thin] max-sm:[--min:calc(var(--spacing)*14)]",
          @loading && @list != [] && "opacity-60"
        ]}
      >
        <div
          :for={{{days, spots}, row} <- Enum.with_index(@weeks)}
          data-week
          class="grid min-h-0 not-last:border-b"
          style={@template}
        >
          <span
            :if={@week_numbers}
            data-slot="event-calendar-week-number"
            class="border-e px-2 pt-2 text-muted-foreground tabular-nums"
          >
            <.week_number days={days} />
          </span>
          <div
            :for={{day, column} <- Enum.with_index(days)}
            id={"#{@id}-day-#{day}"}
            data-day={day}
            data-column={column}
            data-name={long_day(day)}
            data-off={off?(@days_off, day)}
            class={[
              "group/day relative flex min-w-0 flex-col",
              column > 0 && "border-s",
              cond do
                day == @today -> "bg-primary/3"
                off?(@days_off, day) -> "bg-muted/60"
                true -> nil
              end
            ]}
          >
            <ul
              :if={Enum.any?(spots, &(&1.column == column))}
              role="list"
              class="grid auto-rows-[calc(var(--spacing)*6.5)] gap-y-0.5 pt-1.5 max-sm:hidden"
              aria-label={long_day(day)}
            >
              <li
                :for={spot <- spots}
                :if={spot.column == column}
                data-line={spot.lane}
                data-first={column}
                data-last={column + spot.span - 1}
                hidden={spot.lane >= @lines}
                class="relative z-10 min-w-0 px-1"
                style={"grid-row: #{spot.lane + 1}; width: calc(#{spot.span * 100}% + #{spot.span - 1} * var(--border-width))"}
              >
                <.chip
                  id={"#{@id}-event-#{spot.event.key}-#{part(spot.event, hd(days))}"}
                  ui={@ui}
                  event={spot.event}
                  first={spot.first}
                  last={spot.last}
                  marker={if spot.event.bar, do: "box", else: @ui.marker}
                />
              </li>
            </ul>
            <.skeleton
              :if={@loading and @list == [] and rem(row * 3 + column * 5, 4) == 0}
              class="mx-1 mt-1.5 h-5.5 rounded-xs max-sm:mx-auto max-sm:mt-2 max-sm:h-1.5 max-sm:w-4"
            />
            <span
              aria-hidden="true"
              class="flex flex-wrap justify-center gap-1 px-1 pt-2 sm:hidden"
            >
              <span
                :for={event <- @list |> Enum.filter(&on?(&1, day)) |> Enum.take(4)}
                class={["size-1.5 rounded-full", elem(event.tone, 0)]}
              ></span>
            </span>
            <div data-foot class="mt-auto flex h-6.5 items-center gap-1 pe-1.5 pb-0.5 ps-1">
              <.more
                id={"#{@id}-more-#{day}"}
                panel={"#{@id}-more"}
                count={hidden(spots, column, @lines)}
                day={day}
              />
              <button
                :if={@add_button && @on_slot_select}
                type="button"
                id={"#{@id}-add-#{day}"}
                tabindex="-1"
                aria-label={dgettext("moja_ui", "Add an event on %{day}", day: long_day(day))}
                class="relative z-10 flex size-5 items-center justify-center rounded-xs bg-primary text-primary-foreground opacity-0 transition-opacity duration-(--motion-fast) group-hover/day:opacity-100 after:absolute after:-inset-0.5 focus-visible:opacity-100 max-sm:hidden pointer-coarse:opacity-100"
                {free_day(@on_slot_select, @target, day)}
              >
                <.icon name="plus" class="size-3.5" />
              </button>
              <.day_number
                id={"#{@id}-cell-#{day}"}
                day={day}
                month={@date.month}
                today={@today}
                row={row}
                column={column}
                tab={day == @date}
                count={Enum.count(@list, &on?(&1, day))}
                slot={@on_slot_select}
                nav={@on_navigate}
                target={@target}
              />
            </div>
            <span
              :if={day == @today}
              aria-hidden="true"
              class="pointer-events-none absolute inset-x-0 -bottom-px z-1 h-0.5 bg-primary/40"
            ></span>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp week_number(assigns) do
    assigns = assign(assigns, :week, iso_week(assigns.days))

    ~H"""
    <span aria-hidden="true">{dgettext("moja_ui", "W%{week}", week: @week)}</span>
    <span class="sr-only">{dgettext("moja_ui", "Week %{week}", week: @week)}</span>
    """
  end

  # The number of a day. It begins an event there, or opens the day; on a phone, where the
  # events are dots, it always opens the day when it can.
  defp day_number(assigns) do
    assigns =
      assign(assigns,
        name:
          Enum.join(
            [long_day(assigns.day)] ++
              if(assigns.count > 0,
                do: [dngettext("moja_ui", "1 event", "%{count} events", assigns.count)],
                else: []
              ),
            ", "
          ),
        look: "ms-auto flex size-6 shrink-0 items-center justify-center",
        number: [
          "relative z-1 flex size-5 items-center justify-center rounded-full tabular-nums",
          cond do
            assigns.day == assigns.today -> "bg-primary text-primary-foreground"
            assigns.day.month != assigns.month -> "text-muted-foreground"
            true -> nil
          end
        ]
      )

    ~H"""
    <span :if={!@slot && !@nav} class={@look} aria-current={@day == @today && "date"}>
      <span class={@number}>{@day.day}</span>
    </span>
    <button
      :if={@slot}
      type="button"
      id={@id}
      data-cell
      data-row={@row}
      data-column={@column}
      tabindex={if @tab, do: 0, else: -1}
      aria-label={@name}
      aria-current={@day == @today && "date"}
      class={[
        @look,
        "after:absolute after:inset-0 after:transition-colors after:duration-(--motion-fast) hover:after:bg-accent/40",
        @nav && "max-sm:hidden"
      ]}
      {free_day(@slot, @target, @day)}
    >
      <span class={@number}>{@day.day}</span>
    </button>
    <button
      :if={@nav}
      type="button"
      id={"#{@id}-open"}
      aria-label={@name}
      aria-current={@day == @today && "date"}
      class={[
        @look,
        "relative z-10 hover:underline max-sm:static max-sm:after:absolute max-sm:after:inset-0",
        @slot && "sm:hidden"
      ]}
      {go(@nav, @target, @day, "day")}
    >
      <span class={@number}>{@day.day}</span>
    </button>
    """
  end

  defp more(assigns) do
    ~H"""
    <button
      type="button"
      id={@id}
      data-more
      hidden={@count == 0}
      popovertarget={@panel}
      aria-haspopup="dialog"
      aria-label={dgettext("moja_ui", "%{count} more on %{day}", count: @count, day: long_day(@day))}
      class="relative z-10 h-6 min-w-6 truncate rounded-xs px-1.5 text-start text-muted-foreground transition-colors duration-(--motion-fast) hover:bg-accent hover:text-accent-foreground max-sm:hidden"
    >
      <bdi>{dgettext("moja_ui", "+%{count} more", count: @count)}</bdi>
    </button>
    """
  end

  # -- An event ------------------------------------------------------------------

  # One event on one line: in the month, and in the row of whole days.
  defp chip(assigns) do
    ~H"""
    <.press
      id={@id}
      ui={@ui}
      event={@event}
      stretch={@event.bar && "side"}
      first={@first}
      last={@last}
      class={[
        "flex h-6.5 w-full items-center gap-1.5 px-1.5",
        if(@marker == "box",
          do: [box(), @first && "rounded-s-xs", @last && "rounded-e-xs"],
          else: "rounded-xs transition-colors duration-(--motion-fast) hover:bg-accent"
        )
      ]}
    >
      <.sign event={@event} />
      <span class="truncate font-medium">{@event.label}</span>
      <.again :if={@event.repeats} />
      <.badge :if={@event.badge} text={@event.badge} />
      <span
        :if={!@event.whole and !@event.badge and @event.avatars == []}
        class="ms-auto shrink-0 text-foreground/70 tabular-nums max-lg:hidden"
      >
        {time(@event.start, @ui.format)}
      </span>
    </.press>
    """
  end

  # A tinted box with a thin edge in its own colour. The lines of the calendar show through.
  defp box do
    "border border-(color:--tone)/20 bg-(color:--tone)/15 transition-colors duration-(--motion-fast) " <>
      "hover:bg-(color:--tone)/25 active:bg-(color:--tone)/30 dark:border-(color:--tone)/40 dark:bg-(color:--tone)/25 dark:hover:bg-(color:--tone)/35"
  end

  # Before the text: people, an icon or a dot.
  attr :event, :map, required: true
  attr :dot, :string, default: "size-1.5"
  attr :class, :any, default: nil

  defp sign(assigns) do
    ~H"""
    <%= cond do %>
      <% @event.avatars != [] -> %>
        <span aria-hidden="true" class={["flex shrink-0 -space-x-1", @class]}>
          <span
            :for={one <- Enum.take(@event.avatars, 3)}
            style={"--tone: var(--#{one.token})"}
            class="flex size-4 items-center justify-center overflow-hidden rounded-full bg-[color-mix(in_oklab,var(--tone)_65%,var(--foreground))] text-[0.5rem] leading-none font-semibold text-background ring-1 ring-card"
          >
            <img :if={one.src} src={one.src} alt="" class="size-full object-cover" />
            <span :if={!one.src}>{one.initials}</span>
          </span>
        </span>
      <% @event.icon -> %>
        <.icon name={@event.icon} class={["size-3.5 shrink-0 text-(--tone)", @class]} />
      <% true -> %>
        <span
          aria-hidden="true"
          class={[
            "shrink-0 rounded-full",
            @dot == "size-1.5" && "-me-0.5",
            @dot,
            elem(@event.tone, 0),
            @class
          ]}
        ></span>
    <% end %>
    """
  end

  defp badge(assigns) do
    ~H"""
    <span class="ms-auto shrink-0 rounded-xs bg-(color:--tone)/20 px-1 text-[0.625rem] leading-4 font-semibold">
      {@text}
    </span>
    """
  end

  # The sign of an event that repeats. That it does is read out with the time.
  attr :class, :any, default: nil

  defp again(assigns) do
    ~H"""
    <svg
      data-slot="event-calendar-repeat"
      aria-hidden="true"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      class={["size-3 shrink-0 text-foreground/70", @class]}
    >
      <path d="m17 2 4 4-4 4" /><path d="M3 11v-1a4 4 0 0 1 4-4h14" />
      <path d="m7 22-4-4 4-4" /><path d="M21 13v1a4 4 0 0 1-4 4H3" />
    </svg>
    """
  end

  # The event itself: a button when it can be chosen or moved, else plain text. `stretch` says
  # on which edges it can be made longer: at the sides, or above and below.
  attr :id, :string, required: true
  attr :ui, :map, required: true
  attr :event, :map, required: true
  attr :stretch, :any, default: nil
  attr :first, :boolean, default: true
  attr :last, :boolean, default: true
  attr :class, :any, default: nil
  slot :inner_block, required: true

  defp press(assigns) do
    %{event: event, ui: ui} = assigns
    free = assigns.stretch != nil and not event.disabled
    movable = ui.moves and free
    stretch = ui.stretches and free and assigns.stretch

    assigns =
      assign(assigns,
        movable: movable,
        stretch: stretch,
        moves: movable or stretch != false,
        tag: if(ui.on_select || movable || stretch, do: "button", else: "div"),
        more: more_words(event, ui.format)
      )

    ~H"""
    <.dynamic_tag
      tag_name={@tag}
      id={@id}
      data-slot="event-calendar-event"
      data-event={@event.value}
      data-label={@event.label}
      data-start={iso(@event.start, @event.whole)}
      data-end={iso(@event.finish, @event.whole)}
      data-all-day={@event.whole}
      data-lane={@event.lane}
      data-repeat-day={@event.repeat_day}
      data-when={@moves && place(@event, @ui.format)}
      data-movable={@movable}
      data-stretch={@stretch}
      aria-describedby={@moves && "#{@ui.id}-help"}
      phx-click={@ui.on_select}
      phx-target={@ui.target}
      phx-value-item={@event.value}
      phx-value-repeat_day={@event.repeat_day}
      {if @tag == "button", do: [type: "button"], else: []}
      style={"--tone: var(--#{elem(@event.tone, 1)})"}
      class={[
        "group/event relative min-w-0 overflow-hidden text-start text-foreground",
        @movable && "cursor-grab select-none",
        @class
      ]}
    >
      {render_slot(@inner_block)}
      <span class="sr-only">, {@more}</span>
      <span
        :for={{edge, true} <- [{"start", @first}, {"end", @last}]}
        :if={@stretch}
        aria-hidden="true"
        data-resize={edge}
        class={grip(@stretch, edge)}
      ></span>
    </.dynamic_tag>
    """
  end

  @grip "absolute after:absolute after:rounded-full after:bg-(--tone) after:opacity-0 " <>
          "after:transition-opacity after:duration-(--motion-fast) group-hover/event:after:opacity-70 " <>
          "group-focus-visible/event:after:opacity-70 "

  defp grip("side", "start"),
    do:
      @grip <>
        "inset-y-0 start-0 w-2 cursor-ew-resize after:inset-y-1.5 after:start-0.5 after:w-0.5"

  defp grip("side", "end"),
    do:
      @grip <> "inset-y-0 end-0 w-2 cursor-ew-resize after:inset-y-1.5 after:end-0.5 after:w-0.5"

  defp grip("height", "start"),
    do:
      @grip <>
        "inset-x-0 top-0 h-1.5 cursor-ns-resize after:inset-x-0 after:top-0.5 after:mx-auto after:h-0.5 after:w-5 pointer-coarse:h-2.5"

  defp grip("height", "end"),
    do:
      @grip <>
        "inset-x-0 bottom-0 h-1.5 cursor-ns-resize after:inset-x-0 after:bottom-0.5 after:mx-auto after:h-0.5 after:w-5 pointer-coarse:h-2.5"

  # -- By the hour ---------------------------------------------------------------

  defp hours(assigns) do
    days = shown_days(assigns)
    {whole, timed} = Enum.split_with(assigns.list, & &1.long)
    from = assigns.first_hour * 60
    until = assigns.last_hour * 60

    lanes =
      if assigns.view in assigns.lanes_in,
        do: shown_lanes(assigns.lanes, assigns.list, days),
        else: []

    columns = day_columns(days, lanes)

    spots =
      if lanes == [],
        do: lanes(whole, days),
        else:
          for(
            column <- columns,
            spot <- whole |> in_lane(column) |> lanes([column.day]),
            do: %{spot | column: column.index}
          )

    rows = Enum.max(Enum.map(spots, &(&1.lane + 1)), fn -> 0 end)

    slots =
      if assigns.on_slot_select,
        do: Enum.to_list(from..(until - 1)//assigns.slot_minutes),
        else: []

    least = if lanes == [], do: 88, else: assigns.lane_width

    blocks =
      Map.new(columns, fn column ->
        {column.index,
         timed |> in_lane(column) |> blocks(column.day, from, until, assigns.hour_height)}
      end)

    assigns =
      assign(assigns,
        days: days,
        columns: columns,
        spots: spots,
        lanes: lanes,
        rows: rows,
        from: from,
        until: until,
        slots: slots,
        height: div((until - from) * assigns.hour_height, 60),
        line: div(assigns.interval * assigns.hour_height, 60),
        now_in: assigns.now_line and Enum.any?(days, &(&1 == assigns.today)),
        blocks: blocks,
        timed: timed,
        stop: {assigns.date, first_free(slots, blocks, columns, assigns, from, until)},
        template: "grid-template-columns: 4.5rem repeat(#{length(columns)}, minmax(0, 1fr))",
        width:
          if(length(columns) > 1,
            do: "min-width: calc(4.5rem + #{length(columns) * least}px)"
          )
      )

    ~H"""
    <div
      id={"#{@id}-hours-#{@view}"}
      data-slot="event-calendar-hours"
      data-scroll-to={max(0, div((@scroll_to * 60 - @from) * @hour_height, 60) - 12)}
      role="group"
      aria-label={dgettext("moja_ui", "Hours")}
      tabindex={if @slots == [], do: "0"}
      class={[
        "relative min-h-0 flex-1 animate-enter overflow-auto transition-opacity duration-(--motion-base) [scrollbar-width:thin]",
        @loading && @list != [] && "opacity-60"
      ]}
    >
      <div class="relative" style={@width}>
        <div data-head class="sticky top-0 z-30 border-b bg-card">
          <div :if={@lanes == [] or length(@days) > 1} class="grid" style={@template}>
            <.corner
              zone={@zone}
              date={@date}
              days={@week_numbers && @view == "week" && @days}
            />
            <div
              :for={{day, index} <- Enum.with_index(@days)}
              class={[
                "min-w-0 px-2 py-1.5",
                index > 0 && "border-s",
                off?(@days_off, day) && "bg-muted/60"
              ]}
              style={@lanes != [] && "grid-column: span #{length(@lanes)}"}
            >
              <%!-- Beside the hours for as long as one of its lanes can be seen. --%>
              <p
                aria-current={day == @today && "date"}
                class={[
                  "truncate font-medium",
                  day == @today && "text-primary",
                  @lanes != [] && "sticky start-20 w-fit"
                ]}
              >
                <span aria-hidden="true">{day_heading(day)}</span>
                <span class="sr-only">{long_day(day)}</span>
              </p>
            </div>
          </div>
          <div
            :if={@lanes != []}
            data-slot="event-calendar-lanes"
            class={["grid", length(@days) > 1 && "border-t"]}
            style={@template}
          >
            <.corner zone={length(@days) == 1 && @zone} date={@date} days={false} />
            <div
              :for={column <- @columns}
              data-slot="event-calendar-lane"
              class={[
                "flex min-w-0 flex-col justify-center px-2 py-1.5 text-center",
                column_line(column)
              ]}
            >
              <%= if @lane == [] or column.lane.source == nil do %>
                <span class="truncate font-medium">{column.lane.label}</span>
                <span :if={column.lane.note} class="truncate text-muted-foreground">
                  {column.lane.note}
                </span>
              <% else %>
                {render_slot(@lane, column.lane.source)}
              <% end %>
            </div>
          </div>
          <div class="grid border-t" style={@template}>
            <span class="sticky start-0 z-20 truncate border-e bg-card ps-1 pe-2.5 pt-2.5 text-end text-muted-foreground">
              {dgettext("moja_ui", "All day")}
            </span>
            <div
              :for={column <- @columns}
              id={"#{@id}-whole-#{column.key}"}
              data-day={column.day}
              data-lane={column.lane && column.lane.value}
              data-whole
              class={[
                "relative grid min-w-0 content-start gap-y-0.5 pt-1.5 pb-1",
                column_line(column),
                off?(@days_off, column.day) && "bg-muted/60"
              ]}
              style={"grid-template-rows: repeat(#{max(@rows, 1)}, calc(var(--spacing) * 6.5))"}
            >
              <div
                :for={spot <- @spots}
                :if={spot.column == column.index}
                class="relative z-10 min-w-0 px-1"
                style={"grid-row: #{spot.lane + 1}; width: calc(#{spot.span * 100}% + #{spot.span - 1} * var(--border-width))"}
              >
                <.chip
                  id={"#{@id}-event-#{spot.event.key}-#{if column.lane, do: Date.diff(column.day, spot.event.first), else: 0}"}
                  ui={@ui}
                  event={spot.event}
                  first={spot.first}
                  last={spot.last}
                  marker="box"
                />
              </div>
            </div>
          </div>
        </div>
        <div class="grid" style={@template}>
          <div
            aria-hidden="true"
            data-gutter
            class="sticky start-0 z-21 border-e bg-card"
            style={"height: #{@height}px"}
          >
            <span
              :for={minute <- (@from + @interval)..(@until - 1)//@interval}
              class="absolute end-2.5 -translate-y-1/2 whitespace-nowrap text-muted-foreground tabular-nums"
              style={"top: #{div((minute - @from) * @hour_height, 60)}px"}
            >
              {hour_name(minute, @interval, @time_format)}
            </span>
          </div>
          <div
            :for={column <- @columns}
            id={"#{@id}-time-#{column.key}"}
            data-day={column.day}
            data-lane={column.lane && column.lane.value}
            data-from={@from}
            data-to={@until}
            data-name={long_day(column.day)}
            role="group"
            aria-label={column_name(column)}
            class={[
              "relative",
              column_line(column),
              off?(@days_off, column.day) && "bg-muted/60"
            ]}
            style={"height: #{@height}px; background-image: linear-gradient(to top, var(--border) var(--border-width), transparent var(--border-width)); background-size: 100% #{@line}px"}
          >
            <button
              :for={minute <- @slots}
              type="button"
              id={"#{@id}-slot-#{column.key}-#{minute}"}
              data-cell
              data-row={minute}
              data-column={column.index}
              tabindex={if {column.day, minute} == @stop and column.first, do: 0, else: -1}
              aria-label={"#{column_name(column)}, #{clock(minute, @time_format)}"}
              class="absolute inset-x-0 transition-colors duration-(--motion-fast) hover:bg-accent/60"
              style={"top: #{share(minute - @from, @until - @from)}%; height: #{share(@slot_minutes, @until - @from)}%"}
              phx-click={@on_slot_select}
              phx-target={@target}
              phx-value-start={iso(at(column.day, minute), false)}
              phx-value-end={iso(at(column.day, minute + @slot_minutes), false)}
              phx-value-all_day="false"
              phx-value-lane={column.lane && column.lane.value}
              phx-value-time_zone={@time_zone}
            />
            <div
              :if={@now_in}
              data-slot="event-calendar-now"
              data-day={@today}
              data-from={@from}
              data-to={@until}
              aria-hidden="true"
              class={[
                "pointer-events-none absolute inset-x-0 z-20 h-px",
                if(column.day == @today, do: "bg-destructive", else: "bg-destructive/40"),
                (column.day == @today and column.first) &&
                  "before:absolute before:start-0 before:size-1.5 before:-translate-y-[calc(50%-0.5px)] before:rounded-full before:bg-destructive"
              ]}
              style={"top: #{share(minutes(@now) - @from, @until - @from)}%"}
              id={
                if column.day == @today and column.first,
                  do: "#{@id}-now",
                  else: "#{@id}-now-#{column.key}"
              }
              phx-update="ignore"
            >
            </div>
            <%!-- A little of the free time stays beside the events, to press. --%>
            <div class="pointer-events-none absolute inset-y-0 start-0 end-3.5">
              <.skeleton
                :if={@loading and @timed == []}
                class="absolute inset-x-0.5 rounded-xs"
                style={placeholder(column.index, @scroll_to * 60 - @from, @until - @from)}
              />
              <div
                :for={block <- @blocks[column.index]}
                class={[
                  "pointer-events-auto absolute z-10 rounded-xs ps-0.5 focus-within:z-20 hover:z-20",
                  block.on_top && "pt-0.5"
                ]}
                style={"top: #{block.top}%; height: #{block.height}%; inset-inline-start: #{block.start}%; width: #{block.width}%"}
              >
                <div class={["size-full rounded-xs", block.on_top && "bg-card ring-1 ring-card"]}>
                  <.press
                    id={"#{@id}-event-#{block.event.key}-#{Date.diff(column.day, block.event.first)}"}
                    ui={@ui}
                    event={block.event}
                    stretch="height"
                    first={block.first}
                    last={block.last}
                    class={["@container flex size-full rounded-xs", box()]}
                  >
                    <.block_text block={block} event={@event} format={@time_format} />
                  </.press>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end

  # While the events are on their way: one box in each column, not all at the same time.
  defp placeholder(index, begin, all) do
    {after_it, length} =
      Enum.at([{60, 90}, {210, 60}, {30, 120}, {150, 90}, {270, 60}], rem(index, 5))

    "top: #{share(max(begin, 0) + after_it, all)}%; height: #{share(length, all)}%"
  end

  # Where the keys begin: from `scroll_to` on, the first time of the day with no event over it.
  defp first_free(slots, blocks, columns, assigns, from, until) do
    begin = max(from, assigns.scroll_to * 60)
    own = Enum.find(columns, &(&1.day == assigns.date and &1.first))
    taken = if own, do: blocks[own.index], else: []

    Enum.find(slots, begin, fn minute ->
      top = share(minute - from, until - from)
      bottom = share(minute + assigns.slot_minutes - from, until - from)

      minute >= begin and
        not Enum.any?(taken, &(&1.top < bottom - 0.01 and &1.top + &1.height > top + 0.01))
    end)
  end

  defp block_text(assigns) do
    ~H"""
    <span
      data-body
      style={text_lines(@block)}
      class={[
        "flex min-w-0 flex-1 px-1.5 leading-4.5",
        if(@block.short, do: "items-center gap-1.5", else: "flex-col pt-1")
      ]}
    >
      <%= cond do %>
        <% @event != [] -> %>
          {render_slot(@event, @block.event.source)}
        <% @block.short -> %>
          <.sign :if={signed?(@block.event)} event={@block.event} />
          <span class="truncate font-medium">{@block.event.label}</span>
          <.again :if={@block.event.repeats} class="hidden @min-[5rem]:block" />
          <span data-time class="hidden truncate text-foreground/70 tabular-nums @min-[9rem]:block">
            {range(@block.event, @format)}
          </span>
          <.badge :if={@block.event.badge} text={@block.event.badge} />
        <% true -> %>
          <.sign :if={@block.event.avatars != []} event={@block.event} class="mb-0.5" />
          <span class="flex min-w-0 items-start gap-1.5 font-medium">
            <.sign
              :if={@block.event.avatars == [] and signed?(@block.event)}
              event={@block.event}
              class={if @block.event.icon, do: "mt-px", else: "mt-[0.3125rem]"}
            />
            <span class={["line-clamp-(--lines) min-w-0 wrap-anywhere", wide(:title, @format)]}>{@block.event.label}</span>
            <.again
              :if={@block.event.repeats}
              class="ms-auto mt-0.5 hidden @min-[5rem]:block"
            />
            <.badge :if={@block.event.badge} text={@block.event.badge} />
          </span>
          <span
            data-time
            class={[
              "hidden truncate text-foreground/70 tabular-nums",
              @block.lines > 1 && wide(:time, @format)
            ]}
          >
            {range(@block.event, @format)}
          </span>
          <span
            :if={@block.event.note && @block.lines > 2}
            class={["hidden truncate text-foreground/70", wide(:time, @format)]}
          >
            {@block.event.note}
          </span>
      <% end %>
    </span>
    """
  end

  # By the hour the colour of the box says enough, unless there is more to show.
  defp signed?(event), do: event.avatars != [] or event.icon != nil or event.badge != nil

  # Above the hours. It says which zone they are in, or which week it is.
  defp corner(assigns) do
    ~H"""
    <span class="sticky start-0 z-10 flex items-center justify-end gap-1.5 border-e bg-card pe-2.5 text-muted-foreground">
      <span :if={@days} class="tabular-nums"><.week_number days={@days} /></span>
      <span :if={@zone} data-slot="event-calendar-zone" aria-hidden="true" class="truncate">
        {zone_abbr(@zone, @date)}
      </span>
      <span :if={@zone} class="sr-only">
        {dgettext("moja_ui", "Time zone: %{zone}", zone: elem(@zone, 0))}
      </span>
    </span>
    """
  end

  # One column for each day, or for each lane of each day.
  defp day_columns(days, lanes) do
    pairs = for day <- days, lane <- if(lanes == [], do: [nil], else: lanes), do: {day, lane}

    Enum.with_index(pairs, fn {day, lane}, index ->
      %{
        index: index,
        day: day,
        lane: lane,
        first: lane == List.first(lanes),
        only: length(days) == 1,
        key: if(lane, do: "#{day}-#{lane.key}", else: to_string(day))
      }
    end)
  end

  # The line before a column: a day is divided by fainter ones.
  defp column_line(%{index: 0}), do: nil
  defp column_line(%{only: true}), do: "border-s"
  defp column_line(%{first: true}), do: "border-s"
  defp column_line(_column), do: "border-s border-border/60"

  defp column_name(%{lane: nil, day: day}), do: long_day(day)
  defp column_name(%{lane: lane, day: day}), do: "#{lane.label}, #{long_day(day)}"

  defp in_lane(events, %{lane: nil}), do: events
  defp in_lane(events, %{lane: lane}), do: Enum.filter(events, &(&1.lane == lane.value))

  # An event that names none of the lanes must be seen too.
  defp shown_lanes([], _events, _days), do: []

  defp shown_lanes(lanes, events, days) do
    if not Enum.any?(lanes, &(&1.value == "")) and
         Enum.any?(events, fn event -> event.lane == "" and Enum.any?(days, &on?(event, &1)) end),
       do: lanes ++ [%{value: "", key: "", label: no_lane(), note: nil, source: nil}],
       else: lanes
  end

  defp no_lane, do: dgettext("moja_ui", "Not assigned")

  defp lane(source) do
    value = to_string(get(source, :value))

    %{
      value: value,
      key: key(value),
      label: to_string(get(source, :label)),
      note: get(source, :note),
      source: source
    }
  end

  # In a narrow event there is only the title, over all the lines that can be seen. With
  # room for the time and the note, these have the last lines.
  defp text_lines(%{lines: lines, event: event}) do
    lines = if event.avatars != [], do: max(1, lines - 1), else: lines
    rest = if event.note && lines > 2, do: 2, else: 1
    "--lines: #{lines}; --title: #{max(1, lines - rest)}"
  end

  # From which width the time fits under the title.
  defp wide(:title, "12"), do: "@min-[8.5rem]:line-clamp-(--title)"
  defp wide(:title, _format), do: "@min-[5.5rem]:line-clamp-(--title)"
  defp wide(:time, "12"), do: "@min-[8.5rem]:block"
  defp wide(:time, _format), do: "@min-[5.5rem]:block"

  # -- Agenda --------------------------------------------------------------------

  defp agenda(assigns) do
    days = Enum.map(0..(assigns.agenda_days - 1), &Date.add(assigns.date, &1))

    full =
      for day <- days,
          events = Enum.filter(assigns.list, &on?(&1, day)),
          events != [],
          do: {day, events}

    assigns = assign(assigns, full: full)

    ~H"""
    <div
      id={"#{@id}-agenda"}
      data-slot="event-calendar-agenda"
      tabindex={!@on_select && "0"}
      role={!@on_select && "group"}
      aria-labelledby={!@on_select && "#{@id}-title"}
      class={[
        "min-h-0 flex-1 animate-enter overflow-y-auto text-sm transition-opacity duration-(--motion-base) [scrollbar-width:thin]",
        @loading && @full != [] && "opacity-60"
      ]}
    >
      <div
        :if={@loading and @full == []}
        class="divide-y"
      >
        <div :for={width <- ~w(w-48 w-36 w-56 w-40 w-52)} class="flex h-14 items-center gap-3 px-4">
          <.skeleton class="h-4 w-28 shrink-0" />
          <.skeleton class={["ms-9 h-4 max-sm:ms-0", width]} />
        </div>
      </div>
      <div
        :if={!@loading and @full == []}
        class="flex h-full min-h-40 flex-col items-center justify-center gap-2 p-6 text-center text-muted-foreground"
      >
        <.icon name="calendar" class="size-5" />
        <p>{dgettext("moja_ui", "Nothing planned.")}</p>
      </div>
      <div :for={{day, events} <- @full} id={"#{@id}-agenda-#{day}"}>
        <p
          id={"#{@id}-agenda-#{day}-name"}
          aria-current={day == @today && "date"}
          class="sticky top-0 z-10 flex items-baseline justify-between gap-4 border-b bg-[color-mix(in_oklab,var(--muted)_60%,var(--card))] px-4 py-2 text-xs"
        >
          <span class={["font-semibold", day == @today && "text-primary"]}>
            {day_name(Date.day_of_week(day))}
          </span>
          <span class="font-medium text-muted-foreground tabular-nums">{whole_date(day)}</span>
        </p>
        <ul role="list" aria-labelledby={"#{@id}-agenda-#{day}-name"}>
          <li :for={event <- events} class="border-b">
            <.press
              id={"#{@id}-event-#{event.key}-#{day}"}
              ui={@ui}
              event={event}
              class={[
                "flex min-h-10 w-full items-center gap-3 px-4 py-2.5 max-sm:flex-wrap max-sm:gap-y-0.5",
                @on_select &&
                  "transition-colors duration-(--motion-fast) hover:bg-accent/40 active:bg-accent"
              ]}
            >
              <span class="w-40 shrink-0 truncate text-muted-foreground tabular-nums max-sm:w-full max-sm:text-xs">
                {agenda_time(event, day, @time_format)}
              </span>
              <%= if @event == [] do %>
                <.sign event={%{event | avatars: [], icon: nil}} dot="size-2" />
                <span class="min-w-0 flex-1 truncate">
                  {event.label}
                  <.again :if={event.repeats} class="ms-1 inline-block align-[-0.125em]" />
                  <span :if={event.note} class="ms-2 text-muted-foreground">{event.note}</span>
                </span>
              <% else %>
                <.sign event={event} dot="size-2" />
                <span class="min-w-0 flex-1">{render_slot(@event, event.source)}</span>
              <% end %>
            </.press>
          </li>
        </ul>
      </div>
    </div>
    """
  end

  # An event that began on the day before, or goes on, says so.
  defp agenda_time(event, day, format) do
    cond do
      event.whole or (event.first != day and event.last != day) ->
        dgettext("moja_ui", "All day")

      event.first == event.last ->
        range(event, format)

      event.first == day ->
        dgettext("moja_ui", "From %{time}", time: time(event.start, format))

      true ->
        dgettext("moja_ui", "Until %{time}", time: time(event.finish, format))
    end
  end

  # -- For the host ----------------------------------------------------------------

  @doc """
  The first and the last day that a view shows, to load the events of. Takes the options
  `week_starts_on`, `day_count`, `weekends` and `agenda_days` when you set them on the component.

      {from, to} = MojaUI.Components.EventCalendar.period("month", socket.assigns.date)
  """
  @spec period(String.t(), Date.t() | String.t(), keyword()) :: {Date.t(), Date.t()}
  def period(view, date, opts \\ []) do
    date = to_date(date)
    starts = opts[:week_starts_on] || default_week_start()

    case view do
      "month" ->
        first = date |> Date.beginning_of_month() |> week_start(starts)
        {first, Date.add(first, 41)}

      "week" ->
        first = week_start(date, starts)
        {first, Date.add(first, 6)}

      "days" ->
        days =
          some_days(date, Keyword.get(opts, :day_count, 5), Keyword.get(opts, :weekends, true))

        {hd(days), List.last(days)}

      view when view in ["day", "lanes"] ->
        {date, date}

      "agenda" ->
        {date, Date.add(date, Keyword.get(opts, :agenda_days, 30) - 1)}
    end
  end

  @doc """
  Writes the new `:start`, `:end` and `:all_day` of an `on_move` event into your list, and its
  `:lane` when it has one.

  The times are a `NaiveDateTime`, or a `Date` for whole days. With `time_zone`, an event that was
  kept as a `DateTime` is one again, in its own zone. A list without the event, or
  times that cannot be read, come back as they were.

  Of an event that repeats only the day that was moved is changed. With `repeat: "all"` the whole
  series goes along. `time_zone_database` is the other option, when you set it on the component.

      move(events, params)
      move(events, params, repeat: "all")
  """
  @spec move([map()], map(), keyword()) :: [map()]
  def move(events, params, opts \\ [])

  def move(events, %{"item" => item, "start" => start, "end" => finish} = params, opts) do
    whole = params["all_day"] in [true, "true"]
    parse = if whole, do: &Date.from_iso8601/1, else: &NaiveDateTime.from_iso8601/1
    zone = params["time_zone"]

    with {:ok, start} <- parse.(start),
         {:ok, finish} <- parse.(finish),
         {:ok, day} <- repeat_day(params["repeat_day"]),
         true <- whole or zone == nil or known_zone?(zone, opts) do
      Enum.map(events, fn event ->
        if to_string(get(event, :value)) == item and own_day?(event, day),
          do: moved(event, {start, finish, whole, zone, day}, params, opts),
          else: event
      end)
    else
      _error -> events
    end
  end

  @doc """
  Puts what `on_settings` sent into a map of the attributes that a person chose, which you spread
  on the component: `{@settings}`. With `reset` the map is empty. What it does not know is left out.

  `time_zone_database` is the option for `time_zone`, when you set it on the component.

      settings(%{}, %{"setting" => "weekends", "to" => "false"})
      #=> %{weekends: false}
  """
  @spec settings(map(), map(), keyword()) :: map()
  def settings(current, params, opts \\ [])

  def settings(_current, %{"reset" => _yes}, _opts), do: %{}

  def settings(current, %{"setting" => name, "to" => to}, opts) do
    case setting(name, to, opts) do
      {key, value} -> Map.put(current, key, value)
      nil -> current
    end
  end

  def settings(current, _params, _opts), do: current

  @switches ~w(weekends week_numbers now_line mark_days_off add_button movable resizable drawable)a
            |> Map.new(&{to_string(&1), &1})

  defp setting(name, to, _opts) when is_map_key(@switches, name) and to in ["true", "false"],
    do: {@switches[name], to == "true"}

  defp setting("week_starts_on", to, _opts) when to in ~w(0 1 2 3 4 5 6),
    do: {:week_starts_on, String.to_integer(to)}

  defp setting("time_format", to, _opts) when to in ["24", "12"], do: {:time_format, to}

  @hours Map.new(0..24, &{to_string(&1), &1})
  defp setting("first_hour", to, _opts) when is_map_key(@hours, to) and to != "24",
    do: {:first_hour, @hours[to]}

  defp setting("last_hour", to, _opts) when is_map_key(@hours, to) and to != "0",
    do: {:last_hour, @hours[to]}

  defp setting("interval", to, _opts) when to in ~w(15 30 60),
    do: {:interval, String.to_integer(to)}

  defp setting("slot_minutes", to, _opts) when to in ~w(15 30 60),
    do: {:slot_minutes, String.to_integer(to)}

  defp setting("step", to, _opts) when to in ~w(5 10 15 30 60),
    do: {:step, String.to_integer(to)}

  defp setting("time_zone", to, opts),
    do: if(to == "Etc/UTC" or known_zone?(to, opts), do: {:time_zone, to})

  defp setting(_name, _to, _opts), do: nil

  defp moved(event, {start, finish, whole, zone, day}, params, opts) do
    times = %{start: kept(start, event, zone, opts), end: kept(finish, event, zone, opts)}
    rest = if params["lane"], do: %{all_day: whole, lane: params["lane"]}, else: %{all_day: whole}

    cond do
      day == nil or not Repeat.series?(event) ->
        event |> Map.merge(times) |> Map.merge(rest)

      opts[:repeat] == "all" ->
        event |> Repeat.shift(day, times.start, times.end, opts) |> Map.merge(rest)

      true ->
        Repeat.change(event, day, Map.merge(times, rest), opts)
    end
  end

  # A list may hold the series, or its days as `MojaUI.Repeat.expand/4` gives them.
  defp own_day?(event, day) do
    own = get(event, :repeat_day)
    own == nil or to_string(own) == to_string(day)
  end

  defp repeat_day(nil), do: {:ok, nil}
  defp repeat_day(day), do: Date.from_iso8601(day)

  # The zone comes back from the browser, so it may be anything.
  defp known_zone?(zone, opts) do
    database = opts[:time_zone_database] || Calendar.get_time_zone_database()
    is_binary(zone) and match?({:ok, _now}, DateTime.now(zone, database))
  end

  # The time as the event keeps it: one without a zone still has none.
  defp kept(%NaiveDateTime{} = at, event, zone, opts) when is_binary(zone) do
    case instant(get(event, :start)) do
      %DateTime{time_zone: own} -> at |> Repeat.in_zone(zone, opts) |> Repeat.in_zone(own, opts)
      %Date{} -> Repeat.in_zone(at, zone, opts)
      _naive -> clock_of_rule(at, get(event, :repeat), zone, opts)
    end
  end

  defp kept(at, _event, _zone, _opts), do: at

  # A time without a zone counts by the clock of its rule, when that names one.
  defp clock_of_rule(at, rule, zone, opts) do
    case rule && get(rule, :time_zone) do
      nil -> at
      own -> at |> Repeat.in_zone(zone, opts) |> Repeat.in_zone(own, opts) |> DateTime.to_naive()
    end
  end

  # -- Events ----------------------------------------------------------------------

  # Every series is as many events as it has days on screen. A day more on each side, and another
  # one: in another zone an event may be on the day before or after.
  defp days_of_series(%{events: events} = assigns, date, starts) do
    if Enum.any?(events, &Repeat.series?/1) do
      {from, to} =
        period(assigns.view, date,
          week_starts_on: starts,
          agenda_days: assigns.agenda_days,
          day_count: assigns.day_count,
          weekends: assigns.weekends
        )

      Repeat.expand(events, Date.add(from, -2), Date.add(to, 2),
        time_zone_database: assigns.time_zone_database
      )
    else
      events
    end
  end

  defp event(source, %{zone: zone} = known) do
    value = to_string(get(source, :value))
    category = known.categories[to_string(get(source, :category))]
    lane = known.lanes[to_string(get(source, :lane))]
    day = get(source, :repeat_day)
    raw = get(source, :start)
    whole = get(source, :all_day) == true or date?(raw)
    tone = tone(get(source, :tone) || (category && get(category, :tone)))

    start =
      naive(raw, zone) || raise(ArgumentError, "event_calendar: event #{value} has no `start`")

    finish =
      naive(get(source, :end), zone) || if(whole, do: start, else: NaiveDateTime.add(start, 3600))

    finish = if NaiveDateTime.compare(finish, start) == :lt, do: start, else: finish
    first = NaiveDateTime.to_date(start)

    # Until midnight is not on the next day.
    last =
      if whole or finish == start,
        do: NaiveDateTime.to_date(finish),
        else: finish |> NaiveDateTime.add(-1) |> NaiveDateTime.to_date()

    %{
      source: source,
      value: value,
      key: if(day, do: "#{key(value)}-#{day}", else: key(value)),
      repeat_day: day && to_string(day),
      repeats: day != nil,
      lane: if(known.lanes != %{}, do: if(lane, do: lane.value, else: "")),
      lane_name: if(known.lanes != %{}, do: if(lane, do: lane.label, else: no_lane())),
      label: to_string(get(source, :label)),
      note: get(source, :note),
      icon: get(source, :icon),
      badge: get(source, :badge),
      avatars: Enum.map(get(source, :avatars) || [], &avatar(&1, tone)),
      disabled: get(source, :disabled) == true,
      category: category && get(category, :label),
      tone: tone,
      whole: whole,
      start: start,
      finish: finish,
      first: first,
      last: last,
      # A bar in the month, and in the row above the hours from a whole day on.
      bar: whole or first != last,
      long: whole or NaiveDateTime.diff(finish, start) >= 86_400
    }
  end

  defp avatar(source, {_dot, token}) do
    name = to_string(get(source, :name))
    own = get(source, :tone)

    %{
      name: name,
      src: get(source, :src),
      token: if(own, do: own |> tone() |> elem(1), else: token),
      initials:
        name
        |> String.split()
        |> Enum.take(2)
        |> Enum.map_join(&String.first/1)
        |> String.upcase()
    }
  end

  defp key(value),
    do: if(value =~ ~r/\A[\w-]*\z/, do: value, else: Base.url_encode64(value, padding: false))

  defp tone(nil), do: tone("primary")

  defp tone(tone) do
    Map.get(@tones, to_string(tone)) ||
      raise ArgumentError,
            "event_calendar: unknown tone #{inspect(tone)}; use one of #{Enum.join(Map.keys(@tones), ", ")}"
  end

  defp order(event) do
    {Date.to_gregorian_days(event.first), if(event.bar, do: 0, else: 1),
     Date.diff(event.first, event.last), NaiveDateTime.to_iso8601(event.start), event.label}
  end

  defp on?(event, day),
    do: Date.compare(event.first, day) != :gt and Date.compare(event.last, day) != :lt

  # Gives every event of a row of days a line, so that one that lasts keeps its line.
  defp lanes(events, days) do
    {spots, _taken} =
      Enum.flat_map_reduce(events, MapSet.new(), fn event, taken ->
        case for {day, index} <- Enum.with_index(days), on?(event, day), do: index do
          [] ->
            {[], taken}

          columns ->
            lane =
              0
              |> Stream.iterate(&(&1 + 1))
              |> Enum.find(fn lane -> not Enum.any?(columns, &({lane, &1} in taken)) end)

            spot = %{
              event: event,
              lane: lane,
              column: hd(columns),
              span: length(columns),
              first: Enum.at(days, hd(columns)) == event.first,
              last: Enum.at(days, List.last(columns)) == event.last
            }

            {[spot], Enum.into(columns, taken, &{lane, &1})}
        end
      end)

    spots
  end

  # Which week of the event this is, so that its first part keeps its id when it is moved.
  defp part(event, week), do: div(max(Date.diff(week, event.first), 0) + 6, 7)

  defp hidden(spots, column, max) do
    Enum.count(spots, fn spot ->
      spot.lane >= max and column in spot.column..(spot.column + spot.span - 1)
    end)
  end

  # The events of one day, by the hour. Those that overlap lie partly over each other, the
  # later one on top, when each still shows its first line; else they share the width.
  defp blocks(events, day, from, until, hour) do
    events
    |> Enum.filter(&on?(&1, day))
    |> Enum.map(fn event ->
      begin = if event.first == day, do: minutes(event.start), else: 0
      finish = if event.last == day, do: minutes_until(event.finish, day), else: 1440
      # A short one is drawn 24 pixels high, so that its name fits.
      least = min(30, ceil(24 * 60 / hour))
      {event, max(begin, from), min(max(finish, begin + least), until)}
    end)
    |> Enum.filter(fn {_event, begin, finish} -> finish > begin end)
    |> Enum.sort_by(fn {_event, begin, finish} -> {begin, -finish} end)
    |> Enum.chunk_while(
      {[], 0},
      fn {_event, begin, finish} = item, {group, ends} ->
        if group != [] and begin >= ends,
          do: {:cont, Enum.reverse(group), {[item], finish}},
          else: {:cont, {[item | group], max(ends, finish)}}
      end,
      fn {group, _ends} -> {:cont, Enum.reverse(group), nil} end
    )
    |> Enum.flat_map(&beside(&1, from, until, hour))
    |> Enum.map(fn %{event: event} = block ->
      Map.merge(block, %{first: event.first == day, last: event.last == day})
    end)
  end

  defp beside([], _from, _until, _hour), do: []

  defp beside(group, from, until, hour) do
    {placed, ends} =
      Enum.map_reduce(group, [], fn {event, begin, finish}, ends ->
        column = Enum.find_index(ends, &(&1 <= begin)) || length(ends)

        ends =
          if column == length(ends),
            do: ends ++ [finish],
            else: List.replace_at(ends, column, finish)

        {{event, begin, finish, column}, ends}
      end)

    count = length(ends)
    # The first line of an event is as high as this many minutes.
    line = ceil(21 * 60 / hour)

    # The events that touch this one in time, further to the end.
    after_it = fn {_event, begin, finish, column} ->
      Enum.filter(placed, fn {_other, b, f, c} -> c > column and b < finish and f > begin end)
    end

    stacked =
      count > 1 and
        Enum.all?(placed, fn {_event, begin, _finish, _column} = one ->
          Enum.all?(after_it.(one), fn {_other, b, _f, _c} -> abs(b - begin) >= line end)
        end)

    # Lying over each other, the last one still has half of the day.
    step = if stacked, do: min(100 / 3, 50 / (count - 1)), else: 100 / count

    for {event, begin, finish, column} = one <- placed do
      others = after_it.(one)
      # On top of it lie those that begin later. It ends where one lies that began before.
      over = if stacked, do: for({_other, b, _f, _c} <- others, b > begin, do: b), else: []

      next =
        for {_other, b, _f, c} <- others, not stacked or b < begin, reduce: 100 / step do
          nearest -> min(nearest, c)
        end

      seen = (Enum.min(over, fn -> finish end) - begin) * hour / 60

      %{
        event: event,
        top: share(begin - from, until - from),
        height: share(finish - begin, until - from),
        start: Float.round(column * step, 4),
        width: Float.round((next - column) * step, 4),
        on_top: stacked and column > 0,
        short: (finish - begin) * hour / 60 < 40,
        # How many lines of text nothing lies over.
        lines: max(1, floor((seen - 5) / 18))
      }
    end
  end

  # -- Dates -----------------------------------------------------------------------

  defp weeks(date, starts, weekends, fixed) do
    first = date |> Date.beginning_of_month() |> week_start(starts)
    last = Date.end_of_month(date)
    count = if fixed, do: 6, else: div(Date.diff(last, first), 7) + 1
    for week <- 0..(count - 1), do: week(Date.add(first, week * 7), starts, weekends)
  end

  defp week(date, starts, weekends) do
    first = week_start(date, starts)
    days = Enum.map(0..6, &Date.add(first, &1))
    if weekends, do: days, else: Enum.reject(days, &(Date.day_of_week(&1) in [6, 7]))
  end

  # The days of a view with hours.
  defp shown_days(%{view: "week"} = assigns),
    do: week(assigns.date, assigns.starts, assigns.weekends)

  defp shown_days(%{view: "days"} = assigns),
    do: some_days(assigns.date, assigns.day_count, assigns.weekends)

  defp shown_days(assigns), do: [assigns.date]

  defp some_days(date, count, weekends) do
    date
    |> Stream.iterate(&Date.add(&1, 1))
    |> Stream.filter(&(weekends or Date.day_of_week(&1) < 6))
    |> Enum.take(max(count, 1))
  end

  # The week that its Thursday is in, as ISO 8601 has it, whatever day it starts on.
  defp iso_week([first | _]) do
    thursday = Date.add(first, Integer.mod(4 - Date.day_of_week(first), 7))
    {_year, week} = thursday |> Date.to_erl() |> :calendar.iso_week_number()
    week
  end

  defp off?(days, day), do: day in days or Date.day_of_week(day) in days

  defp week_start(date, starts),
    do: Date.add(date, -Integer.mod(Date.day_of_week(date) - starts, 7))

  defp default_week_start,
    do: if(String.starts_with?(Gettext.get_locale(MojaUI.Host.Gettext), "en"), do: 0, else: 1)

  defp step(%{date: date, view: view} = assigns, by) do
    case view do
      "month" ->
        date |> Date.beginning_of_month() |> Date.shift(month: by)

      "week" ->
        Date.add(date, 7 * by)

      "agenda" ->
        Date.add(date, assigns.agenda_days * by)

      "days" ->
        Enum.reduce(1..max(assigns.day_count, 1), date, fn _, day ->
          next_day(day, by, assigns)
        end)

      _day ->
        next_day(date, by, assigns)
    end
  end

  # With no weekends, Friday is followed by Monday.
  defp next_day(date, by, assigns), do: workday(Date.add(date, by), by, assigns.weekends)

  defp workday(date, by, weekends) do
    if weekends or Date.day_of_week(date) < 6,
      do: date,
      else: workday(Date.add(date, by), by, weekends)
  end

  defp title(%{view: "month", date: date}),
    do: dgettext("moja_ui", "%{month} %{year}", month: month_name(date.month), year: date.year)

  defp title(%{view: view} = assigns) when view in ["week", "days"] do
    days = shown_days(assigns)
    between(hd(days), List.last(days))
  end

  defp title(%{view: "agenda"} = assigns),
    do: between(assigns.date, Date.add(assigns.date, assigns.agenda_days - 1))

  defp title(%{date: date}) do
    dgettext("moja_ui", "%{weekday} %{day} %{month} %{year}",
      weekday: day_name(Date.day_of_week(date)),
      day: date.day,
      month: month_name(date.month),
      year: date.year
    )
  end

  defp between(from, to),
    do:
      dgettext("moja_ui", "%{from} to %{to}",
        from: if(from.year == to.year, do: short_date(from), else: full_date(from)),
        to: full_date(to)
      )

  defp short_date(date),
    do: dgettext("moja_ui", "%{day} %{month}", day: date.day, month: short_month(date.month))

  defp full_date(date) do
    dgettext("moja_ui", "%{day} %{month} %{year}",
      day: date.day,
      month: short_month(date.month),
      year: date.year
    )
  end

  # As `full_date/1`, with the whole name of the month.
  defp whole_date(date) do
    dgettext("moja_ui", "%{day} %{month} %{year}",
      day: date.day,
      month: month_name(date.month),
      year: date.year
    )
  end

  defp day_heading(date), do: "#{short_day(date)} #{date.day}"

  defp long_day(date) do
    dgettext("moja_ui", "%{weekday} %{day} %{month}",
      weekday: day_name(Date.day_of_week(date)),
      day: date.day,
      month: month_name(date.month)
    )
  end

  # Read out after what the event shows: its day, and the category its colour stands for.
  defp more_words(event, format) do
    [
      moment(event, format),
      event.lane_name,
      event.category,
      event.avatars != [] &&
        dgettext("moja_ui", "With %{names}", names: Enum.map_join(event.avatars, ", ", & &1.name)),
      event.repeats && dgettext("moja_ui", "Repeats")
    ]
    |> Enum.reject(&(&1 in [nil, false, ""]))
    |> Enum.join(", ")
  end

  # Where it is, in words: the lane, and when.
  defp place(%{lane_name: nil} = event, format), do: moment(event, format)
  defp place(event, format), do: "#{event.lane_name}, #{moment(event, format)}"

  # When it is, in words.
  defp moment(%{first: first, last: last} = event, format) do
    days = if first == last, do: long_day(first), else: between(first, last)
    if event.whole, do: days, else: "#{days}, #{range(event, format)}"
  end

  defp range(event, format), do: "#{time(event.start, format)} – #{time(event.finish, format)}"

  defp time(at, format), do: clock(minutes(at), format)

  defp clock(minute, format) do
    hour = div(minute, 60)
    rest = minute |> rem(60) |> Integer.to_string() |> String.pad_leading(2, "0")

    if format == "12",
      do: "#{twelve(hour)}:#{rest} #{half(hour)}",
      else: "#{String.pad_leading(to_string(hour), 2, "0")}:#{rest}"
  end

  defp hour_name(minute, 60, "12") when rem(minute, 60) == 0,
    do: "#{twelve(div(minute, 60))} #{half(div(minute, 60))}"

  defp hour_name(minute, _interval, format), do: clock(minute, format)

  defp twelve(hour), do: if(rem(hour, 12) == 0, do: 12, else: rem(hour, 12))

  defp half(hour),
    do: if(rem(hour, 24) < 12, do: dgettext("moja_ui", "AM"), else: dgettext("moja_ui", "PM"))

  defp minutes(at), do: at.hour * 60 + at.minute

  defp minutes_until(at, day),
    do: if(NaiveDateTime.to_date(at) == day, do: minutes(at), else: 1440)

  defp at(day, minute),
    do: day |> NaiveDateTime.new!(~T[00:00:00]) |> NaiveDateTime.add(minute * 60)

  defp share(_part, 0), do: 0
  defp share(part, whole), do: Float.round(part * 100 / whole, 4)

  defp iso(at, true), do: at |> NaiveDateTime.to_date() |> Date.to_iso8601()
  defp iso(at, false), do: at |> NaiveDateTime.truncate(:second) |> NaiveDateTime.to_iso8601()

  defp date?(%Date{}), do: true
  defp date?(<<_::binary-size(10)>>), do: true
  defp date?(_other), do: false

  defp naive(nil), do: nil
  defp naive(%NaiveDateTime{} = at), do: at
  defp naive(%DateTime{} = at), do: DateTime.to_naive(at)
  defp naive(%Date{} = day), do: NaiveDateTime.new!(day, ~T[00:00:00])
  defp naive(<<_::binary-size(10)>> = day), do: day |> Date.from_iso8601!() |> naive()
  defp naive(at) when is_binary(at), do: NaiveDateTime.from_iso8601!(at)

  # In the zone that is shown. Only what is a moment in time can be shown in another one.
  defp naive(at, nil), do: naive(at)

  defp naive(at, {zone, opts}) do
    case instant(at) do
      %DateTime{} = at -> at |> Repeat.in_zone(zone, opts) |> DateTime.to_naive()
      other -> naive(other)
    end
  end

  # An ISO string with an offset is a moment too.
  defp instant(at) when is_binary(at) and byte_size(at) > 10 do
    case DateTime.from_iso8601(at) do
      {:ok, at, _offset} -> at
      {:error, _no_offset} -> at
    end
  end

  defp instant(at), do: at

  defp zone(nil, _database), do: nil

  # A zone that is not known raises here, also when no event would need it.
  defp zone(name, database) do
    zone = {name, [time_zone_database: database]}
    clock_now(zone)
    zone
  end

  defp clock_now(nil), do: NaiveDateTime.local_now()
  defp clock_now(zone), do: naive(DateTime.utc_now(), zone)

  # "EAT", on the day that is shown, as it may be another one in summer.
  defp zone_abbr({name, opts}, date),
    do:
      date
      |> NaiveDateTime.new!(~T[12:00:00])
      |> Repeat.in_zone(name, opts)
      |> Map.get(:zone_abbr)

  defp to_date(%DateTime{} = at, zone), do: at |> naive(zone) |> NaiveDateTime.to_date()
  defp to_date(date, _zone), do: to_date(date)

  defp to_date(nil), do: nil
  defp to_date(%Date{} = date), do: date
  defp to_date(%{year: _, hour: _} = at), do: at |> naive() |> NaiveDateTime.to_date()
  defp to_date(date) when is_binary(date), do: Date.from_iso8601!(date)

  defp get(map, key), do: Map.get(map, key, Map.get(map, Atom.to_string(key)))

  # -- Events of the page ------------------------------------------------------------

  # What a button of the bar sends.
  defp go(event, target, date, view) do
    %{
      "phx-click": event,
      "phx-target": target,
      "phx-value-date": to_string(date),
      "phx-value-view": view
    }
  end

  # What a free day sends.
  defp free_day(event, target, day) do
    %{
      "phx-click": event,
      "phx-target": target,
      "phx-value-start": to_string(day),
      "phx-value-end": to_string(day),
      "phx-value-all_day": "true"
    }
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  # -- Names -------------------------------------------------------------------------

  defp view_name("month", _count), do: dgettext("moja_ui", "Month")
  defp view_name("week", _count), do: dgettext("moja_ui", "Week")
  defp view_name("day", _count), do: dgettext("moja_ui", "Day")
  defp view_name("agenda", _count), do: dgettext("moja_ui", "Agenda")
  defp view_name("lanes", _count), do: dgettext("moja_ui", "Lanes")

  defp view_name("days", count),
    do: dngettext("moja_ui", "1 day", "%{count} days", count)

  # The same keys in every language, so that a hand learns them once.
  defp view_key("month", _count), do: "M"
  defp view_key("week", _count), do: "W"
  defp view_key("day", _count), do: "D"
  defp view_key("agenda", _count), do: "A"
  defp view_key("lanes", _count), do: "G"
  defp view_key("days", count) when count in 1..9, do: to_string(count)
  defp view_key("days", _count), do: nil

  defp announcements do
    %{
      moved: dgettext("moja_ui", "%{label} moved to %{when}.", label: "{label}", when: "{when}"),
      stretched:
        dgettext("moja_ui", "%{label} is now %{when}.", label: "{label}", when: "{when}"),
      refused: dgettext("moja_ui", "%{label} was not moved.", label: "{label}"),
      taken: dgettext("moja_ui", "This time is taken"),
      more: dgettext("moja_ui", "+%{count} more", count: "{count}"),
      more_on: dgettext("moja_ui", "%{count} more on %{day}", count: "{count}", day: "{day}"),
      am: dgettext("moja_ui", "AM"),
      pm: dgettext("moja_ui", "PM"),
      whole: dgettext("moja_ui", "All day")
    }
  end

  defp short_day(date), do: short_day_name(Date.day_of_week(date))

  defp day_name(1), do: dgettext("moja_ui", "Monday")
  defp day_name(2), do: dgettext("moja_ui", "Tuesday")
  defp day_name(3), do: dgettext("moja_ui", "Wednesday")
  defp day_name(4), do: dgettext("moja_ui", "Thursday")
  defp day_name(5), do: dgettext("moja_ui", "Friday")
  defp day_name(6), do: dgettext("moja_ui", "Saturday")
  defp day_name(7), do: dgettext("moja_ui", "Sunday")

  defp short_day_name(1), do: dgettext("moja_ui", "Mon")
  defp short_day_name(2), do: dgettext("moja_ui", "Tue")
  defp short_day_name(3), do: dgettext("moja_ui", "Wed")
  defp short_day_name(4), do: dgettext("moja_ui", "Thu")
  defp short_day_name(5), do: dgettext("moja_ui", "Fri")
  defp short_day_name(6), do: dgettext("moja_ui", "Sat")
  defp short_day_name(7), do: dgettext("moja_ui", "Sun")

  defp month_name(1), do: dgettext("moja_ui", "January")
  defp month_name(2), do: dgettext("moja_ui", "February")
  defp month_name(3), do: dgettext("moja_ui", "March")
  defp month_name(4), do: dgettext("moja_ui", "April")
  defp month_name(5), do: dgettext("moja_ui", "May")
  defp month_name(6), do: dgettext("moja_ui", "June")
  defp month_name(7), do: dgettext("moja_ui", "July")
  defp month_name(8), do: dgettext("moja_ui", "August")
  defp month_name(9), do: dgettext("moja_ui", "September")
  defp month_name(10), do: dgettext("moja_ui", "October")
  defp month_name(11), do: dgettext("moja_ui", "November")
  defp month_name(12), do: dgettext("moja_ui", "December")

  defp short_month(1), do: dgettext("moja_ui", "Jan")
  defp short_month(2), do: dgettext("moja_ui", "Feb")
  defp short_month(3), do: dgettext("moja_ui", "Mar")
  defp short_month(4), do: dgettext("moja_ui", "Apr")
  defp short_month(5), do: dgettext("moja_ui", "May")
  defp short_month(6), do: dgettext("moja_ui", "Jun")
  defp short_month(7), do: dgettext("moja_ui", "Jul")
  defp short_month(8), do: dgettext("moja_ui", "Aug")
  defp short_month(9), do: dgettext("moja_ui", "Sep")
  defp short_month(10), do: dgettext("moja_ui", "Oct")
  defp short_month(11), do: dgettext("moja_ui", "Nov")
  defp short_month(12), do: dgettext("moja_ui", "Dec")
end
