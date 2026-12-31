defmodule MojaUI.Components.Scheduler do
  @moduledoc """
  A planning board: people, rooms or vehicles in rows, time across, drawn by the server.

      <.scheduler id="crew" label="Crew" resources={@people} events={@jobs} date={@date} view={@view}
        on_navigate="show" on_move="move" />

      def handle_event("show", %{"date" => date, "view" => view}, socket),
        do: {:noreply, assign(socket, date: date, view: view)}

      def handle_event("move", params, socket),
        do: {:noreply, update(socket, :jobs, &move(&1, params))}

  For the diary of one person take `event_calendar`, and for tasks that wait for each other `gantt`.

  ## Rows

  `resources` is a list of maps (atom or string keys):

    * `value` (unique) and `label`;
    * `note`: a second line, such as a trade or a number plate;
    * `group`: rows with the same group stand together under its name, which folds them away;
    * `avatar`: `true` for the initials, or the address of a picture; or `icon`;
    * `hours`: when it can be booked, `{8, 17}`, and `days`, the days of the week, such as `1..5`.
      The rest has a hatched ground;
    * `off`: a list of maps with `start`, `end` and `label`, such as leave or a repair;
    * `capacity`: how many bookings fit at one time. Defaults to 1.

  ## Events

  `events` is a list of maps:

    * `value` (unique), `label` and `resource`, the `value` of its row;
    * `start` and `end`: a `NaiveDateTime`, a `DateTime` (shown in its own time zone) or an ISO string. Two
      `Date`s are whole days, and `end` is the last one. Without `end` it lasts an hour;
    * `category`, one of `categories`, or `tone`, a chart or a status colour of the theme. The name of the
      category is read out too;
    * `note`, `icon` and `badge`, a few letters at its end;
    * `disabled`: it cannot be moved.

  An event with no `start` waits to be planned. It stands in the list beside the board, `minutes`
  long, and is dragged from there into a row, or back again. `waiting` says when the list is there.

  Bookings of a row that overlap lie under each other. More of them than its `capacity` have a warning sign.

  ## Views

  `day` shows the hours from `first_hour` to `last_hour`, `week` seven days, `weeks` fourteen and `month` a
  month. `views` says which ones a person may choose. `on_navigate` is sent with `date` and
  `view`; without it there are no such buttons. `period/3` says which days to fetch.

  ## Planning

  With `on_move` a booking is dragged to another time or row, and its ends make it longer or shorter: by
  `step` minutes in a day, by half an hour in a week, and by whole days in the longer views. The event has
  `item`, `resource`, `start`, `end` and `all_day`, or `waiting` when it went back to the list, and
  `move/2` writes it into yours. The copy waits at its new place for the answer; if the server does not
  move the booking, it goes back. A patch in the middle of a drag does not end it.

  `refuse={~w(overlap off)}` says while dragging that a row is taken, or not there. The browser only knows
  what is on screen, so ask `free?/3` on the server too:

      def handle_event("move", params, socket) do
        if free?(socket.assigns.jobs, socket.assigns.people, params), do: …

  `on_slot_select` is sent with `resource`, `start` and `end` for a free time that is pressed, or drawn by
  dragging. `on_select` is sent with `item`, and `on_resource_select` with `resource`.

  `load` shows under each name how much of its time is booked in the period.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves between the bar, the names, the bookings, the free times and the list. The bookings are one stop, and so are the free times |
  | `ArrowLeft`, `ArrowRight` | Moves to the booking before or after in the row; on a free time, a step back or on |
  | `ArrowUp`, `ArrowDown` | Moves to the row above or below |
  | `Home`, `End` | Moves to the first or the last booking of the row; on a free time, to the first or the last time |
  | `Enter`, `Space` | Chooses the booking or the free time |
  | `Shift + ArrowLeft`, `Shift + ArrowRight` | Moves a booking by a step; on a free time, makes it longer or shorter |
  | `Shift + ArrowUp`, `Shift + ArrowDown` | Moves a booking to the row above or below |
  | `Alt + Shift + ArrowLeft`, `Alt + Shift + ArrowRight` | Moves the end of a booking by a step |
  | `Shift + Delete` | Puts a booking back into the list |
  | `Shift + ArrowDown` in the list | Plans the booking in the first row that has room |
  | `Escape` | Ends a drag, and the booking goes back |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias MojaUI.Repeat

  @moja_ui_name "scheduler"

  @views ~w(day week weeks month)

  @tones ~w(primary muted chart-1 chart-2 chart-3 chart-4 chart-5 success warning info destructive)

  # How wide a column is at least, in pixels: an hour in `day`, else a day.
  @widths %{"day" => 72, "week" => 136, "weeks" => 88, "month" => 40}

  # The height of a booking, in pixels.
  @sizes %{"sm" => 26, "default" => 42, "lg" => 58}
  @gap 4

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The board's name for a screen reader."
  attr :resources, :list, required: true, doc: "The rows, see above."
  attr :events, :list, default: [], doc: "The bookings, see above."

  attr :date, :any, default: nil, doc: "Any day of the period that is shown. Defaults to today."
  attr :view, :string, default: "week", values: @views

  attr :views, :list,
    default: @views,
    doc: "The views a person may choose. One hides the choice."

  attr :now, :any,
    default: nil,
    doc: "The present time in the person's time zone. Defaults to the server's clock."

  attr :now_line, :boolean, default: true, doc: "The line of the present time."
  attr :categories, :list, default: [], doc: "Maps with `value`, `label` and `tone`."
  attr :legend, :boolean, default: true, doc: "The categories and their colours under the board."
  attr :first_hour, :integer, default: 7
  attr :last_hour, :integer, default: 19, doc: "24 is midnight."
  attr :step, :integer, default: 15, doc: "By how many minutes a booking moves in a day."
  attr :slot_minutes, :integer, default: 60, doc: "How long a free time is that is pressed."
  attr :weekends, :boolean, default: true, doc: "Whether Saturday and Sunday are shown."

  attr :week_starts_on, :integer,
    default: nil,
    values: [nil, 0, 1, 2, 3, 4, 5, 6],
    doc: "0 is Sunday. Defaults to Sunday in English and Monday otherwise."

  attr :time_format, :string, default: "24", values: ~w(24 12)

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "How high a booking is."

  attr :variant, :string,
    default: "soft",
    values: ~w(soft outline edge),
    doc: "A tinted box, a box with a dot, or a plain box with a coloured edge."

  attr :name_width, :string, default: "12rem", doc: "How wide the column of names is."
  attr :name_label, :string, default: nil, doc: "The heading over the names."

  attr :column_width, :integer,
    default: nil,
    doc: "The least width of an hour or a day, in pixels."

  attr :load, :boolean, default: false, doc: "Shows how much of its time each row is booked."

  attr :conflicts, :boolean,
    default: true,
    doc: "Marks bookings that do not fit beside each other."

  attr :waiting, :string,
    default: "auto",
    values: ~w(auto always none),
    doc: "The list of what is not planned: when there is any, always, or never."

  attr :waiting_label, :string, default: nil, doc: "The heading of that list."

  attr :movable, :boolean, default: true, doc: "With `on_move`: bookings move."
  attr :resizable, :boolean, default: true, doc: "With `on_move`: bookings get longer or shorter."

  attr :refuse, :list,
    default: [],
    doc: "What cannot be done by dragging: `overlap`, and `off`, outside the hours of the row."

  attr :on_navigate, :any, default: nil, doc: "Event name or `%JS{}`; receives `date` and `view`."
  attr :on_select, :any, default: nil, doc: "Event name or `%JS{}`; receives `item`."

  attr :on_slot_select, :any,
    default: nil,
    doc: "Event name or `%JS{}`; receives `resource`, `start` and `end`."

  attr :on_resource_select, :any, default: nil, doc: "Event name or `%JS{}`; receives `resource`."

  attr :on_move, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`; receives `item`, `resource`, `start`, `end` and `all_day`, or `item` and `waiting`."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :loading, :boolean, default: false, doc: "The bookings are on their way: they are faint."
  attr :class, :any, default: nil, doc: "`max-h-96` makes the rows scroll under the head."
  attr :rest, :global

  slot :resource, doc: "The name of a row, in place of its label; `:let` is the map you gave."
  slot :event, doc: "What is in a booking; `:let` is the map you gave."
  slot :actions, doc: "At the end of the bar, such as a button for a new booking."
  slot :empty, doc: "In place of the rows when there are none."

  def scheduler(assigns) do
    check!(assigns)
    now = naive(assigns.now) || NaiveDateTime.local_now()
    today = NaiveDateTime.to_date(now)
    date = to_date(assigns.date) || today
    {first, last} = period(assigns.view, date, week_starts_on: assigns.week_starts_on)

    days =
      for day <- Date.range(first, last),
          assigns.view == "day" or assigns.weekends or Date.day_of_week(day) < 6,
          do: day

    # Where things stand is counted in the minutes that are shown: of each day those between
    # the first and the last hour.
    from = assigns.first_hour * 60
    span = assigns.last_hour * 60 - from
    scale = %{days: days, from: from, span: span, total: span * length(days)}

    categories = Map.new(assigns.categories, &{to_string(get(&1, :value)), &1})
    {waiting, planned} = Enum.split_with(assigns.events, &(get(&1, :start) == nil))
    events = Enum.map(planned, &event(&1, categories, scale))
    by_row = events |> Enum.filter(&(&1.to > &1.at)) |> Enum.group_by(& &1.resource)
    height = Map.fetch!(@sizes, assigns.size)
    rows = Enum.map(assigns.resources, &row(&1, by_row, scale, height, assigns))
    moves = assigns.on_move != nil

    columns =
      if assigns.view == "day",
        do: hours(assigns),
        else: Enum.map(days, &day_column(&1, assigns.view, today))

    width = assigns.column_width || Map.fetch!(@widths, assigns.view)

    ui = %{
      id: assigns.id,
      target: assigns.target,
      on_select: assigns.on_select,
      moves: moves and assigns.movable,
      stretches: moves and assigns.resizable,
      format: assigns.time_format,
      variant: assigns.variant,
      size: assigns.size,
      height: height,
      view: assigns.view
    }

    assigns =
      assigns
      |> assign(:ui, ui)
      |> assign(:date, date)
      |> assign(:today, today)
      |> assign(:scale, scale)
      |> assign(:columns, columns)
      |> assign(:width, width)
      |> assign(:groups, groups(rows))
      |> assign(:last, last(groups(rows)))
      |> assign(:waits, Enum.map(waiting, &waits(&1, categories)))
      |> assign(
        :tray,
        assigns.waiting == "always" or (assigns.waiting == "auto" and waiting != [])
      )
      |> assign(:now, now)
      |> assign(:now_at, if(assigns.now_line and today in days, do: at(now, scale) / scale.total))
      |> assign(:title, title(assigns.view, days))
      |> assign(:snap, snap(assigns, span))
      |> assign(:text, encode(texts()))

    ~H"""
    <section
      id={@id}
      phx-hook=".Scheduler"
      data-slot="scheduler"
      aria-label={@label}
      aria-busy={@loading && "true"}
      data-days={encode(@scale.days)}
      data-from={@scale.from}
      data-span={@scale.span}
      data-snap={@snap}
      data-slot-minutes={if @view == "day", do: @slot_minutes, else: @snap}
      data-by-day={@snap == @scale.span}
      data-now={@now_at && NaiveDateTime.to_iso8601(@now)}
      data-refuse={Enum.join(@refuse, " ")}
      data-format={@time_format}
      data-on-move={@on_move && command(@on_move, @target)}
      data-on-slot={@on_slot_select && command(@on_slot_select, @target)}
      data-text={@text}
      class={
        cn([
          "group/scheduler @container relative flex w-full min-w-0 flex-col overflow-hidden rounded-lg border bg-card text-sm text-card-foreground",
          @class
        ])
      }
      {@rest}
    >
      <div class="flex flex-wrap items-center gap-2 border-b px-3 py-2">
        <div :if={@on_navigate} class="flex items-center gap-1">
          <.button
            id={"#{@id}-today"}
            variant="outline"
            size="sm"
            {go(assigns, @today, @view)}
          >
            {dgettext("moja_ui", "Today")}
          </.button>
          <.button
            id={"#{@id}-previous"}
            variant="ghost"
            size="icon-sm"
            label={dgettext("moja_ui", "Previous")}
            {go(assigns, other(@view, @date, -1), @view)}
          >
            <.icon name="chevron-left" class="rtl:rotate-180" />
          </.button>
          <.button
            id={"#{@id}-next"}
            variant="ghost"
            size="icon-sm"
            label={dgettext("moja_ui", "Next")}
            {go(assigns, other(@view, @date, 1), @view)}
          >
            <.icon name="chevron-right" class="rtl:rotate-180" />
          </.button>
        </div>
        <p id={"#{@id}-title"} role="status" class="min-w-0 truncate font-medium">{@title}</p>
        <div class="ms-auto flex flex-wrap items-center gap-2">
          <div
            :if={@on_navigate && length(@views) > 1}
            role="group"
            aria-label={dgettext("moja_ui", "View")}
            class="flex rounded-md bg-muted p-0.5"
          >
            <button
              :for={view <- @views}
              id={"#{@id}-view-#{view}"}
              type="button"
              aria-pressed={to_string(view == @view)}
              class="h-7 rounded-sm px-2.5 text-xs font-medium text-muted-foreground outline-none hover:text-foreground focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring aria-pressed:bg-background aria-pressed:text-foreground aria-pressed:shadow-xs pointer-coarse:h-9"
              {go(assigns, @date, view)}
            >
              {view_name(view)}
            </button>
          </div>
          {render_slot(@actions)}
        </div>
      </div>
      <div class="flex min-h-0 flex-1 flex-col @3xl:flex-row">
        <div
          id={"#{@id}-scroll"}
          data-scroll
          role="group"
          aria-label={@title}
          tabindex="0"
          class="relative min-h-0 min-w-0 flex-1 overflow-auto overscroll-x-contain outline-none focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring"
        >
          <div
            id={"#{@id}-board"}
            data-board
            class={["relative min-w-(--board) @max-lg:[--names:7.5rem]!", @loading && "opacity-60"]}
            style={"--names:#{@name_width};--columns:#{length(@columns)};--board:calc(var(--names) + #{length(@columns) * @width}px)"}
          >
            <div class="sticky top-0 z-30 flex border-b bg-card">
              <div class="sticky start-0 z-10 flex w-(--names) shrink-0 items-end border-e bg-card px-3 py-1.5 text-xs font-medium text-muted-foreground">
                {@name_label}
              </div>
              <div
                aria-hidden="true"
                data-head
                class="grid flex-1 grid-cols-[repeat(var(--columns),minmax(0,1fr))] text-xs text-muted-foreground select-none"
              >
                <div
                  :for={column <- @columns}
                  data-now={column.now}
                  class={[
                    "min-w-0 truncate py-1.5 not-first:border-s data-now:font-semibold data-now:text-foreground",
                    if(@view == "month", do: "text-center", else: "px-2")
                  ]}
                >
                  <span :if={column.above} class="block text-[0.625rem] leading-3">{column.above}</span>
                  {column.label}
                </div>
              </div>
            </div>
            <div :if={@groups == []} class="p-6 text-center text-muted-foreground">
              {if @empty == [], do: dgettext("moja_ui", "Nothing here."), else: render_slot(@empty)}
            </div>
            <div :for={{group, index, rows} <- @groups} id={"#{@id}-group-#{index}"}>
              <div
                :if={group}
                class="relative z-[3] flex border-b bg-[color-mix(in_oklab,var(--muted)_50%,var(--card))]"
              >
                <button
                  id={"#{@id}-fold-#{index}"}
                  type="button"
                  aria-expanded="true"
                  aria-controls={"#{@id}-rows-#{index}"}
                  phx-click={
                    JS.toggle_attribute({"aria-expanded", "true", "false"})
                    |> JS.toggle_attribute({"hidden", "hidden"}, to: "##{@id}-rows-#{index}")
                  }
                  class="group/fold sticky start-0 flex items-center gap-1.5 rounded-sm px-2 py-1.5 text-xs font-medium outline-none focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring"
                >
                  <.icon
                    name="chevron-down"
                    class="size-3.5 transition-transform group-aria-[expanded=false]/fold:-rotate-90 rtl:group-aria-[expanded=false]/fold:rotate-90"
                  />
                  {group}
                  <span class="font-normal text-muted-foreground">{length(rows)}</span>
                </button>
              </div>
              <ul id={"#{@id}-rows-#{index}"} role="list" aria-label={group || @label}>
                <li
                  :for={row <- rows}
                  id={"#{@id}-row-#{row.key}"}
                  data-row={row.value}
                  data-label={row.label}
                  data-capacity={row.capacity}
                  data-closed={encode(row.closed)}
                  data-off={encode(row.off)}
                  data-open={row.open}
                  class={["group/row flex", {row.value, index} != @last && "border-b"]}
                >
                  <.name
                    row={row}
                    ui={@ui}
                    load={@load}
                    on_select={@on_resource_select}
                    slot={@resource}
                  />
                  <div
                    data-track
                    class="relative -ms-px min-w-0 flex-1 bg-[linear-gradient(to_right_in_srgb,var(--border)_1px,transparent_1px)] bg-size-[calc(100%/var(--columns))_100%] rtl:bg-[linear-gradient(to_left_in_srgb,var(--border)_1px,transparent_1px)]"
                    style={"min-height:#{row.height}px"}
                  >
                    <span
                      :for={part <- row.shade}
                      aria-hidden="true"
                      data-shade
                      style={place(part, @scale)}
                      class="absolute inset-y-0 start-(--at) w-(--wide) overflow-clip bg-[repeating-linear-gradient(135deg_in_srgb,var(--border)_0_1px,transparent_1px_7px)]"
                    >
                      <span
                        :if={part.label}
                        class="sticky start-(--names) m-1 inline-block max-w-full truncate rounded-xs bg-card px-1 text-[0.6875rem] text-muted-foreground"
                      >{part.label}</span>
                    </span>
                    <button
                      :if={@on_slot_select}
                      id={"#{@id}-free-#{row.key}"}
                      type="button"
                      data-free
                      tabindex="-1"
                      aria-label={dgettext("moja_ui", "Free times of %{name}", name: row.label)}
                      aria-describedby={"#{@id}-status"}
                      phx-mounted={JS.ignore_attributes("tabindex")}
                      class="absolute inset-0 size-full cursor-cell outline-none"
                    ></button>
                    <ul
                      role="list"
                      aria-label={dgettext("moja_ui", "Bookings of %{name}", name: row.label)}
                    >
                      <li :for={event <- row.events} class="contents">
                        <.booking event={event} ui={@ui} scale={@scale} slot={@event} />
                      </li>
                    </ul>
                  </div>
                </li>
              </ul>
            </div>
            <div
              :if={@now_at}
              id={"#{@id}-now"}
              aria-hidden="true"
              data-now-line
              phx-update="ignore"
              style={"--now:#{@now_at}"}
              class="pointer-events-none absolute inset-y-0 start-[calc(var(--names)+(100%-var(--names))*var(--now))] z-[1] w-px bg-destructive before:absolute before:top-0 before:-start-[3px] before:size-[7px] before:rounded-full before:bg-destructive"
            >
            </div>
          </div>
        </div>
        <div
          :if={@tray}
          id={"#{@id}-waiting"}
          data-tray
          class="flex shrink-0 flex-col border-t bg-muted/30 transition-colors data-over:bg-accent @3xl:w-56 @3xl:border-s @3xl:border-t-0"
          phx-mounted={JS.ignore_attributes("data-over")}
        >
          <p
            id={"#{@id}-waiting-title"}
            class="flex items-center gap-2 px-3 pt-2.5 pb-1.5 text-xs font-medium"
          >
            {@waiting_label || dgettext("moja_ui", "To plan")}
            <span class="font-normal text-muted-foreground tabular-nums">{length(@waits)}</span>
          </p>
          <ul
            role="list"
            aria-labelledby={"#{@id}-waiting-title"}
            class="flex min-h-12 gap-1.5 overflow-auto px-2 pb-2 @3xl:flex-col"
          >
            <li :for={event <- @waits} class="shrink-0">
              <.waiting_item event={event} ui={@ui} />
            </li>
            <li :if={@waits == []} class="px-1 py-2 text-xs text-muted-foreground">
              {dgettext("moja_ui", "Everything is planned.")}
            </li>
          </ul>
        </div>
      </div>
      <ul
        :if={@legend and @categories != []}
        role="list"
        aria-label={dgettext("moja_ui", "Categories")}
        class="flex flex-wrap gap-x-4 gap-y-1 border-t px-3 py-2 text-xs text-muted-foreground"
      >
        <li :for={category <- @categories} class="flex items-center gap-1.5">
          <span
            aria-hidden="true"
            style={"--tone:var(--#{token(get(category, :tone))})"}
            class="size-2 rounded-full bg-(--tone)"
          ></span>
          {get(category, :label)}
        </li>
      </ul>
      <p :if={@on_move} id={"#{@id}-help"} class="sr-only">
        {dgettext(
          "moja_ui",
          "Shift and the arrow keys move it. Alt, Shift and the arrow keys change its end."
        )}
      </p>
      <p id={"#{@id}-status"} role="status" phx-update="ignore" class="sr-only"></p>
      <div
        id={"#{@id}-layer"}
        popover="manual"
        phx-update="ignore"
        class="pointer-events-none fixed inset-0 m-0 size-full max-h-none max-w-none overflow-visible border-0 bg-transparent p-0 text-xs text-foreground"
      >
      </div>
    </section>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Scheduler">
      // The line of the present time, one tab stop for the bookings and one for the free times,
      // and moving, stretching, planning and drawing. The server draws everything: while something
      // is dragged only a copy and a box for the new place change, in a layer that patches leave
      // alone, so a patch does not end a drag.
      const DAY = 86400000;
      const MINUTE = 60000;
      const HOLD = 250;
      const EDGE = 40;
      const ms = (iso) => Date.parse(`${iso.length === 10 ? `${iso}T00:00:00` : iso}Z`);
      const iso = (time, whole) => new Date(time).toISOString().slice(0, whole ? 10 : 19);
      const over = (a, b) => a[0] < b[1] && b[0] < a[1];

      export default {
        mounted() {
          this.layer = document.getElementById(`${this.el.id}-layer`);
          this.status = document.getElementById(`${this.el.id}-status`);
          this.listening = new AbortController();
          const { signal } = this.listening;
          const on = (target, type, fn, options) =>
            target.addEventListener(type, fn.bind(this), { signal, ...options });
          on(this.el, "keydown", this.key);
          on(this.el, "focusin", this.focus);
          on(this.el, "focusout", (e) => e.target.matches("[data-free]") && !this.drag && this.box(null));
          on(this.el, "click", this.tap, { capture: true });
          on(this.el, "pointerdown", this.press);
          on(this.el, "dragstart", (e) => this.pressed && e.preventDefault());
          on(this.el, "contextmenu", (e) => (this.pressed?.touch || this.drag) && e.preventDefault());
          on(this.el, "touchmove", (e) => this.drag && e.preventDefault(), { passive: false });
          on(window, "pointermove", this.follow);
          on(window, "pointerup", this.release);
          on(window, "pointercancel", (e) => {
            this.unpress();
            if (this.drag?.id === e.pointerId && !this.drag.waiting) this.finish();
          });
          on(window, "blur", () => this.drag && !this.drag.waiting && this.finish());
          on(window, "scroll", () => {
            if (this.drag && !this.drag.waiting) this.aim();
            else if (document.activeElement?.matches("[data-free]")) this.cursor(document.activeElement);
          }, { capture: true, passive: true });
          on(window, "keydown", (e) => {
            if (e.key !== "Escape" || !this.drag || this.drag.waiting) return;
            this.finish();
            e.preventDefault();
            e.stopImmediatePropagation();
          }, { capture: true });
          on(window, "click", (e) => {
            if (!this.dragged) return;
            e.preventDefault();
            e.stopPropagation();
          }, { capture: true });
          this.since = Date.now();
          this.timer = setInterval(() => this.tick(), 30000);
          this.tick();
          this.stops();
          this.reach();
        },

        beforeUpdate() {
          const focus = document.activeElement;
          this.focused = this.el.contains(focus) ? focus.closest("[id]")?.id : null;
          this.period = this.el.dataset.days;
        },

        updated() {
          if (this.el.dataset.now !== this.now) this.since = Date.now();
          this.tick();
          if (this.period !== this.el.dataset.days) this.reach();
          if (this.drag && !this.drag.waiting && this.drag.mode !== "draw") {
            const el = document.getElementById(this.drag.el.id);
            if (el) this.fade(el);
            else this.finish();
          }
          const focused = this.focused && document.getElementById(this.focused);
          if (focused && document.activeElement === document.body) focused.focus({ preventScroll: true });
          this.stops();
        },

        disconnected() {
          this.unpress();
          if (this.drag) this.finish();
        },

        destroyed() {
          this.listening.abort();
          this.ack?.disconnect();
          clearInterval(this.timer);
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

        // -- Time and place ------------------------------------------------------
        //
        // A place is counted in the minutes that are shown, as on the server.

        scale() {
          const { days, from, span, snap, byDay, slotMinutes } = this.el.dataset;
          const list = JSON.parse(days);
          return {
            days: list, from: Number(from), span: Number(span), snap: Number(snap),
            slot: Number(slotMinutes), byDay: byDay !== undefined, total: list.length * Number(span),
          };
        },

        at(time) {
          const { days, from, span } = this.scale();
          const day = iso(time, true);
          const index = days.indexOf(day);
          if (index < 0) return days.filter((d) => d < day).length * span;
          const minute = (time - ms(day)) / MINUTE - from;
          return index * span + Math.max(0, Math.min(minute, span));
        },

        // The time at a place. The end of one day and the start of the next are the same place.
        time(at, end) {
          const { days, from, span } = this.scale();
          let index = Math.floor(at / span);
          if (end && at % span === 0) index -= 1;
          index = Math.max(0, Math.min(index, days.length - 1));
          return ms(days[index]) + (from + at - index * span) * MINUTE;
        },

        // Some days on, as they are shown: without weekends Friday is followed by Monday.
        shift(time, by) {
          const { days } = this.scale();
          const day = iso(time, true);
          const to = days[days.indexOf(day) + by];
          return days.includes(day) && to ? time + ms(to) - ms(day) : time + by * DAY;
        },

        // The place at the pointer, also when it is beside the row.
        under(track, x) {
          const box = track.getBoundingClientRect();
          const share = this.rtl() ? (box.right - x) / box.width : (x - box.left) / box.width;
          return Math.max(0, Math.min(share, 1)) * this.scale().total;
        },

        tick() {
          this.now = this.el.dataset.now;
          const line = this.el.querySelector("[data-now-line]");
          if (!line || !this.now) return;
          const time = ms(this.now.slice(0, 19)) + Date.now() - this.since;
          line.style.setProperty("--now", this.at(time) / this.scale().total);
        },

        // A new period begins where the present time is, or at its start.
        reach() {
          const box = this.el.querySelector("[data-scroll]");
          const line = this.el.querySelector("[data-now-line]");
          const names = this.el.querySelector("[data-name]")?.offsetWidth ?? 0;
          if (!line || !box) return void (box && (box.scrollLeft = 0));
          const side = this.rtl()
            ? box.getBoundingClientRect().right - line.getBoundingClientRect().right
            : line.getBoundingClientRect().left - box.getBoundingClientRect().left;
          const to = Math.max(0, side + Math.abs(box.scrollLeft) - names - (box.clientWidth - names) / 3);
          box.scrollLeft = this.rtl() ? -to : to;
        },

        // -- The keys ------------------------------------------------------------

        rows() {
          return [...this.el.querySelectorAll("[data-row]")].filter((row) => row.checkVisibility());
        },

        events(row) {
          return [...(row ?? this.el).querySelectorAll("button[data-event]")];
        },

        stops() {
          for (const [list, name] of [[this.events(), "stop"], [[...this.el.querySelectorAll("[data-free]")], "free"]]) {
            const now = list.find((el) => el.id === this[name]) ?? list[0];
            for (const el of list) el.tabIndex = el === now ? 0 : -1;
          }
        },

        focus(e) {
          const el = e.target;
          if (el.matches("[data-event]")) this.stop = el.id;
          if (el.matches("[data-free]")) {
            this.free = el.id;
            if (!this.pressed) this.cursor(el);
          }
          this.stops();
        },

        key(e) {
          const event = e.target.closest("[data-event], [data-wait]");
          const free = e.target.closest("[data-free]");
          if (!event && !free) return;
          const side = { ArrowLeft: this.rtl() ? 1 : -1, ArrowRight: this.rtl() ? -1 : 1 }[e.key] ?? 0;
          const down = { ArrowUp: -1, ArrowDown: 1 }[e.key] ?? 0;
          const done = free
            ? this.freeKey(e, free, side, down)
            : event.dataset.wait !== undefined
              ? e.shiftKey && (side || down) && this.plan(event)
              : e.shiftKey
                ? this.moveKey(e, event, side, down)
                : this.walk(e, event, side, down);
          if (done) e.preventDefault();
        },

        walk(e, el, side, down) {
          const row = el.closest("[data-row]");
          const own = this.events(row);
          let to;
          if (e.key === "Home") to = own[0];
          else if (e.key === "End") to = own.at(-1);
          else if (side) to = own[own.indexOf(el) + side];
          else if (down) {
            const rows = this.rows().filter((r) => this.events(r).length);
            const next = rows[rows.indexOf(row) + down];
            const at = ms(el.dataset.start);
            to = next && this.events(next).reduce((a, b) =>
              Math.abs(ms(b.dataset.start) - at) < Math.abs(ms(a.dataset.start) - at) ? b : a);
          } else return false;
          to?.focus();
          return true;
        },

        moveKey(e, el, side, down) {
          if (!this.el.dataset.onMove || el.hasAttribute("data-fixed")) return false;
          if (e.key === "Delete" || e.key === "Backspace") {
            if (!this.el.querySelector("[data-tray]") || !el.hasAttribute("data-movable")) return false;
            this.send(el, { waiting: "true" });
            return true;
          }
          if (!side && !down) return false;
          const { snap, byDay } = this.scale();
          const whole = el.dataset.allDay !== undefined;
          let [start, end] = [ms(el.dataset.start), ms(el.dataset.end)];
          let row = el.closest("[data-row]");
          const step = (time) => (byDay || whole ? this.shift(time, side) : time + side * snap * MINUTE);
          if (e.altKey) {
            if (!side || !el.hasAttribute("data-stretch")) return true;
            end = step(end);
            if (end < start || (end === start && !whole)) return true;
          } else {
            if (!el.hasAttribute("data-movable")) return true;
            if (side) [start, end] = [step(start), step(start) + end - start];
            const rows = this.rows();
            if (down) row = rows[rows.indexOf(row) + down];
            if (!row) return true;
          }
          this.try(el, { resource: row.dataset.row, start: iso(start, whole), end: iso(end, whole), all_day: whole });
          return true;
        },

        // From the list into the first row that has room, as early as it can.
        plan(el) {
          if (!this.el.dataset.onMove || !el.hasAttribute("data-movable")) return false;
          const { total, slot, byDay } = this.scale();
          const refuse = this.el.dataset.refuse;
          this.el.dataset.refuse = "overlap off";
          try {
            for (let at = 0; at < total; at += slot)
              for (const row of this.rows()) {
                const to = this.dropped(el, row, at, byDay);
                if (!this.bad(to, row)) return this.send(el, to), true;
              }
          } finally {
            this.el.dataset.refuse = refuse;
          }
          this.say(this.text("full"));
          return true;
        },

        freeKey(e, el, side, down) {
          const { total, slot } = this.scale();
          const spot = this.spot;
          const last = total - slot;
          if (down) {
            const all = this.rows().map((row) => row.querySelector("[data-free]"));
            const to = all[all.indexOf(el) + down];
            to?.focus();
          } else if (side && e.shiftKey) spot.long = Math.max(slot, Math.min(spot.long + side * slot, total - spot.at));
          else if (side) [spot.at, spot.long] = [Math.max(0, Math.min(spot.at + side * slot, last)), slot];
          else if (e.key === "Home") spot.at = 0;
          else if (e.key === "End") spot.at = last;
          else return false;
          if (!down) this.cursor(el, true);
          return true;
        },

        // Shows and says which free time the keys are at.
        cursor(el, reveal) {
          const { slot, total } = this.scale();
          this.spot ??= { at: Math.min(Math.floor(this.at(ms((this.now ?? "").slice(0, 19) || "1970-01-01")) / slot) * slot, total - slot), long: slot };
          this.spot.at = Math.max(0, Math.min(this.spot.at, total - slot));
          this.spot.long = Math.min(this.spot.long, total - this.spot.at);
          const row = el.closest("[data-row]");
          if (reveal) this.reveal(row, this.spot.at, this.spot.at + this.spot.long);
          if (!el.matches(":focus-visible")) return;
          const to = this.picked();
          this.box(row, to);
          this.say(`${row.dataset.label}, ${this.words(to)}`);
        },

        picked() {
          return { start: iso(this.time(this.spot.at)), end: iso(this.time(this.spot.at + this.spot.long, true)), all_day: false };
        },

        reveal(row, from, to) {
          const box = this.el.querySelector("[data-scroll]");
          const track = row.querySelector("[data-track]").getBoundingClientRect();
          const { total } = this.scale();
          const names = this.el.querySelector("[data-name]")?.offsetWidth ?? 0;
          const frame = box.getBoundingClientRect();
          const edge = (at) => (this.rtl() ? track.right - (at / total) * track.width : track.left + (at / total) * track.width);
          const [left, right] = [edge(from), edge(to)].sort((a, b) => a - b);
          const [lo, hi] = this.rtl() ? [frame.left, frame.right - names] : [frame.left + names, frame.right];
          if (left < lo) box.scrollLeft += left - lo - 8;
          else if (right > hi) box.scrollLeft += right - hi + 8;
        },

        tap(e) {
          const free = e.target.closest("[data-free]");
          if (!free || this.dragged) return;
          const { slot, total } = this.scale();
          // The keys press the time that they are at, a pointer the one under it.
          if (e.detail) {
            const at = Math.min(Math.floor(this.under(free, e.clientX) / slot) * slot, total - slot);
            this.spot = { at, long: slot };
          } else this.spot ??= { at: 0, long: slot };
          const row = free.closest("[data-row]");
          const to = this.picked();
          if (this.bad(to, row)) return this.say(this.text(this.bad(to, row), { name: row.dataset.label }));
          this.push(this.el.dataset.onSlot, { resource: row.dataset.row, start: to.start, end: to.end });
        },

        // -- Dragging ------------------------------------------------------------

        press(e) {
          if (e.button || this.drag) return;
          const el = e.target.closest("[data-event], [data-wait], [data-free]");
          if (!el || (el.matches("[data-free]") ? !this.el.dataset.onSlot : !this.el.dataset.onMove)) return;
          const edge = e.target.closest("[data-resize]")?.dataset.resize;
          const mode = el.matches("[data-free]") ? "draw" : (edge ?? "move");
          if (mode === "move" && !el.hasAttribute("data-movable")) return;
          this.pressed = { el, mode, id: e.pointerId, x: e.clientX, y: e.clientY, touch: e.pointerType === "touch" };
          if (this.pressed.touch) this.pressed.timer = setTimeout(() => this.lift(), HOLD);
        },

        unpress() {
          clearTimeout(this.pressed?.timer);
          this.pressed = null;
        },

        follow(e) {
          const p = this.pressed;
          if (p?.id === e.pointerId) {
            const far = Math.hypot(e.clientX - p.x, e.clientY - p.y);
            if (p.touch && far > 8) this.unpress();
            else if (!p.touch && far > 4) this.lift();
          }
          if (this.drag?.id !== e.pointerId || this.drag.waiting) return;
          this.point = { x: e.clientX, y: e.clientY };
          this.aim();
        },

        lift() {
          const { el, mode, id, x, y } = this.pressed;
          this.unpress();
          const track = el.closest("[data-track]");
          this.point = { x, y };
          this.drag = {
            el, mode, id, row: el.closest("[data-row]")?.id, data: { ...el.dataset },
            grab: track ? this.under(track, x) : 0,
          };
          document.getSelection()?.removeAllRanges();
          this.layer.showPopover();
          if (mode !== "draw") {
            const box = el.getBoundingClientRect();
            const ghost = el.cloneNode(true);
            for (const node of [ghost, ...ghost.querySelectorAll("*")])
              for (const { name } of [...node.attributes])
                if (/^(id|phx-|data-(event|wait|movable|stretch)|aria-describedby|tabindex)/.test(name)) node.removeAttribute(name);
            ghost.setAttribute("aria-hidden", "true");
            Object.assign(ghost.style, {
              position: "absolute", inset: "0 auto auto 0", width: `${Math.min(box.width, 320)}px`, height: `${box.height}px`,
              opacity: "0.9", boxShadow: "var(--shadow-lg)", display: mode === "move" ? "" : "none",
            });
            this.drag.ghost = ghost;
            this.drag.hand = { x: Math.min(x - box.left, 300), y: y - box.top };
            this.layer.append(ghost);
            this.fade(el);
          }
          this.aim();
          this.raf = requestAnimationFrame(() => this.roll());
        },

        // Faint while its copy is on the way. An animation, which a patch cannot take off.
        fade(el) {
          this.drag.el = el;
          this.drag.fade?.cancel();
          this.drag.fade = el.animate([{ opacity: 0.35 }, { opacity: 0.35 }], { duration: 1, fill: "forwards" });
        },

        // Near an edge the board scrolls along.
        roll() {
          if (!this.drag || this.drag.waiting) return;
          const box = this.el.querySelector("[data-scroll]");
          const frame = box.getBoundingClientRect();
          const names = this.el.querySelector("[data-name]")?.offsetWidth ?? 0;
          const { x, y } = this.point;
          const [lo, hi] = this.rtl() ? [frame.left, frame.right - names] : [frame.left + names, frame.right];
          const speed = (n, a, b) => (n < a + EDGE && n > a - EDGE * 2 ? -8 : n > b - EDGE && n < b + EDGE * 2 ? 8 : 0);
          const inside = y > frame.top && y < frame.bottom && !this.listed();
          box.scrollBy({ left: inside ? speed(x, lo, hi) : 0, top: x > lo && x < hi ? speed(y, frame.top + 32, frame.bottom) : 0, behavior: "instant" });
          this.raf = requestAnimationFrame(() => this.roll());
        },

        // Over the list, where the board does not scroll along.
        listed() {
          const box = this.el.querySelector("[data-tray]")?.getBoundingClientRect();
          const { x, y } = this.point;
          return !!box && x >= box.left && x <= box.right && y >= box.top && y <= box.bottom;
        },

        // Where it would go, and whether it may.
        aim() {
          const { el, mode, ghost, hand, data } = this.drag;
          const { x, y } = this.point;
          if (ghost) ghost.style.translate = `${x - hand.x}px ${y - hand.y}px`;
          const tray = this.el.querySelector("[data-tray]");
          const back = mode === "move" && this.listed();
          tray?.toggleAttribute("data-over", !!back && data.wait === undefined);
          if (back) return this.set(null, data.wait === undefined ? { waiting: "true" } : null);

          let row = document.getElementById(this.drag.row);
          if (mode === "move")
            row = this.rows().find((r) => {
              const { top, bottom } = r.getBoundingClientRect();
              return y >= top && y < bottom;
            });
          const frame = this.el.querySelector("[data-scroll]").getBoundingClientRect();
          if (!row || (mode === "move" && (x < frame.left || x > frame.right || y < frame.top || y > frame.bottom)))
            return this.set(null, null);
          const at = this.under(row.querySelector("[data-track]"), x);
          this.set(row, mode === "draw" ? this.drawn(row, at) : data.wait !== undefined
            ? this.dropped(el, row, at) : mode === "move" ? this.carried(row, at) : this.stretched(row, at, mode));
        },

        set(row, to) {
          this.drag.to = to;
          this.drag.bad = to && row ? this.bad(to, row) : null;
          this.box(row, to, this.drag.bad);
          const words = to ? (to.waiting ? this.text("waiting") : `${row.dataset.label}, ${this.words(to)}`) : "";
          if (words !== this.said) this.say(words);
        },

        drawn(row, at) {
          const { slot, total } = this.scale();
          const cell = (n) => Math.min(Math.floor(n / slot) * slot, total - slot);
          const [a, b] = [cell(this.drag.grab), cell(at)].sort((m, n) => m - n);
          return { resource: row.dataset.row, start: iso(this.time(a)), end: iso(this.time(b + slot, true)), all_day: false };
        },

        carried(row, at) {
          const { data, grab } = this.drag;
          const { snap, span, byDay, total } = this.scale();
          const whole = data.allDay !== undefined;
          let start = ms(data.start);
          const long = ms(data.end) - start;
          const early = iso(start, true) < this.scale().days[0];
          if (byDay || whole || early) start = this.shift(start, Math.round((at - grab) / span));
          else start = this.time(Math.max(0, Math.min(Math.round((this.at(start) + at - grab) / snap) * snap, total - snap)));
          return { resource: row.dataset.row, start: iso(start, whole), end: iso(start + long, whole), all_day: whole };
        },

        // One from the list: it begins at the pointer, or in the longer views when the row opens.
        dropped(el, row, at) {
          const { snap, span, days, from, byDay, total } = this.scale();
          const long = Number(el.dataset.minutes) * MINUTE;
          let start;
          if (byDay) start = ms(days[Math.min(Math.floor(at / span), days.length - 1)]) + Number(row.dataset.open || from) * MINUTE;
          else start = this.time(Math.min(Math.floor(at / snap) * snap, total - snap));
          return { resource: row.dataset.row, start: iso(start), end: iso(start + long), all_day: false };
        },

        stretched(row, at, edge) {
          const { data } = this.drag;
          const { snap, span, byDay, days } = this.scale();
          const whole = data.allDay !== undefined;
          const times = { start: ms(data.start), end: ms(data.end) };
          if (byDay || whole) {
            const day = ms(days[Math.min(Math.floor(at / span), days.length - 1)]);
            times[edge] = day + (whole ? 0 : times[edge] % DAY);
            if (times.end < times.start || (!whole && times.end === times.start)) times[edge] = ms(data[edge]);
          } else {
            const to = this.time(Math.round(at / snap) * snap, edge === "end");
            if (edge === "end") times.end = Math.max(to, times.start + snap * MINUTE);
            else times.start = Math.min(to, times.end - snap * MINUTE);
          }
          return { resource: row.dataset.row, start: iso(times.start, whole), end: iso(times.end, whole), all_day: whole };
        },

        // Why it cannot go there: "taken", "away" or nothing.
        bad(to, row) {
          const refuse = this.el.dataset.refuse.split(" ");
          const range = (d, whole) => [ms(d.start), ms(d.end) + (whole ? DAY : 0)];
          const own = range(to, to.all_day);
          const { closed, off, capacity } = row.dataset;
          const list = (json) => JSON.parse(json).map((pair) => pair.map(ms));
          if (refuse.includes("off")) {
            if (list(off).some((part) => over(own, part))) return "away";
            // A booking over several days goes on through the night: only its ends count.
            const [first, last] = [[own[0], own[0] + MINUTE], [own[1] - MINUTE, own[1]]];
            if (!to.all_day && list(closed).some((part) => over(first, part) || over(last, part))) return "away";
          }
          if (refuse.includes("overlap")) {
            const me = this.drag?.data.event ?? this.trying;
            const others = [...row.querySelectorAll("[data-event]")]
              .filter((el) => el.dataset.event !== me)
              .map((el) => range(el.dataset, el.dataset.allDay !== undefined))
              .filter((one) => over(own, one));
            const most = Math.max(0, ...[own, ...others].map(([start]) =>
              others.filter((one) => one[0] <= Math.max(start, own[0]) && one[1] > Math.max(start, own[0])).length));
            if (most >= Number(capacity)) return "taken";
          }
          return null;
        },

        // The box for the new place, in the layer.
        box(row, to, bad) {
          let box = this.layer.querySelector("[data-box]");
          if (!row || !to || to.waiting) {
            box?.remove();
            if (!this.drag && this.layer.matches(":popover-open")) this.layer.hidePopover();
            return;
          }
          if (!this.layer.matches(":popover-open")) this.layer.showPopover();
          if (!box) {
            box = document.createElement("div");
            box.dataset.box = "";
            box.className =
              "absolute rounded-sm border-2 border-dashed border-ring bg-ring/10 data-bad:border-destructive data-bad:bg-destructive/15";
            const label = document.createElement("span");
            label.className =
              "absolute start-0 bottom-full mb-1 w-max max-w-64 rounded-sm bg-foreground px-1.5 py-0.5 text-xs text-background tabular-nums";
            box.append(label);
            this.layer.prepend(box);
          }
          const { total, span } = this.scale();
          const track = row.querySelector("[data-track]").getBoundingClientRect();
          const from = this.at(ms(to.start));
          const until = to.all_day ? this.at(ms(to.end)) + span : this.at(ms(to.end));
          const wide = (Math.max(until - from, 0) / total) * track.width;
          const left = this.rtl() ? track.right - (from / total) * track.width - wide : track.left + (from / total) * track.width;
          // Not over the names, when the board is scrolled.
          const names = row.querySelector("[data-name]").getBoundingClientRect();
          const [lo, hi] = this.rtl() ? [-Infinity, names.left] : [names.right, Infinity];
          const [a, b] = [Math.max(left, lo), Math.min(left + wide, hi)];
          Object.assign(box.style, {
            left: `${a}px`, width: `${Math.max(b - a, 4)}px`, top: `${track.top + 2}px`, height: `${track.height - 4}px`,
          });
          box.toggleAttribute("data-bad", !!bad);
          box.firstChild.textContent = bad ? this.text(bad, { name: row.dataset.label }) : this.hours(to);
        },

        release(e) {
          this.unpress();
          if (this.drag?.id !== e.pointerId || this.drag.waiting) return;
          this.dragged = true;
          setTimeout(() => (this.dragged = false));
          this.point = { x: e.clientX, y: e.clientY };
          this.aim();
          const { to, bad, data, el, mode } = this.drag;
          const row = to?.resource !== undefined && this.rows().find((r) => r.dataset.row === to.resource);
          if (bad) this.say(this.text(bad, { name: row.dataset.label }));
          if (mode === "draw") {
            this.finish();
            if (to && !bad) this.push(this.el.dataset.onSlot, { resource: to.resource, start: to.start, end: to.end });
            return;
          }
          const same = to && to.start === data.start && to.end === data.end && to.resource === data.resource;
          if (!to || bad || same) return this.finish();
          this.drag.waiting = true;
          this.send(el, to);
        },

        // With the keys: said when it cannot be.
        try(el, to) {
          const row = this.rows().find((r) => r.dataset.row === to.resource);
          this.trying = el.dataset.event;
          const bad = this.bad(to, row);
          this.trying = null;
          if (bad) return this.say(this.text(bad, { name: row.dataset.label }));
          this.send(el, to);
        },

        send(el, to) {
          const before = { ...el.dataset };
          const item = before.event ?? before.wait;
          const label = before.label;
          this.push(this.el.dataset.onMove, { item, ...to, ...(to.waiting ? {} : { all_day: `${to.all_day}` }) });
          const sent = "data-phx-ref-src";
          const find = () => [...this.el.querySelectorAll("[data-event], [data-wait]")]
            .find((one) => (one.dataset.event ?? one.dataset.wait) === item);
          const answered = () => {
            if (this.el.hasAttribute(sent)) return;
            this.ack?.disconnect();
            this.ack = null;
            const now = find();
            // One that went to a day that is not shown was moved too.
            const moved = !now || ["start", "end", "resource", "wait"].some((name) => now.dataset[name] !== before[name]);
            const row = now?.closest("[data-row]")?.dataset.label;
            this.say(!moved ? this.text("refused", { label })
              : to.waiting ? `${label}: ${this.text("waiting")}`
              : this.text("moved", { label, when: [row, this.words(to)].filter(Boolean).join(", ") }));
            this.finish();
            if (now && (document.activeElement === document.body || document.activeElement?.id === el.id || before.wait !== undefined))
              now.focus({ preventScroll: true });
            if (now && now === document.activeElement && now.dataset.start)
              this.reveal(now.closest("[data-row]"), this.at(ms(now.dataset.start)), this.at(ms(now.dataset.end)));
          };
          this.ack?.disconnect();
          this.ack = new MutationObserver(answered);
          this.ack.observe(this.el, { attributeFilter: [sent] });
          if (!this.el.hasAttribute(sent)) requestAnimationFrame(answered);
        },

        finish() {
          cancelAnimationFrame(this.raf);
          this.drag?.fade?.cancel();
          this.drag = null;
          this.layer.replaceChildren();
          if (this.layer.matches(":popover-open")) this.layer.hidePopover();
          this.el.querySelector("[data-tray]")?.removeAttribute("data-over");
        },

        push(ops, value) {
          const all = JSON.parse(ops || "[]").map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...value } }] : [op, args]);
          this.liveSocket.execJS(this.el, JSON.stringify(all));
        },

        // -- Words ---------------------------------------------------------------

        say(words) {
          this.said = words;
          this.status.textContent = words;
        },

        clock(time) {
          const [hour, minute] = iso(time).slice(11, 16).split(":");
          if (this.el.dataset.format !== "12") return `${hour}:${minute}`;
          return `${hour % 12 || 12}:${minute} ${this.text(hour < 12 ? "am" : "pm")}`;
        },

        // The names come from the server, so that they read as the head and the bookings do.
        shortDay(time) {
          const day = new Date(time);
          return `${this.text("short")[(day.getUTCDay() + 6) % 7]} ${day.getUTCDate()}`;
        },

        longDay(time) {
          const day = new Date(time);
          return this.text("day", {
            weekday: this.text("days")[(day.getUTCDay() + 6) % 7], day: day.getUTCDate(), month: this.text("months")[day.getUTCMonth()],
          });
        },

        hours({ start, end, all_day }) {
          const [a, b] = [ms(start), ms(end)];
          const short = (time) => this.shortDay(time);
          if (all_day) return a === b ? short(a) : `${short(a)} – ${short(b)}`;
          const one = iso(a, true) === iso(b, true);
          const lead = this.scale().days.length > 1 ? `${short(a)}, ` : "";
          return `${lead}${this.clock(a)} – ${one ? "" : `${short(b)}, `}${this.clock(b)}`;
        },

        words({ start, end, all_day }) {
          const long = (time) => this.longDay(time);
          const [a, b] = [ms(start), ms(end)];
          if (all_day) return a === b ? long(a) : `${long(a)} – ${long(b)}`;
          const one = iso(a, true) === iso(b, true);
          return `${long(a)}, ${this.clock(a)} – ${one ? "" : `${long(b)}, `}${this.clock(b)}`;
        },
      };
    </script>
    """
  end

  # -- Parts -----------------------------------------------------------------------

  attr :row, :map, required: true
  attr :ui, :map, required: true
  attr :load, :boolean, required: true
  attr :on_select, :any, required: true
  attr :slot, :any, required: true

  defp name(assigns) do
    ~H"""
    <div
      data-name
      class="sticky start-0 z-20 -mb-px flex w-(--names) shrink-0 items-center gap-2 border-e border-b bg-card px-3 py-1"
    >
      <span
        :if={@row.avatar}
        aria-hidden="true"
        class="flex size-7 shrink-0 items-center justify-center overflow-hidden rounded-full bg-muted text-[0.6875rem] font-medium @max-lg:hidden"
      >
        <img :if={is_binary(@row.avatar)} src={@row.avatar} alt="" class="size-full object-cover" />
        {if @row.avatar == true, do: initials(@row.label)}
      </span>
      <.icon :if={@row.icon} name={@row.icon} class="shrink-0 text-muted-foreground @max-lg:hidden" />
      <div class="min-w-0 flex-1">
        <%= if @slot != [] do %>
          {render_slot(@slot, @row.source)}
        <% else %>
          <button
            :if={@on_select}
            id={"#{@ui.id}-name-#{@row.key}"}
            type="button"
            phx-click={@on_select}
            phx-target={@ui.target}
            phx-value-resource={@row.value}
            class="block max-w-full truncate rounded-sm font-medium underline-offset-4 outline-none hover:underline focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring"
          >
            {@row.label}
          </button>
          <span :if={!@on_select} class="block truncate font-medium">{@row.label}</span>
          <span
            :if={@row.note && @ui.size != "sm"}
            class="block truncate text-xs text-muted-foreground"
          >
            {@row.note}
          </span>
        <% end %>
        <span
          :if={@load && @row.load}
          data-load={@row.load}
          class="mt-0.5 flex items-center gap-1.5 text-[0.6875rem] text-muted-foreground tabular-nums"
        >
          <span aria-hidden="true" class="h-1 min-w-4 flex-1 overflow-hidden rounded-full bg-muted">
            <span
              class={[
                "block h-full rounded-full",
                if(@row.load > 100, do: "bg-destructive", else: "bg-primary")
              ]}
              style={"width:#{min(@row.load, 100)}%"}
            ></span>
          </span>
          <span class="sr-only">{dgettext("moja_ui", "Booked")}</span>
          {@row.load}%
        </span>
      </div>
    </div>
    """
  end

  attr :event, :map, required: true
  attr :ui, :map, required: true
  attr :scale, :map, required: true
  attr :slot, :any, required: true

  defp booking(assigns) do
    %{event: event, ui: ui} = assigns
    free = not event.disabled

    assigns =
      assign(assigns,
        movable: free and ui.moves,
        stretch: free and ui.stretches,
        tag: if(ui.on_select || (free && (ui.moves || ui.stretches)), do: "button", else: "div"),
        moment: moment(event, ui.format),
        time: short_time(event, ui)
      )

    ~H"""
    <.dynamic_tag
      tag_name={@tag}
      id={"#{@ui.id}-event-#{@event.key}"}
      data-slot="scheduler-event"
      data-event={@event.value}
      data-resource={@event.resource}
      data-label={@event.label}
      data-start={iso(@event.start, @event.whole)}
      data-end={iso(@event.finish, @event.whole)}
      data-all-day={@event.whole}
      data-movable={@movable}
      data-stretch={@stretch}
      data-fixed={@event.disabled}
      data-conflict={@event.conflict}
      title={"#{@event.label}, #{@moment}"}
      aria-describedby={(@movable or @stretch) && "#{@ui.id}-help"}
      phx-click={@ui.on_select}
      phx-target={@ui.target}
      phx-value-item={@event.value}
      phx-mounted={JS.ignore_attributes("tabindex")}
      {if @tag == "button", do: [type: "button"], else: []}
      style={"--tone:var(--#{@event.tone});top:#{@event.line * (@ui.height + gap()) + gap()}px;height:#{@ui.height}px;#{place(@event, @scale)}"}
      class={[
        "group/event absolute z-[2] start-(--at) w-(--wide) min-w-1.5 overflow-clip rounded-sm text-start text-xs text-foreground outline-none focus-visible:z-10 focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring",
        @movable && "cursor-grab select-none",
        look(@ui.variant),
        @event.conflict && "border-destructive!"
      ]}
    >
      <span class={[
        "sticky start-(--names) flex h-full w-fit max-w-full min-w-0 gap-1.5 px-1.5",
        if(@ui.size == "sm", do: "items-center", else: "py-1")
      ]}>
        <span
          :if={@ui.variant == "outline" and !@event.icon}
          aria-hidden="true"
          class={["size-2 shrink-0 rounded-full bg-(--tone)", @ui.size != "sm" && "mt-1"]}
        ></span>
        <.icon :if={@event.icon} name={@event.icon} class="size-3.5 shrink-0" />
        <span class="min-w-0 flex-1">
          <%= if @slot != [] do %>
            {render_slot(@slot, @event.source)}
          <% else %>
            <span class="block truncate font-medium">{@event.label}</span>
            <span
              :if={@ui.size != "sm"}
              aria-hidden="true"
              class="block truncate text-[0.6875rem] text-foreground/75 tabular-nums"
            >
              {@time}
            </span>
            <span
              :if={@ui.size == "lg" && @event.note}
              class="block truncate text-[0.6875rem] text-foreground/75"
            >
              {@event.note}
            </span>
          <% end %>
        </span>
        <span
          :if={@event.badge}
          class="shrink-0 self-start rounded-xs bg-(color:--tone)/20 px-1 text-[0.625rem] leading-4 font-semibold"
        >
          {@event.badge}
        </span>
        <.icon
          :if={@event.conflict}
          name="triangle-alert"
          class="size-3.5 shrink-0 text-destructive"
        />
      </span>
      <span class="sr-only">
        , {[@moment, @event.category, @event.conflict && dgettext("moja_ui", "Does not fit here")]
        |> Enum.filter(& &1)
        |> Enum.join(", ")}
      </span>
      <span
        :for={edge <- ~w(start end)}
        :if={@stretch and if(edge == "start", do: @event.first?, else: @event.last?)}
        aria-hidden="true"
        data-resize={edge}
        class={[
          "absolute inset-y-0 w-2 cursor-ew-resize after:absolute after:inset-y-1.5 after:w-0.5 after:rounded-full after:bg-(--tone) after:opacity-0 after:transition-opacity group-hover/event:after:opacity-70 group-focus-visible/event:after:opacity-70 pointer-coarse:w-3",
          if(edge == "start", do: "start-0 after:start-0.5", else: "end-0 after:end-0.5")
        ]}
      ></span>
    </.dynamic_tag>
    """
  end

  attr :event, :map, required: true
  attr :ui, :map, required: true

  defp waiting_item(assigns) do
    movable = assigns.ui.moves and not assigns.event.disabled

    assigns =
      assign(assigns,
        movable: movable,
        tag: if(assigns.ui.on_select || movable, do: "button", else: "div")
      )

    ~H"""
    <.dynamic_tag
      tag_name={@tag}
      id={"#{@ui.id}-wait-#{@event.key}"}
      data-slot="scheduler-waiting"
      data-wait={@event.value}
      data-label={@event.label}
      data-minutes={@event.minutes}
      data-movable={@movable}
      phx-click={@ui.on_select}
      phx-target={@ui.target}
      phx-value-item={@event.value}
      {if @tag == "button", do: [type: "button"], else: []}
      style={"--tone:var(--#{@event.tone})"}
      class={[
        "flex w-44 items-start gap-2 rounded-sm px-2 py-1.5 text-start text-xs text-foreground outline-none focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring @3xl:w-full",
        @movable && "cursor-grab select-none",
        look(@ui.variant)
      ]}
    >
      <span class="min-w-0 flex-1">
        <span class="block truncate font-medium">{@event.label}</span>
        <span class="block truncate text-[0.6875rem] text-foreground/75">
          {[long(@event.minutes), @event.note] |> Enum.filter(& &1) |> Enum.join(" · ")}
        </span>
      </span>
      <span
        :if={@event.badge}
        class="shrink-0 rounded-xs bg-(color:--tone)/20 px-1 text-[0.625rem] leading-4 font-semibold"
      >
        {@event.badge}
      </span>
      <span :if={@event.category} class="sr-only">, {@event.category}</span>
    </.dynamic_tag>
    """
  end

  defp look("soft"),
    do: "border border-(color:--tone)/40 bg-[color-mix(in_oklab,var(--tone)_16%,var(--card))]"

  defp look("outline"), do: "border bg-card shadow-xs"

  defp look("edge"),
    do: "border-s-[3px] border-(--tone) bg-[color-mix(in_oklab,var(--muted)_85%,var(--card))]"

  defp gap, do: @gap

  # -- For the host ------------------------------------------------------------------

  @doc """
  The first and the last day that a view shows, to fetch the bookings of.

      period("week", ~D[2027-03-03], week_starts_on: 1)
      #=> {~D[2027-03-01], ~D[2027-03-07]}
  """
  @spec period(String.t(), Date.t() | String.t(), keyword()) :: {Date.t(), Date.t()}
  def period(view, date, opts \\ []) do
    date = to_date(date)
    start = Date.beginning_of_week(date, week_start(opts[:week_starts_on]))

    case view do
      "day" -> {date, date}
      "week" -> {start, Date.add(start, 6)}
      "weeks" -> {start, Date.add(start, 13)}
      "month" -> {Date.beginning_of_month(date), Date.end_of_month(date)}
    end
  end

  @doc """
  Writes an `on_move` event into your list: the new `:resource`, `:start` and `:end`. One that went
  back to the list has no `:start` and no `:end`, and its length in `:minutes`.

  A booking that was kept as a `DateTime` is one again, in its own zone. A list without the booking,
  or times that cannot be read, come back as they were.
  """
  @spec move([map()], map()) :: [map()]
  def move(events, %{"item" => item, "waiting" => "true"}) do
    change(events, item, fn event ->
      minutes = if get(event, :start), do: minutes_of(event), else: get(event, :minutes)
      put(event, start: nil, end: nil, minutes: minutes)
    end)
  end

  def move(
        events,
        %{"item" => item, "resource" => resource, "start" => start, "end" => finish} = params
      ) do
    whole = params["all_day"] == "true"

    case {read(start, whole), read(finish, whole)} do
      {{:ok, from}, {:ok, to}} ->
        change(events, item, fn event ->
          put(event, resource: resource, start: kept(from, event), end: kept(to, event))
        end)

      _unread ->
        events
    end
  end

  def move(events, _params), do: events

  @doc """
  Whether an `on_move` or an `on_slot_select` event fits: its row has room at that time, as `capacity`
  says, and is not `off`. It looks at the events you give, so give all of that time and not only
  those on screen.
  """
  @spec free?([map()], [map()], map()) :: boolean()
  def free?(_events, _resources, %{"waiting" => "true"}), do: true

  def free?(events, resources, %{"resource" => row, "start" => start, "end" => finish} = params) do
    whole = params["all_day"] == "true"
    resource = Enum.find(resources, &(to_string(get(&1, :value)) == row))

    with true <- resource != nil,
         {:ok, from} <- read(start, whole),
         {:ok, to} <- read(finish, whole) do
      own = bounds(from, to)

      others =
        for event <- events,
            get(event, :start) != nil,
            to_string(get(event, :value)) != params["item"],
            to_string(get(event, :resource)) == row,
            one = bounds(get(event, :start), get(event, :end)),
            over?(one, own),
            do: one

      away =
        Enum.any?(get(resource, :off) || [], &over?(bounds(get(&1, :start), get(&1, :end)), own))

      not away and most([own | others]) <= (get(resource, :capacity) || 1)
    else
      _no -> false
    end
  end

  def free?(_events, _resources, _params), do: false

  defp read(text, true), do: Date.from_iso8601(to_string(text))
  defp read(text, false), do: NaiveDateTime.from_iso8601(to_string(text))

  defp change(events, item, fun),
    do: Enum.map(events, &if(to_string(get(&1, :value)) == item, do: fun.(&1), else: &1))

  # Under the keys that the map has: atoms or strings.
  defp put(event, values) do
    strings = is_map_key(event, "value")

    Enum.reduce(values, event, fn {k, v}, all ->
      Map.put(all, if(strings, do: to_string(k), else: k), v)
    end)
  end

  defp kept(%NaiveDateTime{} = at, event) do
    case get(event, :start) do
      %DateTime{time_zone: zone} -> Repeat.in_zone(at, zone)
      _other -> at
    end
  end

  defp kept(date, _event), do: date

  defp minutes_of(event) do
    {from, to} = bounds(get(event, :start), get(event, :end))
    div(NaiveDateTime.diff(to, from), 60)
  end

  # -- What is where -------------------------------------------------------------------

  # Start and end as two moments: whole days end with the last of them.
  defp bounds(start, finish) do
    from = naive(start)

    to =
      cond do
        date?(start) -> naive(finish || start) |> NaiveDateTime.add(86_400)
        finish -> naive(finish)
        true -> NaiveDateTime.add(from, 3600)
      end

    if NaiveDateTime.compare(to, from) == :lt, do: {from, from}, else: {from, to}
  end

  defp over?({a, b}, {c, d}),
    do: NaiveDateTime.compare(a, d) == :lt and NaiveDateTime.compare(c, b) == :lt

  # How many of them there are at one time, at most.
  defp most(ranges) do
    ranges
    |> Enum.map(fn {from, _} -> Enum.count(ranges, &holds?(&1, from)) end)
    |> Enum.max(fn -> 0 end)
  end

  defp holds?({from, to}, at),
    do: NaiveDateTime.compare(from, at) != :gt and NaiveDateTime.compare(to, at) == :gt

  defp at(time, %{days: days, from: from, span: span}) do
    date = NaiveDateTime.to_date(time)
    before = Enum.count(days, &(Date.compare(&1, date) == :lt))

    if date in days,
      do:
        (before * span + (minutes(time) - from)) |> max(before * span) |> min((before + 1) * span),
      else: before * span
  end

  defp place(%{at: at, to: to}, scale),
    do: "--at:#{share(at, scale)}%;--wide:#{share(to - at, scale)}%"

  defp share(part, scale), do: Float.round(part * 100 / scale.total, 4)

  defp event(source, categories, scale) do
    value = to_string(get(source, :value))
    category = categories[to_string(get(source, :category))]
    raw = get(source, :start)
    whole = date?(raw)
    {start, until} = bounds(raw, get(source, :end))

    source
    |> common(value, category)
    |> Map.merge(%{
      resource: to_string(get(source, :resource)),
      whole: whole,
      start: start,
      finish: if(whole, do: NaiveDateTime.add(until, -86_400), else: until),
      until: until,
      at: at(start, scale),
      to: at(until, scale),
      first?: NaiveDateTime.to_date(start) in scale.days,
      last?: NaiveDateTime.to_date(NaiveDateTime.add(until, -1)) in scale.days,
      line: 0,
      conflict: false
    })
  end

  defp waits(source, categories) do
    value = to_string(get(source, :value))

    source
    |> common(value, categories[to_string(get(source, :category))])
    |> Map.put(:minutes, get(source, :minutes) || 60)
  end

  defp common(source, value, category) do
    %{
      source: source,
      value: value,
      key: key(value),
      label: to_string(get(source, :label)),
      note: get(source, :note),
      icon: get(source, :icon),
      badge: get(source, :badge),
      disabled: get(source, :disabled) == true,
      category: category && get(category, :label),
      tone: token(get(source, :tone) || (category && get(category, :tone)))
    }
  end

  defp row(source, by_row, scale, height, assigns) do
    value = to_string(get(source, :value))
    capacity = get(source, :capacity) || 1
    {events, lines} = by_row |> Map.get(value, []) |> stack()

    events =
      if assigns.conflicts, do: Enum.map(events, &conflict(&1, events, capacity)), else: events

    closed = closed(source, scale)

    off =
      for one <- get(source, :off) || [] do
        {from, to} = bounds(get(one, :start), get(one, :end))
        %{from: from, until: to, at: at(from, scale), to: at(to, scale), label: get(one, :label)}
      end

    %{
      source: source,
      value: value,
      key: key(value),
      label: to_string(get(source, :label)),
      note: get(source, :note),
      group: get(source, :group),
      avatar: get(source, :avatar),
      icon: get(source, :icon),
      capacity: capacity,
      events: events,
      # Room for one more line than none, and for a name with two lines and a load.
      height:
        max(
          max(lines, 1) * (height + @gap) + @gap,
          if(assigns.load, do: 56, else: if(assigns.size == "sm", do: 34, else: 50))
        ),
      shade:
        closed
        |> Enum.reject(fn part -> Enum.any?(off, &(&1.at <= part.at and &1.to >= part.to)) end)
        |> Enum.concat(off)
        |> Enum.filter(&(&1.to > &1.at)),
      closed: Enum.map(closed, &[iso(&1.from, false), iso(&1.until, false)]),
      off: Enum.map(off, &[iso(&1.from, false), iso(&1.until, false)]),
      open: with({from, _to} <- get(source, :hours), do: from * 60),
      load: load(events, closed ++ off, scale, capacity)
    }
  end

  # The hours and days on which a row cannot be booked.
  defp closed(source, scale) do
    days = get(source, :days)
    {open, close} = get(source, :hours) || {0, 24}

    for day <- scale.days,
        {from, to} <-
          if(days && Date.day_of_week(day) not in days,
            do: [{0, 24}],
            else: [{0, open}, {close, 24}]
          ),
        from = max(from * 60, scale.from),
        to = min(to * 60, scale.from + scale.span),
        to > from do
      start = NaiveDateTime.new!(day, ~T[00:00:00])
      begins = Enum.count(scale.days, &(Date.compare(&1, day) == :lt)) * scale.span - scale.from

      %{
        from: NaiveDateTime.add(start, from * 60),
        until: NaiveDateTime.add(start, to * 60),
        at: begins + from,
        to: begins + to,
        label: nil
      }
    end
  end

  # Each booking in the first line that is free by then.
  defp stack(events) do
    {events, ends} =
      events
      |> Enum.sort_by(&{&1.at, -&1.to, &1.label})
      |> Enum.map_reduce([], fn event, ends ->
        case Enum.find_index(ends, &(&1 <= event.at)) do
          nil -> {%{event | line: length(ends)}, ends ++ [event.to]}
          line -> {%{event | line: line}, List.replace_at(ends, line, event.to)}
        end
      end)

    {events, length(ends)}
  end

  defp conflict(event, events, capacity) do
    own = {event.start, event.until}
    near = for one <- events, over?({one.start, one.until}, own), do: {one.start, one.until}
    # Only where this one is.
    from = Enum.map(near, fn {a, b} -> {later(a, event.start), b} end)
    %{event | conflict: most(from) > capacity}
  end

  defp later(a, b), do: if(NaiveDateTime.compare(a, b) == :lt, do: b, else: a)

  # Of the minutes that can be booked, those that are, in percent.
  defp load(events, shade, scale, capacity) do
    free = scale.total - covered(Enum.map(shade, &{&1.at, &1.to}))
    booked = events |> Enum.map(&(&1.to - &1.at)) |> Enum.sum()
    if free > 0, do: round(booked * 100 / (free * capacity)), else: nil
  end

  defp covered(ranges) do
    {sum, _end} =
      ranges
      |> Enum.sort()
      |> Enum.reduce({0, 0}, fn {from, to}, {sum, last} ->
        {sum + max(to - max(from, last), 0), max(to, last)}
      end)

    sum
  end

  defp groups(rows) do
    rows
    |> Enum.map(& &1.group)
    |> Enum.uniq()
    |> Enum.with_index()
    |> Enum.map(fn {group, index} -> {group, index, Enum.filter(rows, &(&1.group == group))} end)
  end

  # The row that has the end of the board under it, and no line.
  defp last([]), do: nil

  defp last(groups) do
    {_group, index, rows} = List.last(groups)
    {List.last(rows).value, index}
  end

  # -- The head ------------------------------------------------------------------------

  defp hours(assigns) do
    for hour <- assigns.first_hour..(assigns.last_hour - 1)//1,
        do: %{label: clock(hour * 60, assigns.time_format), above: nil, now: false}
  end

  defp day_column(day, "month", today),
    do: %{label: day.day, above: short_day(Date.day_of_week(day)), now: day == today}

  defp day_column(day, _view, today),
    do: %{label: "#{short_day(Date.day_of_week(day))} #{day.day}", above: nil, now: day == today}

  defp title("month", [day | _]),
    do: dgettext("moja_ui", "%{month} %{year}", month: month_name(day.month), year: day.year)

  defp title("day", [day]) do
    dgettext("moja_ui", "%{weekday} %{day} %{month} %{year}",
      weekday: day_name(Date.day_of_week(day)),
      day: day.day,
      month: month_name(day.month),
      year: day.year
    )
  end

  defp title(_view, days), do: between(hd(days), List.last(days))

  defp between(from, to),
    do:
      dgettext("moja_ui", "%{from} to %{to}",
        from: if(from.year == to.year, do: short_date(from), else: full_date(from)),
        to: full_date(to)
      )

  defp short_date(date),
    do: dgettext("moja_ui", "%{day} %{month}", day: date.day, month: month_name(date.month))

  defp full_date(date) do
    dgettext("moja_ui", "%{day} %{month} %{year}",
      day: date.day,
      month: month_name(date.month),
      year: date.year
    )
  end

  defp long_day(date) do
    dgettext("moja_ui", "%{weekday} %{day} %{month}",
      weekday: day_name(Date.day_of_week(date)),
      day: date.day,
      month: month_name(date.month)
    )
  end

  # When it is, in words.
  defp moment(event, format) do
    first = NaiveDateTime.to_date(event.start)
    last = NaiveDateTime.to_date(event.finish)

    cond do
      event.whole and first == last ->
        long_day(first)

      event.whole ->
        between(first, last)

      first == last ->
        "#{long_day(first)}, #{hours_of(event, format)}"

      true ->
        "#{long_day(first)}, #{time(event.start, format)} – #{long_day(last)}, #{time(event.finish, format)}"
    end
  end

  # On the booking itself, where there is little room.
  defp short_time(%{whole: true} = event, _ui) do
    first = NaiveDateTime.to_date(event.start)
    last = NaiveDateTime.to_date(event.finish)
    if first == last, do: short_date(first), else: "#{first.day} – #{short_date(last)}"
  end

  defp short_time(event, ui), do: hours_of(event, ui.format)

  defp hours_of(event, format), do: "#{time(event.start, format)} – #{time(event.finish, format)}"

  defp time(at, format), do: clock(minutes(at), format)

  defp clock(minute, format) do
    hour = div(minute, 60)
    rest = minute |> rem(60) |> Integer.to_string() |> String.pad_leading(2, "0")

    if format == "12",
      do: "#{twelve(hour)}:#{rest} #{half(hour)}",
      else: "#{String.pad_leading(to_string(hour), 2, "0")}:#{rest}"
  end

  defp twelve(hour), do: if(rem(hour, 12) == 0, do: 12, else: rem(hour, 12))

  defp half(hour),
    do: if(rem(hour, 24) < 12, do: dgettext("moja_ui", "AM"), else: dgettext("moja_ui", "PM"))

  defp long(minutes) when rem(minutes, 1440) == 0,
    do: dngettext("moja_ui", "1 day", "%{count} days", div(minutes, 1440))

  defp long(minutes) when minutes >= 60 and rem(minutes, 60) == 0,
    do: dgettext("moja_ui", "%{count} h", count: div(minutes, 60))

  defp long(minutes) when minutes > 60,
    do:
      dgettext("moja_ui", "%{hours} h %{minutes} min",
        hours: div(minutes, 60),
        minutes: rem(minutes, 60)
      )

  defp long(minutes), do: dgettext("moja_ui", "%{count} min", count: minutes)

  # -- The bar -------------------------------------------------------------------------

  defp go(assigns, date, view) do
    [
      type: "button",
      "phx-click": assigns.on_navigate,
      "phx-target": assigns.target,
      "phx-value-date": Date.to_iso8601(date),
      "phx-value-view": view
    ]
  end

  defp other("day", date, by), do: Date.add(date, by)
  defp other("week", date, by), do: Date.add(date, 7 * by)
  defp other("weeks", date, by), do: Date.add(date, 14 * by)
  defp other("month", date, 1), do: Date.add(Date.end_of_month(date), 1)

  defp other("month", date, -1),
    do: date |> Date.beginning_of_month() |> Date.add(-1) |> Date.beginning_of_month()

  defp view_name("day"), do: dgettext("moja_ui", "Day")
  defp view_name("week"), do: dgettext("moja_ui", "Week")
  defp view_name("weeks"), do: dgettext("moja_ui", "2 weeks")
  defp view_name("month"), do: dgettext("moja_ui", "Month")

  # By how many of the minutes that are shown a booking moves.
  defp snap(%{view: "day", step: step}, _span), do: step
  defp snap(%{view: "week", step: step}, _span), do: max(step, 30)
  defp snap(_assigns, span), do: span

  defp texts do
    %{
      taken: dgettext("moja_ui", "{name} is taken at that time."),
      away: dgettext("moja_ui", "{name} cannot be booked at that time."),
      full: dgettext("moja_ui", "No row has room for it."),
      waiting: dgettext("moja_ui", "Back to the list"),
      moved: dgettext("moja_ui", "{label} moved: {when}"),
      refused: dgettext("moja_ui", "{label} was not moved."),
      am: dgettext("moja_ui", "AM"),
      pm: dgettext("moja_ui", "PM"),
      days: Enum.map(1..7, &day_name/1),
      short: Enum.map(1..7, &short_day/1),
      months: Enum.map(1..12, &month_name/1),
      day:
        dgettext("moja_ui", "%{weekday} %{day} %{month}",
          weekday: "{weekday}",
          day: "{day}",
          month: "{month}"
        )
    }
  end

  # -- Small things ----------------------------------------------------------------------

  defp check!(assigns) do
    if assigns.last_hour <= assigns.first_hour or assigns.first_hour < 0 or assigns.last_hour > 24,
      do: raise(ArgumentError, "scheduler: `first_hour` must be before `last_hour`, from 0 to 24")

    if unknown = Enum.find(assigns.refuse, &(&1 not in ~w(overlap off))),
      do:
        raise(
          ArgumentError,
          "scheduler: `refuse` knows \"overlap\" and \"off\", not #{inspect(unknown)}"
        )
  end

  defp token(nil), do: "primary"
  defp token("muted"), do: "muted-foreground"

  defp token(tone) do
    if to_string(tone) in @tones,
      do: to_string(tone),
      else:
        raise(
          ArgumentError,
          "scheduler: unknown tone #{inspect(tone)}; use one of #{Enum.join(@tones, ", ")}"
        )
  end

  defp key(value),
    do: if(value =~ ~r/\A[\w-]+\z/, do: value, else: Base.url_encode64(value, padding: false))

  defp initials(name) do
    name
    |> String.split()
    |> Enum.take(2)
    |> Enum.map_join(&String.first/1)
    |> String.upcase()
  end

  defp get(map, key), do: Map.get(map, key) || Map.get(map, to_string(key))

  defp minutes(at), do: at.hour * 60 + at.minute

  defp iso(at, true), do: at |> NaiveDateTime.to_date() |> Date.to_iso8601()
  defp iso(at, _times), do: at |> NaiveDateTime.truncate(:second) |> NaiveDateTime.to_iso8601()

  defp date?(%{hour: _}), do: false
  defp date?(%Date{}), do: true
  defp date?(text) when is_binary(text), do: byte_size(text) == 10
  defp date?(_other), do: false

  defp naive(nil), do: nil
  defp naive(%NaiveDateTime{} = at), do: at
  defp naive(%DateTime{} = at), do: DateTime.to_naive(at)
  defp naive(%Date{} = day), do: NaiveDateTime.new!(day, ~T[00:00:00])
  defp naive(<<_::binary-size(10)>> = day), do: day |> Date.from_iso8601!() |> naive()
  defp naive(at) when is_binary(at), do: NaiveDateTime.from_iso8601!(at)

  defp to_date(nil), do: nil
  defp to_date(%Date{} = date), do: date
  defp to_date(at), do: at |> naive() |> NaiveDateTime.to_date()

  defp week_start(nil),
    do:
      if(String.starts_with?(Gettext.get_locale(MojaUI.Host.Gettext), "en"),
        do: :sunday,
        else: :monday
      )

  defp week_start(day),
    do: Enum.at(~w(sunday monday tuesday wednesday thursday friday saturday)a, day)

  defp command(%JS{ops: ops}, _target), do: encode(ops)
  defp command(event, nil), do: command(JS.push(event), nil)
  defp command(event, target), do: command(JS.push(event, target: target), nil)

  defp encode(term), do: Phoenix.json_library().encode!(term)

  defp day_name(1), do: dgettext("moja_ui", "Monday")
  defp day_name(2), do: dgettext("moja_ui", "Tuesday")
  defp day_name(3), do: dgettext("moja_ui", "Wednesday")
  defp day_name(4), do: dgettext("moja_ui", "Thursday")
  defp day_name(5), do: dgettext("moja_ui", "Friday")
  defp day_name(6), do: dgettext("moja_ui", "Saturday")
  defp day_name(7), do: dgettext("moja_ui", "Sunday")

  defp short_day(1), do: dgettext("moja_ui", "Mon")
  defp short_day(2), do: dgettext("moja_ui", "Tue")
  defp short_day(3), do: dgettext("moja_ui", "Wed")
  defp short_day(4), do: dgettext("moja_ui", "Thu")
  defp short_day(5), do: dgettext("moja_ui", "Fri")
  defp short_day(6), do: dgettext("moja_ui", "Sat")
  defp short_day(7), do: dgettext("moja_ui", "Sun")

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
end
