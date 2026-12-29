defmodule MojaUI.Components.Gantt do
  @moduledoc """
  A plan on a time line: tasks with their parts, their progress and what waits for what.

      <.gantt id="plan" label="Office move" tasks={@tasks} />

  The server works everything out from a list of tasks: the time that is shown, the bars, the
  summaries and the lines between tasks. A colocated hook (`phx-hook=".Gantt"`) opens and
  closes branches, scrolls, and moves a bar while someone holds it.

  ## Tasks

  `tasks` is a list of maps (atom or string keys):

    * `id` (unique) and `label`;
    * `start` and `end`: a `Date` or an ISO string. The end is the last day, so a task of one
      day has the same date twice;
    * `progress`: 0 to 100;
    * `children`: the parts of the task. Its own bar is then a summary: from the first start to
      the last end, with the progress of the parts by their length;
    * `milestone: true`: a moment, drawn as a diamond on `start`;
    * `after`: the ids of the tasks that must end before this one starts;
    * `planned`: `{start, end}` as it was first planned, drawn with `baseline`;
    * `tone`: `chart-1` to `chart-5`, `primary`, `success`, `destructive` or `muted`;
    * `tentative: true`: not certain yet, drawn with stripes and a broken line;
    * `locked: true`: cannot be changed by hand;
    * `bars`: several bars on one row, such as the jobs of a person. Each is a map like a task.
      Bars that overlap go on lanes of their own.

  A task with no dates is a row with no bar.

  ## The time line

  `scale` is `day`, `week`, `month` or `quarter`. The time that shows follows from the tasks; set
  `from` and `to` to choose it. Days off (`days_off`, and `holidays`) are shaded in the two finer
  scales. Dates are written in the page's language, and the week starts where the language starts it.

  ## The bar

  The bar is the same as over `event_calendar`: a button that goes to today, the scale as a menu,
  two arrows that go one screen of time back and on, and the months that show. The menu is there
  with `on_scale_change`, which gets `%{"value" => scale}`. The slot `:actions` is at the end.
  `controls={false}` leaves out all but that slot. `show/2` goes to a date or a task from a
  button of your own.

  ## What needs a look

  A task that starts before one it waits for has ended gets a warning sign, and the line between
  them is broken and red. So does a task that ends later than planned, or that should have
  ended before today. The words are in the tooltip and are read out. `marks={false}` turns it off.

  ## On a narrow page

  Below 32rem the chart is a list with the dates in words. `narrow="timeline"` keeps the time
  line, with a small column of names; choose it when bars are changed by hand.

  ## Changing by hand

  With `on_change` a bar can be moved, stretched at both ends, and its progress set; `editable` says
  which of these. The steps are days, or weeks in the two coarser scales (`snap`). On a touch
  screen a bar is taken hold of after a short press, so that the page still scrolls.

  Letting go sends one event. The bar stays where it was put until the server answers, and
  then shows what the server says. So a change is refused by doing nothing.

      def handle_event("change", params, socket),
        do: {:noreply, update(socket, :tasks, &MojaUI.Components.Gantt.put_change(&1, params))}

  `params` holds `id`, `value` (the task), `change` (`move`, `start`, `end` or `progress`), `start`, `end`
  and `progress`. They come from the browser: check that the person may do it. A change from the server
  in the middle of a move does not end it.

  ## Slots

  `:name`, `:bar` and `:tooltip_content` get a map with `task` (your own map), `start`, `end`, `progress`, `summary`,
  `milestone` and `notes` (what needs a look, in words). `:col` adds a column beside the names.

  ## Keyboard

  Pattern: Treegrid

  | Key | Action |
  |---|---|
  | `ArrowDown`, `ArrowUp` | Moves to the next or the previous task |
  | `ArrowRight` | Opens a task with parts, or moves to its first part (left in right-to-left) |
  | `ArrowLeft` | Closes a task with parts, or moves to the task it belongs to (right in right-to-left) |
  | `Home`, `End` | Moves to the first or the last task |
  | `Enter` | On a task, brings its bar into view and chooses it |
  | `Tab` | From a task to its bar, when it can be changed |
  | `Space`, `Enter` | On a bar, picks it up; again, puts it down |
  | `ArrowLeft`, `ArrowRight` | Moves the held bar; with `Shift` its end, with `Alt` its start |
  | `ArrowUp`, `ArrowDown` | Changes the progress of the held bar |
  | `Escape` | Puts the held bar back, hides the tooltip or closes the menu |
  | `D`, `W`, `M`, `Q` | Shows days, weeks, months or quarters |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1, button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "gantt"

  @scales ~w(day week month quarter)
  # How wide a day is, in pixels.
  @day_width %{"day" => 40, "week" => 16, "month" => 5, "quarter" => 2}
  # The time line is at least this wide, so that a short plan does not end in the middle.
  @min_width 960

  # The height of a lane and of a bar in it, in pixels.
  @sizes %{"sm" => {32, 18}, "default" => {40, 24}, "lg" => {48, 28}}

  @tones %{
    "chart-1" => "[--tone:var(--chart-1)]",
    "chart-2" => "[--tone:var(--chart-2)]",
    "chart-3" => "[--tone:var(--chart-3)]",
    "chart-4" => "[--tone:var(--chart-4)]",
    "chart-5" => "[--tone:var(--chart-5)]",
    "primary" => "[--tone:var(--primary)]",
    "success" => "[--tone:var(--success)]",
    "destructive" => "[--tone:var(--destructive)]",
    "muted" => "[--tone:var(--muted-foreground)]"
  }

  @edits ~w(move resize progress)

  # The bar and its menu have the classes of `event_calendar`; a test holds the two together.
  @control "h-7 px-2.5 text-[0.8125rem] pointer-coarse:h-9"
  @square "size-7 pointer-coarse:size-9"
  @controls "**:data-[slot=button]:h-7 **:data-[slot=button]:gap-1.5 **:data-[slot=button]:px-2.5 " <>
              "**:data-[slot=button]:text-[0.8125rem] pointer-coarse:**:data-[slot=button]:h-9"

  @popup "fixed inset-auto m-0 max-h-[calc(100dvh-1rem)] max-w-[calc(100vw-1rem)] overflow-y-auto " <>
           "rounded-md border bg-popover text-popover-foreground shadow-md open:animate-enter"

  attr :id, :string, required: true, doc: "The ids of the rows and the bars derive from it."

  attr :label, :string,
    default: nil,
    doc: "The chart's name for a screen reader. Required unless `aria-labelledby` is given."

  attr :tasks, :list, required: true, doc: "The tasks and their parts; see \"Tasks\"."

  attr :scale, :string,
    default: "week",
    values: @scales,
    doc: "How fine the time line is: `day`, `week`, `month` or `quarter`."

  attr :from, :any,
    default: nil,
    doc: "The first day that shows. Follows from the tasks if left out."

  attr :to, :any,
    default: nil,
    doc: "The last day that shows. Follows from the tasks if left out."

  attr :today, :any,
    default: nil,
    doc:
      "The day of the line for today: a date, `nil` for the server's day (UTC), `false` for no line."

  attr :scroll_to, :any,
    default: "today",
    doc:
      "What shows first: `today` (or the start, if today is outside the schedule), `start` or a date."

  attr :days_off, :list,
    default: [6, 7],
    doc: "The shaded days of the week, 1 for Monday to 7 for Sunday. `[]` for none."

  attr :holidays, :list, default: [], doc: "More shaded days, as dates."

  attr :week_starts_on, :integer,
    default: nil,
    doc:
      "The first day of the week, 0 for Sunday. Defaults to Sunday in English, Monday otherwise."

  attr :day_width, :integer,
    default: nil,
    doc: "How wide a day is, in pixels, in place of the scale's."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The height of the rows."

  attr :variant, :string,
    default: "soft",
    values: ~w(soft solid),
    doc:
      "`soft`: a light bar with a line around it. `solid`: a full colour, with the label beside it."

  attr :bar_label, :string,
    default: "auto",
    values: ~w(auto inside beside none),
    doc: "Where the name on a bar is. `auto` puts it inside when there is room, else beside it."

  attr :baseline, :boolean,
    default: false,
    doc: "Draws what was `planned` as a thin line under each bar."

  attr :links, :boolean, default: true, doc: "Draws the lines between tasks."
  attr :marks, :boolean, default: true, doc: "Marks tasks that are late or start too early."

  attr :tooltip, :boolean,
    default: true,
    doc: "Shows the dates and more when a bar is pointed at."

  attr :narrow, :string,
    default: "list",
    values: ~w(list timeline),
    doc:
      "Below 32rem: a list with the dates in words, or the time line with a small column of names."

  attr :name_label, :string,
    default: nil,
    doc: "The heading over the names. Defaults to \"Task\"."

  attr :name_width, :string, default: "14rem", doc: "How wide the column of names is."

  attr :open, :list,
    default: nil,
    doc: "The ids of the open tasks, when the server keeps them. Left out, all are open at first."

  attr :on_open_change, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "open" => ids}`.)

  attr :value, :any, default: nil, doc: "The id of the chosen task."

  attr :on_select, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}` for a click or `Enter` on a task; receives `%{"id" => id, "value" => task}`.)

  attr :on_change, :any,
    default: nil,
    doc: "Event name or `%JS{}`. Lets people change the bars; see \"Changing by hand\"."

  attr :editable, :list,
    default: @edits,
    doc: "What can be changed, with `on_change`: any of `move`, `resize` and `progress`."

  attr :snap, :integer,
    default: nil,
    doc: "How many days one step is. Defaults to 1, and to 7 in the scales `month` and `quarter`."

  attr :controls, :boolean, default: true, doc: "Shows the bar over the chart; see \"The bar\"."
  attr :scales, :list, default: @scales, doc: "The scales the menu offers."

  attr :shortcuts, :boolean,
    default: true,
    doc: "Whether a key chooses a scale while the focus is in the chart."

  attr :on_scale_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}`; shows the menu of scales and receives `%{"id" => id, "value" => scale}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :loading, :boolean, default: false, doc: "The tasks are on their way: placeholder rows."

  attr :class, :any,
    default: nil,
    doc: "Merged onto the frame. `max-h-96` makes the rows scroll under the head."

  attr :rest, :global

  slot :name, doc: "The name of a task, in place of its label. `:let` gives the map of \"Slots\"."
  slot :bar, doc: "What is on a bar, in place of its label. `:let` gives the map of \"Slots\"."
  slot :tooltip_content, doc: "The tooltip of a bar. `:let` gives the map of \"Slots\"."
  slot :actions, doc: "At the end of the bar, such as a button for a new task."
  slot :empty, doc: "Shown when there are no tasks."

  slot :col, doc: "A column beside the names. `:let` gives the map of \"Slots\"." do
    attr :label, :string, required: true
    attr :width, :string, doc: "Defaults to `6rem`."
    attr :class, :any
  end

  def gantt(assigns) do
    validate!(assigns)

    {labelledby, rest} = Map.pop(assigns.rest, :"aria-labelledby")
    edits = if assigns.on_change, do: assigns.editable, else: []
    {lane, bar} = Map.fetch!(@sizes, assigns.size)
    day = assigns.day_width || @day_width[assigns.scale]
    today = if assigns.today != false, do: date(assigns.today) || Date.utc_today()

    look = %{
      day: day,
      lane: lane,
      bar: bar,
      top: div(lane - bar - if(assigns.baseline, do: 8, else: 0), 2),
      baseline: assigns.baseline,
      radius: if(assigns.size == "sm", do: "rounded-xs", else: "rounded-sm"),
      label: if(assigns.variant == "solid", do: "beside", else: assigns.bar_label),
      variant: assigns.variant,
      list: assigns.narrow == "list",
      edits: edits,
      selects: assigns.on_select != nil,
      tooltip: assigns.tooltip
    }

    rows =
      assigns.tasks
      |> rows()
      |> note(assigns.marks, today)
      |> lay(assigns.open && MapSet.new(assigns.open, &to_string/1), lane)

    look = Map.put(look, :tree, Enum.any?(rows, & &1.branch))
    range = range(rows, assigns, look)

    assigns =
      assigns
      |> assign(:labelledby, labelledby)
      |> assign(:rest, rest)
      |> assign(:look, look)
      |> assign(:rows, rows)
      |> assign(:range, range)
      |> assign(:today, if(today && in_range?(today, range), do: today))
      |> assign(:height, rows |> Enum.reject(& &1.hidden) |> Enum.map(& &1.height) |> Enum.sum())
      |> assign(:value, assigns.value && to_string(assigns.value))
      |> assign(:snap, assigns.snap || if(assigns.scale in ~w(day week), do: 1, else: 7))
      |> assign(:names, names_width(assigns))
      |> assign(:text, JSON.encode!(texts()))
      |> assign(:push_change, to_js(assigns.on_change, assigns.target))
      |> assign(:push_select, to_js(assigns.on_select, assigns.target))
      |> assign(:push_open, to_js(assigns.on_open_change, assigns.target))

    ~H"""
    <div
      id={@id}
      phx-hook=".Gantt"
      phx-mounted={JS.ignore_attributes(["data-moving", "data-still"])}
      data-slot="gantt"
      data-from={Date.to_iso8601(@range.first)}
      data-day={@look.day}
      data-total={days(@range)}
      data-snap={@snap}
      data-today={@today && Date.diff(@today, @range.first)}
      data-scroll-to={scroll_to(@scroll_to, @range)}
      data-open={@open && JSON.encode!(Enum.map(@open, &to_string/1))}
      data-on-change={@push_change}
      data-on-select={@push_select}
      data-on-open={@push_open}
      data-text={@text}
      data-shortcuts={@shortcuts}
      class={
        cn([
          "group/gantt @container relative flex w-full min-w-0 flex-col overflow-hidden rounded-lg border bg-(--gantt-surface) text-sm text-card-foreground [--gantt-surface:var(--card)]",
          @class
        ])
      }
      {@rest}
    >
      <.nav_bar
        :if={(@controls and @rows != []) or @actions != []}
        id={@id}
        controls={@controls and @rows != []}
        list={@look.list}
        scale={@scale}
        scales={if @on_scale_change && length(@scales) > 1, do: @scales, else: []}
        choose={@on_scale_change && scale_js(@on_scale_change, @id, @target)}
        shortcuts={@shortcuts}
        today={@today}
        title={months_between(@range.first, @range.last)}
        actions={@actions}
      />
      <div
        :if={@rows == []}
        aria-busy={@loading && "true"}
        class="p-4"
      >
        <div :if={@loading} class="grid gap-3">
          <span class="sr-only" role="status">{dgettext("moja_ui", "Loading")}</span>
          <div :for={{at, width} <- [{0, 40}, {10, 30}, {30, 25}, {45, 45}]} class="flex gap-4">
            <.skeleton class="h-5 w-32 shrink-0" />
            <div class="flex-1">
              <.skeleton class="h-5" style={"margin-inline-start:#{at}%;width:#{width}%"} />
            </div>
          </div>
        </div>
        <div :if={!@loading and @empty != []}>{render_slot(@empty)}</div>
        <p :if={!@loading and @empty == []} class="py-6 text-center text-muted-foreground">
          {dgettext("moja_ui", "Nothing here.")}
        </p>
      </div>
      <div
        :if={@rows != []}
        id={"#{@id}-scroll"}
        data-gantt-scroll
        class="relative min-h-0 overflow-auto overscroll-x-contain"
      >
        <div
          role={if @look.tree, do: "treegrid", else: "grid"}
          aria-label={@label}
          aria-labelledby={@labelledby}
          aria-busy={@loading && "true"}
          aria-readonly={@look.edits == [] && "true"}
          style={"--names:#{@names};--day:#{@look.day}px;--span:calc(#{days(@range)}*var(--day))"}
          class={[
            "min-w-full w-[calc(var(--gantt-names)+var(--span))]",
            if(@look.list,
              do: "[--gantt-names:var(--names)] @max-lg:w-full",
              else: "[--gantt-names:var(--names)] @max-lg:[--gantt-names:7.5rem]"
            ),
            @loading && "opacity-60"
          ]}
        >
          <div role="rowgroup" class={["sticky top-0 z-30", @look.list && "@max-lg:hidden"]}>
            <div role="row" class="flex h-14 bg-(--gantt-surface)">
              <div class="sticky start-0 z-10 flex w-(--gantt-names) shrink-0 items-end border-e border-b bg-(--gantt-surface) pb-1.5 text-xs font-medium text-muted-foreground">
                <div role="columnheader" class="min-w-0 flex-1 truncate ps-3 pe-2">
                  {@name_label || dgettext("moja_ui", "Task")}
                </div>
                <div
                  :for={col <- @col}
                  role="columnheader"
                  style={"width:#{col[:width] || "6rem"}"}
                  class={cn(["shrink-0 truncate px-2 @max-lg:hidden", col[:class]])}
                >
                  {col.label}
                </div>
              </div>
              <div role="columnheader" class="relative w-(--span) shrink-0 border-b">
                <span class="sr-only">
                  {dgettext("moja_ui", "Time line, %{dates}",
                    dates: between(@range.first, @range.last)
                  )}
                </span>
                <div aria-hidden="true" class="text-xs whitespace-nowrap select-none">
                  <div
                    :for={part <- groups(@scale, @range, @look.day)}
                    style={place(part)}
                    data-first={part.at == 0}
                    class="absolute top-0 start-[calc(var(--at)*var(--day))] h-7 w-[calc(var(--days)*var(--day))] not-data-first:border-s"
                  >
                    <span
                      data-gantt-part={part.at + part.days}
                      class="sticky start-(--gantt-names) inline-block max-w-full truncate px-2 pt-1.5 font-medium data-cut:invisible"
                    >
                      {part.label}
                    </span>
                  </div>
                  <div
                    :for={part <- units(@scale, @range, @week_starts_on)}
                    style={place(part)}
                    data-now={now?(part, @today, @range)}
                    data-first={part.at == 0}
                    class={[
                      "absolute top-7 start-[calc(var(--at)*var(--day))] h-7 w-[calc(var(--days)*var(--day))] overflow-hidden not-data-first:border-s pt-1 text-muted-foreground data-now:font-semibold data-now:text-foreground",
                      if(@scale == "day", do: "text-center text-[11px]", else: "px-2")
                    ]}
                  >
                    {part.label}
                  </div>
                </div>
              </div>
            </div>
          </div>
          <div role="rowgroup" data-gantt-body class="relative">
            <div
              aria-hidden="true"
              class={[
                "pointer-events-none absolute inset-y-0 start-(--gantt-names) w-(--span)",
                @look.list && "@max-lg:hidden"
              ]}
            >
              <div
                :for={part <- off(@scale, @range, @days_off, @holidays)}
                data-off
                style={place(part)}
                class="absolute inset-y-0 start-[calc(var(--at)*var(--day))] w-[calc(var(--days)*var(--day))] bg-muted"
              />
              <div
                :for={part <- tl(units(@scale, @range, @week_starts_on))}
                style={place(part)}
                class="absolute inset-y-0 start-[calc(var(--at)*var(--day))] border-s"
              />
              <div
                :if={@today}
                data-gantt-now
                style={"--at:#{Date.diff(@today, @range.first)}"}
                class="absolute inset-y-0 start-[calc((var(--at)+0.5)*var(--day)-1px)] w-px bg-destructive before:absolute before:-start-[3px] before:top-0 before:size-2 before:rounded-full before:bg-destructive"
              />
              <svg
                :if={@links}
                width={days(@range) * @look.day}
                height={@height}
                class="absolute top-0 start-0 h-full overflow-hidden rtl:-scale-x-100"
              >
                <.wire :for={link <- links(@rows, @range, @look)} link={link} />
              </svg>
            </div>
            <.task_row
              :for={row <- @rows}
              row={row}
              root={@id}
              range={@range}
              look={@look}
              first={row == hd(@rows)}
              chosen={row.id == @value}
              cols={@col}
              name={@name}
              bar={@bar}
              tooltip_content={@tooltip_content}
            />
          </div>
        </div>
      </div>
      <p :if={@look.edits != []} id={"#{@id}-help"} hidden>
        {dgettext(
          "moja_ui",
          "Press Space to pick it up. The left and right arrow keys move it, with Shift its end and with Alt its start. The up and down arrow keys change the progress. Space saves and Escape puts it back."
        )}
      </p>
      <p
        :if={@look.edits != []}
        id={"#{@id}-status"}
        role="status"
        aria-live="assertive"
        phx-update="ignore"
        class="sr-only"
      >
      </p>
      <div
        :if={@look.edits != []}
        id={"#{@id}-dates"}
        popover="manual"
        phx-update="ignore"
        aria-hidden="true"
        class="pointer-events-none fixed inset-auto m-0 rounded-md border-0 bg-foreground px-2.5 py-1 text-xs font-medium whitespace-nowrap text-background tabular-nums"
      >
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Gantt">
      // The server draws the chart. This opens and closes rows, scrolls, shows a tooltip, and
      // moves a bar while it is held.
      //
      // What the server says about a bar is in its data attributes, which are never written
      // here. A held bar differs only in its style, so a patch in the middle of a move is
      // painted over, and a refused change is undone by painting what the data says.
      const HOLD = 220; // how long a finger rests on a bar before it is lifted
      const SLOP = 4; // how far a pointer goes before it is a drag
      const EDGE = 40; // how near an edge scrolls
      const DAY = 86400000;
      const CONTROLS = "a, button, input, select, textarea, label, summary";

      const clamp = (n, lo, hi) => Math.max(lo, Math.min(n, hi));

      // Where the server has a bar.
      const drawn = ({ dataset: { at, days, progress = 0 } }) => ({
        at: Number(at),
        days: Number(days),
        progress: Number(progress),
      });

      // The same line as `route/4` draws on the server.
      const route = (x1, y1, x2, y2, lane) => {
        const points = [[x1, y1]];
        if (x2 - x1 >= 9) {
          const x = Math.min(x1 + 8, x2 - 7);
          if (y1 !== y2) points.push([x, y1], [x, y2]);
        } else {
          const y = y2 + (y2 > y1 ? -lane / 2 : lane / 2);
          points.push([x1 + 8, y1], [x1 + 8, y], [x2 - 8, y], [x2 - 8, y2]);
        }
        points.push([x2 - 1, y2]);
        const near = ([ax, ay], [bx, by]) => {
          const far = Math.abs(bx - ax) + Math.abs(by - ay);
          const r = Math.min(4, far / 2);
          return far ? [ax + ((bx - ax) * r) / far, ay + ((by - ay) * r) / far] : [ax, ay];
        };
        return points
          .map((p, i) => {
            if (!i) return `M${p}`;
            if (i === points.length - 1) return `L${p}`;
            return `L${near(p, points[i - 1])}Q${p} ${near(p, points[i + 1])}`;
          })
          .join("");
      };

      export default {
        mounted() {
          this.listening = new AbortController();
          const { signal } = this.listening;
          const on = (target, type, fn, options) =>
            target.addEventListener(type, fn.bind(this), { signal, ...options });
          on(this.el, "click", this.click);
          on(this.el, "keydown", this.key);
          on(this.el, "focusin", this.focused);
          on(this.el, "focusout", this.blurred);
          on(this.el, "pointerover", this.over);
          on(this.el, "pointerout", this.out);
          on(this.el, "pointerdown", this.press);
          on(this.el, "moja:show", (e) => this.show(e.detail));
          on(this.el, "click", (e) => {
            // Safari gives a pressed button no focus, and the menu gives it back to who had it.
            e.target.closest("[popovertarget]")?.focus({ preventScroll: true });
          }, { capture: true });
          on(this.el, "beforetoggle", (e) => {
            // The browser shows it next; the frame comes after that and before it is painted.
            if (e.newState === "open" && e.target.dataset.popup) requestAnimationFrame(() => this.menu(e.target));
          }, { capture: true });
          on(this.el, "contextmenu", (e) => (this.pressed?.touch || this.held()) && e.preventDefault());
          on(this.el, "touchmove", (e) => this.held() && e.preventDefault(), { passive: false });
          on(window, "pointermove", this.drag);
          on(window, "pointerup", this.release);
          on(window, "pointercancel", (e) => {
            this.unpress();
            if (this.held() && this.move.pointer === e.pointerId) this.cancel();
          });
          on(window, "keydown", this.escape, { capture: true });
          on(window, "click", this.swallow, { capture: true });
          on(window, "scroll", this.scrolled, { capture: true, passive: true });
          on(window, "resize", () => {
            this.labels();
            this.anchor();
          });
          this.read();
          this.start();
        },

        beforeUpdate() {
          const box = this.scroller();
          if (box) this.view = { ...this.time(), at: Math.abs(box.scrollLeft), width: this.width() };
          this.shown = !!box;
        },

        updated() {
          const { open } = this.el.dataset;
          const now = this.time();
          const { view } = this;
          if (!this.shown) this.start();
          else if (this.scroller() && (view.from !== now.from || view.day !== now.day)) {
            // Another scale or another first day: nothing glides, and the same days stay in view.
            this.el.toggleAttribute("data-still", true);
            const half = view.day === now.day ? 0 : view.width / 2;
            const day = view.from + (view.at + half) / view.day;
            this.scrollTo((day - now.from) * now.day - half);
            requestAnimationFrame(() =>
              requestAnimationFrame(() => this.el.removeAttribute("data-still")),
            );
          }
          if (open !== this.open) this.read();
          this.fold();
          if (this.move) this.regain();
          this.anchor();
        },

        disconnected() {
          this.unpress();
          if (this.move) this.cancel();
        },

        destroyed() {
          this.listening.abort();
          this.ack?.disconnect();
          clearTimeout(this.pressed?.timer);
          clearTimeout(this.wait);
          cancelAnimationFrame(this.raf);
        },

        // -- What is on the page ------------------------------------------------

        scroller() {
          return this.el.querySelector("[data-gantt-scroll]");
        },

        rows() {
          return [...this.el.querySelectorAll("[data-gantt-row]")];
        },

        find(id) {
          return [...this.el.querySelectorAll("[data-gantt-bar]")].find((el) => el.dataset.ganttBar === id);
        },

        time() {
          const { from, day, total } = this.el.dataset;
          return { from: Date.parse(from) / DAY, day: Number(day), total: Number(total) };
        },

        rtl() {
          return getComputedStyle(this.el).direction === "rtl" ? -1 : 1;
        },

        push(name, payload) {
          const ops = JSON.parse(this.el.dataset[name] || "[]").map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...args.value, id: this.el.id, ...payload } }]
              : [op, args],
          );
          if (ops.length) this.liveSocket.execJS(this.el, JSON.stringify(ops));
        },

        // -- Rows ---------------------------------------------------------------

        // The closed rows, as the server has them.
        read() {
          this.open = this.el.dataset.open;
          this.closed = new Set(
            this.rows()
              .filter((row) => row.getAttribute("aria-expanded") === "false")
              .map((row) => row.dataset.ganttRow),
          );
        },

        // Shows the rows as they were left, and which one the Tab key goes to.
        fold() {
          const rows = this.rows();
          let cut = Infinity;
          for (const row of rows) {
            const level = Number(row.getAttribute("aria-level") || 1);
            const closed = this.closed.has(row.dataset.ganttRow);
            row.hidden = level > cut;
            if (!row.hidden) cut = closed ? level : Infinity;
            if (row.hasAttribute("aria-expanded")) row.setAttribute("aria-expanded", String(!closed));
          }
          const shown = rows.filter((row) => !row.hidden);
          const at = shown.find((row) => row.dataset.ganttRow === this.at) || shown[0];
          for (const row of rows) {
            row.tabIndex = row === at ? 0 : -1;
            for (const bar of row.querySelectorAll("[data-gantt-bar][role]")) bar.tabIndex = row === at ? 0 : -1;
          }
          this.wires();
        },

        toggle(row) {
          const id = row.dataset.ganttRow;
          if (!this.closed.delete(id)) this.closed.add(id);
          this.fold();
          const open = this.rows().filter((r) => r.getAttribute("aria-expanded") === "true");
          this.push("onOpen", { open: open.map((r) => r.dataset.ganttRow) });
        },

        click(e) {
          if (e.target.closest("[data-gantt-today]")) return this.show({ date: "today" }, true, true);
          const page = e.target.closest("[data-gantt-page]");
          if (page) return this.page(Number(page.dataset.ganttPage));
          if (e.target.closest("[role=menuitemradio]")) return this.popup?.hidePopover();
          const row = e.target.closest("[data-gantt-row]");
          if (!row) return;
          if (e.target.closest("[data-gantt-toggle]")) return this.toggle(row);
          const control = e.target.closest(CONTROLS);
          if (control && row.contains(control)) return;
          const bar = e.target.closest("[data-gantt-bar]");
          // Assistive technology may send a plain click in place of a key.
          if (bar?.dataset.edit && e.detail === 0) return this.hold(bar);
          if (!bar && e.target.closest("[data-gantt-name]")) this.reveal(row.querySelector("[data-gantt-bar]"));
          this.push("onSelect", { value: bar?.dataset.ganttBar ?? row.dataset.ganttRow });
        },

        key(e) {
          if (this.walk(e) || this.shortcut(e)) return;
          if (e.target.hasAttribute?.("data-gantt-bar")) return this.steer(e);
          const row = e.target;
          if (!row.hasAttribute?.("data-gantt-row") || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return;
          const rows = this.rows().filter((r) => !r.hidden);
          const index = rows.indexOf(row);
          const level = (r) => Number(r?.getAttribute("aria-level") || 1);
          const [next, back] = this.rtl() > 0 ? ["ArrowRight", "ArrowLeft"] : ["ArrowLeft", "ArrowRight"];
          const open = row.getAttribute("aria-expanded");
          let to;
          if (e.key === "ArrowDown") to = rows[index + 1];
          else if (e.key === "ArrowUp") to = rows[index - 1];
          else if (e.key === "Home") to = rows[0];
          else if (e.key === "End") to = rows.at(-1);
          else if (e.key === next && open === "false") this.toggle(row);
          else if (e.key === next && open === "true") to = rows[index + 1];
          else if (e.key === back && open === "true") this.toggle(row);
          else if (e.key === back) to = rows.slice(0, index).findLast((r) => level(r) < level(row));
          else if (e.key === "Enter") {
            this.reveal(row.querySelector("[data-gantt-bar]"));
            this.push("onSelect", { value: row.dataset.ganttRow });
          } else if (e.key !== next) return;
          e.preventDefault();
          if (!to) return;
          to.focus({ preventScroll: true });
          to.scrollIntoView({ block: "nearest", inline: "nearest", container: "nearest" });
        },

        focused(e) {
          const row = e.target.closest("[data-gantt-row]");
          if (e.target.matches("[data-hint]:focus-visible")) return this.tell(e.target, 0);
          if (row && this.at !== row.dataset.ganttRow) {
            this.at = row.dataset.ganttRow;
            this.fold();
          }
          if (e.target.matches("[data-gantt-row]:focus-visible, [data-gantt-bar]:focus-visible"))
            this.tell(e.target.matches("[data-gantt-bar]") ? e.target : row.querySelector("[data-gantt-bar]"), 500);
        },

        blurred() {
          this.hide();
          if (!this.held() || this.move.pointer !== undefined) return;
          setTimeout(() => {
            if (this.held() && this.bar() !== document.activeElement) this.cancel();
          });
        },

        // -- The time that shows ------------------------------------------------

        // How much of the time line shows beside the names.
        width() {
          const box = this.scroller();
          return box.clientWidth - (this.el.querySelector("[data-gantt-names]")?.offsetWidth || 0);
        },

        scrolled(e) {
          this.hide();
          this.anchor();
          if (e.target === this.scroller()) this.labels();
        },

        // A month that is almost out of view loses its name, and a name beside a bar goes to
        // the other side where the edge would cut it and there is room.
        labels() {
          const box = this.scroller();
          if (!box) return;
          const { day } = this.time();
          const first = Math.abs(box.scrollLeft);
          const last = first + this.width();
          const all = [...this.el.querySelectorAll("[data-gantt-part], [data-gantt-beside]")];
          const marks = all.map((label) => {
            const wide = label.offsetWidth;
            if (label.dataset.ganttPart) return ["data-cut", Number(label.dataset.ganttPart) * day - first < wide];
            const bar = label.closest("[data-gantt-bar]");
            const at = this.value(bar, "at");
            const middle = bar.hasAttribute("data-milestone") && (at + 0.5) * day;
            const start = middle || at * day;
            const end = middle || (at + this.value(bar, "days")) * day;
            const room = wide + (middle ? 24 : 16);
            return ["data-flip", wide > 0 && end <= last && end + room > last && start - room >= first];
          });
          all.forEach((label, i) => label.toggleAttribute(...marks[i]));
          this.heading();
        },

        scrollTo(x, smooth) {
          const still = getComputedStyle(this.el).getPropertyValue("--motion").trim() === "0";
          this.scroller()?.scrollTo({
            left: Math.max(0, x) * this.rtl(),
            behavior: smooth && !still ? "smooth" : "instant",
          });
        },

        // -- The bar over the chart ---------------------------------------------

        // The months that show from here, by the days that are not cut off.
        months(first) {
          const { from, day, total } = this.time();
          const text = JSON.parse(this.el.dataset.text);
          // As a list there is no time line, and all of it is there.
          const list = !this.el.querySelector("[data-gantt-body] > [aria-hidden]")?.offsetWidth;
          const start = list ? 0 : Math.ceil(first / day - 0.01);
          const end = list ? total - 1 : Math.min(total, Math.floor((first + this.width()) / day + 0.01)) - 1;
          const [a, b] = [start, Math.max(start, end)].map((at) => new Date((from + at) * DAY));
          const month = (date) => text.long_months[date.getUTCMonth()];
          const full = (date) => text.month.replace("{month}", month(date)).replace("{year}", date.getUTCFullYear());
          if (full(a) === full(b)) return full(b);
          const short = a.getUTCFullYear() === b.getUTCFullYear() ? month(a) : full(a);
          return text.between.replace("{from}", short).replace("{to}", full(b));
        },

        heading() {
          const title = document.getElementById(`${this.el.id}-title`);
          if (!title) return;
          const box = this.scroller();
          const at = Math.abs(box.scrollLeft);
          const text = this.months(at);
          if (title.textContent !== text) title.textContent = text;
          for (const button of this.el.querySelectorAll("[data-gantt-page]")) {
            const edge = Number(button.dataset.ganttPage) < 0 ? at < 1 : at > box.scrollWidth - box.clientWidth - 1;
            if (edge) button.setAttribute("aria-disabled", "true");
            else button.removeAttribute("aria-disabled");
          }
        },

        // One screen of whole days on or back. A second press counts from where the first goes.
        page(by) {
          const box = this.scroller();
          const { day } = this.time();
          const now = performance.now();
          const at = this.goal?.until > now ? this.goal.x : Math.abs(box.scrollLeft);
          const step = Math.max(1, Math.floor(this.width() / day)) * day;
          const x = clamp(at + by * step, 0, box.scrollWidth - box.clientWidth);
          this.goal = { x, until: now + 600 };
          this.scrollTo(x, true);
          this.announce(x);
        },

        // Only what a button did is read out, not every step of a scroll.
        announce(x) {
          const box = this.scroller();
          const status = document.getElementById(`${this.el.id}-shown`);
          if (status) status.textContent = this.months(clamp(x, 0, box.scrollWidth - box.clientWidth));
        },

        menu(popup) {
          this.popup = popup;
          this.hide();
          if (!popup.matches(":popover-open")) return;
          this.anchor();
          popup.querySelector("[aria-checked=true]")?.focus({ preventScroll: true });
        },

        // Under its button, above it when there is more room, and never off the screen.
        anchor() {
          const { popup } = this;
          const button = document.getElementById(`${this.el.id}-scale`);
          if (!button || !popup?.matches(":popover-open")) return;
          const at = button.getBoundingClientRect();
          const { clientWidth, clientHeight } = document.documentElement;
          const [width, height] = [popup.offsetWidth, popup.offsetHeight];
          const x = this.rtl() < 0 ? at.right - width : at.left;
          const under = at.bottom + 4;
          const y = under + height > clientHeight - 8 && at.top - 4 - height >= 8 ? at.top - 4 - height : under;
          popup.style.left = `${clamp(x, 8, Math.max(8, clientWidth - width - 8))}px`;
          popup.style.top = `${clamp(y, 8, Math.max(8, clientHeight - height - 8))}px`;
        },

        // The arrows in the menu.
        walk(e) {
          const item = e.target.closest("[role=menuitemradio]");
          if (!item || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return false;
          const items = [...item.parentElement.querySelectorAll("[role=menuitemradio]")];
          const by = { ArrowDown: 1, ArrowUp: -1 }[e.key];
          const to = by ? items.at((items.indexOf(item) + by) % items.length) : { Home: items[0], End: items.at(-1) }[e.key];
          if (e.key === "Tab") this.popup?.hidePopover();
          if (!to) return false;
          e.preventDefault();
          to.focus();
          return true;
        },

        // The key of a scale, unless a person is typing or holds a bar.
        shortcut(e) {
          if (this.el.dataset.shortcuts === undefined || this.move) return false;
          if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey || e.repeat) return false;
          if (e.target.closest("input:not([type=checkbox]), select, textarea, [contenteditable]")) return false;
          const other = e.target.closest("[role=dialog], dialog");
          if (other && this.el.contains(other)) return false;
          const item = [...this.el.querySelectorAll("[data-key]")].find((el) => el.dataset.key === e.key.toLowerCase());
          if (!item) return false;
          e.preventDefault();
          if (item.getAttribute("aria-checked") !== "true") item.click();
          return true;
        },

        start() {
          const at = this.el.dataset.scrollTo;
          if (this.scroller() && at !== undefined) this.show({ date: at }, false);
          this.fold();
        },

        // `moja:show`: goes to a date ("today" or ISO) or to the bar of a task.
        show({ date, value } = {}, smooth = true, say = false) {
          if (value !== undefined) return this.reveal(this.find(String(value)));
          const { from, day } = this.time();
          const at = date === "today" ? Number(this.el.dataset.today ?? 0) : Date.parse(date) / DAY - from;
          const x = at * day - this.width() / 4;
          this.scrollTo(x, smooth);
          if (say) this.announce(x);
        },

        // Scrolls sideways until the start of a bar shows.
        reveal(bar, smooth = true) {
          const box = this.scroller();
          if (!bar || !bar.offsetWidth) return;
          const { day } = this.time();
          const [at, days] = [this.value(bar, "at"), this.value(bar, "days")];
          const [first, width] = [Math.abs(box.scrollLeft), this.width()];
          if (at * day < first || Math.min((at + days) * day, at * day + width / 2) > first + width)
            this.scrollTo(at * day - width / 4, smooth);
        },

        // -- The tooltip --------------------------------------------------------

        over(e) {
          if (e.pointerType === "touch") return;
          if (e.target.closest("[data-gantt-tip]")) return clearTimeout(this.wait);
          const bar = e.target.closest("[data-gantt-bar], [data-hint]");
          if (bar) this.tell(bar, bar.dataset.hint ? 600 : 200);
        },

        out(e) {
          if (!e.target.closest("[data-gantt-bar], [data-gantt-tip], [data-hint]")) return;
          clearTimeout(this.wait);
          this.wait = setTimeout(() => this.hide(), 150);
        },

        tell(bar, delay) {
          clearTimeout(this.wait);
          if (this.move) return;
          this.wait = setTimeout(() => {
            const { hint, tip: id } = bar?.dataset ?? {};
            const tip = document.getElementById(hint ? `${this.el.id}-hint` : id);
            if (hint && tip && tip.textContent !== hint) tip.textContent = hint;
            if (!hint && tip === this.tip && tip?.matches(":popover-open")) return;
            this.hide();
            if (!tip || !bar.isConnected || !bar.offsetWidth || this.move) return;
            this.tip = tip;
            this.beside(tip, bar, true);
          }, delay);
        },

        hide() {
          clearTimeout(this.wait);
          if (this.tip?.matches(":popover-open")) this.tip.hidePopover();
          this.tip = null;
        },

        // Puts something under or over the part of a bar that shows.
        beside(tip, bar, below) {
          if (!tip.matches(":popover-open")) tip.showPopover();
          const box = bar.getBoundingClientRect();
          const view = (bar.dataset.hint ? document.documentElement : this.scroller()).getBoundingClientRect();
          const names = bar.dataset.hint ? 0 : this.scroller().clientWidth - this.width();
          const [start, end] = this.rtl() > 0 ? [view.left + names, view.right] : [view.left, view.right - names];
          const middle = (clamp(box.left, start, end) + clamp(box.right, start, end)) / 2;
          const { offsetWidth: width, offsetHeight: height } = tip;
          const under = box.bottom + 6;
          const above = box.top - height - 6;
          const y = below ? (under + height > innerHeight - 8 ? above : under) : above < 8 ? under : above;
          tip.style.left = `${clamp(middle - width / 2, 8, Math.max(8, innerWidth - width - 8))}px`;
          tip.style.top = `${Math.max(8, y)}px`;
        },

        // -- The lines between tasks --------------------------------------------

        value(bar, name) {
          const { now, key } = this.move || {};
          return now && key === bar.dataset.ganttBar ? now[name] : Number(bar.dataset[name]);
        },

        wires() {
          const { day } = this.time();
          for (const line of this.el.querySelectorAll("[data-gantt-link]")) {
            const [a, b] = [line.dataset.from, line.dataset.to].map((id) => this.find(id));
            const rows = [a, b].map((bar) => bar?.closest("[data-gantt-row]"));
            const gone = rows.some((row) => !row || row.hidden);
            line.style.display = gone ? "none" : "";
            if (gone) continue;
            const y = [a, b].map((bar, i) => rows[i].offsetTop + Number(bar.dataset.y));
            const edge = (bar, end) => {
              const at = this.value(bar, "at");
              if (bar.hasAttribute("data-milestone")) return (at + 0.5) * day + (end ? 9 : -9);
              return at * day + (end ? Math.max(this.value(bar, "days") * day, 6) : 0);
            };
            const x = edge(b, false);
            const [path, head] = line.children;
            path.setAttribute("d", route(edge(a, true), y[0], x, y[1], Number(b.dataset.lane)));
            head.setAttribute("d", `M${x - 1},${y[1]}l-6,-3.5v7z`);
            const early = this.value(b, "at") < this.value(a, "at") + this.value(a, "days");
            line.toggleAttribute("data-conflict", early);
          }
          this.labels();
        },

        // -- Taking hold of a bar -----------------------------------------------

        // Being moved now, and not only waiting for the server.
        held() {
          return !!this.move && !this.move.waiting;
        },

        bar() {
          return this.move && this.find(this.move.key);
        },

        press(e) {
          this.hide();
          if (this.move || e.button !== 0 || !e.isPrimary) return;
          const bar = e.target.closest("[data-gantt-bar]");
          if (!bar?.dataset.edit) return;
          const what = e.target.closest("[data-grip]")?.dataset.grip || "move";
          if (what === "move" && !bar.dataset.edit.includes("move")) return;
          const pressed = { key: bar.dataset.ganttBar, what, id: e.pointerId, x: e.clientX, y: e.clientY };
          this.pressed = pressed;
          if (e.pointerType === "touch" && what === "move") {
            pressed.touch = true;
            pressed.timer = setTimeout(() => this.lift(pressed), HOLD);
          }
        },

        unpress() {
          clearTimeout(this.pressed?.timer);
          this.pressed = null;
        },

        drag(e) {
          const p = this.pressed;
          if (p?.id === e.pointerId) {
            const far = Math.hypot(e.clientX - p.x, e.clientY - p.y);
            if (p.touch) {
              if (far > SLOP * 2) this.unpress();
            } else if (far > SLOP) this.lift(p);
          }
          if (this.held() && this.move.pointer === e.pointerId) {
            this.move.x = e.clientX;
            this.pull();
          }
        },

        lift(p) {
          this.unpress();
          const bar = this.find(p.key);
          if (!bar) return;
          getSelection()?.removeAllRanges();
          this.begin(bar, p.what, p.id);
          Object.assign(this.move, { x: p.x, x0: p.x, scroll: this.scroller().scrollLeft });
          this.paint();
          this.frame();
        },

        release(e) {
          this.unpress();
          if (!this.held() || this.move.pointer !== e.pointerId) return;
          // The click that follows belongs to the drag.
          this.dragged = true;
          setTimeout(() => (this.dragged = false));
          // The place where it is let go counts, not that of the last move.
          this.move.x = e.clientX;
          this.pull();
          this.drop();
        },

        swallow(e) {
          if (!this.dragged) return;
          e.preventDefault();
          e.stopPropagation();
        },

        // How far the pointer went, also by scrolling, in days or in percent.
        pull() {
          const { x, x0, scroll, what } = this.move;
          const px = (x - x0 + this.scroller().scrollLeft - scroll) * this.rtl();
          const { day } = this.time();
          const snap = Number(this.el.dataset.snap);
          const by =
            what === "progress"
              ? (px / (this.move.from.days * day)) * 100
              : Math.round(px / day / snap) * snap;
          if (by !== this.move.by) this.shift(by);
        },

        // Near an edge the time line scrolls under the held bar.
        frame() {
          cancelAnimationFrame(this.raf);
          if (!this.held() || this.move.pointer === undefined) return;
          const box = this.scroller();
          const { left, right } = box.getBoundingClientRect();
          const names = box.clientWidth - this.width();
          const [start, end] = this.rtl() > 0 ? [left + names, right] : [left, right - names];
          const { x } = this.move;
          const push = x < start + EDGE ? x - start - EDGE : x > end - EDGE ? x - end + EDGE : 0;
          if (push && this.move.what !== "progress" && this.move.by !== 0) {
            box.scrollBy({ left: clamp(push / 4, -12, 12), behavior: "instant" });
            this.pull();
          }
          this.raf = requestAnimationFrame(() => this.frame());
        },

        // -- Keys on a bar ------------------------------------------------------

        escape(e) {
          if (e.key !== "Escape") return;
          if (this.held()) {
            // Only the move ends, not the dialog around it.
            e.preventDefault();
            e.stopImmediatePropagation();
            this.cancel();
          } else this.hide();
        },

        hold(bar) {
          if (this.held()) {
            if (this.bar() === bar) this.drop();
          } else if (!this.move && bar.dataset.edit) {
            bar.focus({ preventScroll: true });
            this.hide();
            this.reveal(bar, false);
            this.begin(bar, "move");
            this.paint();
            this.say("lifted");
          }
        },

        steer(e) {
          if (e.ctrlKey || e.metaKey) return;
          if (e.key === " " || e.key === "Enter") {
            e.preventDefault();
            if (!e.repeat) this.hold(e.target);
            return;
          }
          if (!this.held() || this.move.pointer !== undefined) return;
          const side = { ArrowRight: this.rtl(), ArrowLeft: -this.rtl() }[e.key];
          const up = { ArrowUp: 5, ArrowDown: -5 }[e.key];
          if (!side && !up) return;
          e.preventDefault();
          const what = up ? "progress" : e.shiftKey ? "end" : e.altKey ? "start" : "move";
          const { edit } = e.target.dataset;
          if (!edit.includes(up ? "progress" : what === "move" ? "move" : "resize")) return;
          // Each kind of change goes on from the one before it.
          if (this.move.what !== what) Object.assign(this.move, { what, base: this.move.now, by: 0 });
          this.shift(this.move.by + (up || side * Number(this.el.dataset.snap)));
          this.reveal(e.target, false);
          this.paint();
          this.say("moved");
        },

        // -- A move -------------------------------------------------------------

        begin(bar, what, pointer) {
          const from = drawn(bar);
          this.move = { key: bar.dataset.ganttBar, what, pointer, by: 0, from, base: from, now: from };
          this.move.origin = this.time().from;
          this.el.toggleAttribute("data-moving", true);
        },

        shift(by) {
          const { what, base } = this.move;
          const { total } = this.time();
          const end = base.at + base.days;
          let { at, days, progress } = base;
          if (what === "move") at = clamp(at + by, Math.min(0, base.at), Math.max(total - days, base.at));
          if (what === "end") days = clamp(days + by, 1, Math.max(total - at, days));
          if (what === "start") {
            at = clamp(at + by, Math.min(0, base.at), end - 1);
            days = end - at;
          }
          if (what === "progress") progress = clamp(Math.round((progress + by) / 5) * 5, 0, 100);
          // A key that did nothing at the edge is not counted.
          if (this.move.pointer === undefined && at === this.move.now.at && days === this.move.now.days && progress === this.move.now.progress) return;
          Object.assign(this.move, { by, now: { at, days, progress } });
          this.paint();
        },

        // The bar as it is held, over what the server drew.
        paint() {
          const bar = this.bar();
          if (!bar) return;
          this.draw(bar, this.move.now);
          bar.toggleAttribute("data-held", !this.move.waiting);
          this.wires();
          const label = document.getElementById(`${this.el.id}-dates`);
          if (this.move.waiting) return label.matches(":popover-open") && label.hidePopover();
          label.textContent = this.words();
          this.beside(label, bar, false);
        },

        draw(bar, { at, days, progress }) {
          bar.style.setProperty("--at", at);
          bar.style.setProperty("--days", days);
          bar.style.setProperty("--progress", `${progress}%`);
        },

        moved() {
          const { from, now } = this.move;
          return from.at !== now.at || from.days !== now.days || from.progress !== now.progress;
        },

        dates() {
          const { now } = this.move;
          const { from } = this.time();
          const iso = (day) => new Date((from + day) * DAY).toISOString().slice(0, 10);
          return { start: iso(now.at), end: iso(now.at + now.days - 1) };
        },

        // After a patch: the same bar, moved as far as before from where it is now.
        regain() {
          const bar = this.bar();
          if (!bar?.dataset.edit) return this.abandon();
          if (this.move.waiting) return this.paint();
          const { origin, base, now } = this.move;
          const from = drawn(bar);
          const gone = origin - this.time().from;
          const there = (part) => ({ ...part, at: part.at + gone });
          const same = JSON.stringify(there(this.move.from)) === JSON.stringify(from);
          Object.assign(this.move, {
            from,
            origin: this.time().from,
            base: same ? there(base) : from,
            now: there(now),
          });
          if (!same) this.shift(this.move.by);
          this.paint();
        },

        drop() {
          const { move } = this;
          if (!this.moved()) return this.cancel("same");
          const bar = this.bar();
          const asked = { ...this.dates(), progress: move.now.progress };
          move.asked = asked;
          move.waiting = true;
          this.paint();
          const { from, now } = move;
          const change =
            from.at === now.at && from.days === now.days
              ? "progress"
              : from.days === now.days
                ? "move"
                : from.at === now.at
                  ? "end"
                  : "start";
          this.push("onChange", {
            value: move.key,
            change,
            ...asked,
            progress: bar.hasAttribute("data-progress") || from.progress !== now.progress ? now.progress : null,
          });
          const sent = "data-phx-ref-src";
          if (!this.el.hasAttribute(sent)) return requestAnimationFrame(() => this.settle());
          // LiveView takes the mark off once the answer is on the page.
          this.ack = new MutationObserver(() => {
            if (!this.el.hasAttribute(sent)) this.settle();
          });
          this.ack.observe(this.el, { attributeFilter: [sent] });
        },

        // The server has answered: the bar shows what it says, whatever it is.
        settle() {
          if (!this.move?.waiting) return;
          this.ack?.disconnect();
          const bar = this.bar();
          if (!bar) return this.abandon();
          const { start, end, progress } = this.move.asked;
          const { start: s, end: e, progress: p } = bar.dataset;
          this.say(s === start && e === end && Number(p || 0) === progress ? "saved" : "refused");
          this.leave();
        },

        cancel(why = "canceled") {
          this.ack?.disconnect();
          this.say(why);
          this.leave();
        },

        leave() {
          const bar = this.bar();
          this.move = null;
          this.done(bar);
          if (bar) this.draw(bar, drawn(bar));
          this.wires();
        },

        abandon() {
          this.say("gone");
          this.move = null;
          this.done();
          this.wires();
        },

        done(bar) {
          bar?.removeAttribute("data-held");
          this.el.removeAttribute("data-moving");
          const label = document.getElementById(`${this.el.id}-dates`);
          if (label?.matches(":popover-open")) label.hidePopover();
        },

        // -- Words --------------------------------------------------------------

        words() {
          const text = JSON.parse(this.el.dataset.text);
          if (this.move.what === "progress") return text.progress.replace("{n}", this.move.now.progress);
          const { start, end } = this.dates();
          const write = (iso) => {
            const [year, month, day] = iso.split("-").map(Number);
            const parts = { year, month: text.months[month - 1], day };
            return text.date.replace(/\{(\w+)\}/g, (_, part) => parts[part]);
          };
          if (start === end) return write(start);
          return text.between.replace("{from}", write(start)).replace("{to}", write(end));
        },

        say(what) {
          const status = document.getElementById(`${this.el.id}-status`);
          const parts = { label: this.bar()?.dataset.label ?? this.move.key, change: this.words() };
          const text = JSON.parse(this.el.dataset.text)[what];
          status.textContent = text.replace(/\{(\w+)\}/g, (_, part) => parts[part]);
        },
      };
    </script>
    """
  end

  # --- The bar ----------------------------------------------------------------

  defp nav_bar(assigns) do
    assigns =
      assign(assigns,
        control: @control,
        square: @square,
        controls_class: @controls,
        popup: @popup
      )

    ~H"""
    <div
      data-slot="gantt-controls"
      class="flex shrink-0 flex-wrap items-center gap-x-2 gap-y-1 border-b px-2 py-2 text-xs"
    >
      <div
        :if={@controls}
        class="flex min-w-0 flex-wrap items-center gap-1 max-sm:contents"
      >
        <.button
          variant="ghost"
          size="sm"
          id={"#{@id}-today"}
          class={[@control, @list && "@max-lg:hidden"]}
          disabled={!@today}
          data-gantt-today
        >
          {dgettext("moja_ui", "Today")}
        </.button>
        <button
          :if={@scales != []}
          type="button"
          data-slot="button"
          id={"#{@id}-scale"}
          class={
            cn([
              button_variants(variant: "ghost", size: "sm"),
              @control,
              "gap-1",
              @list && "@max-lg:hidden"
            ])
          }
          popovertarget={"#{@id}-scales"}
          aria-haspopup="menu"
        >
          <span class="sr-only">{dgettext("moja_ui", "Scale")}:</span>
          {scale_name(@scale)}
          <.icon name="chevron-down" class="size-4 opacity-60" />
        </button>
        <div
          :if={@scales != []}
          id={"#{@id}-scales"}
          popover
          data-popup="start"
          role="menu"
          aria-labelledby={"#{@id}-scales-title"}
          class={[@popup, "min-w-44 p-1"]}
        >
          <p id={"#{@id}-scales-title"} role="presentation" class="px-2 py-1.5 text-muted-foreground">
            {dgettext("moja_ui", "Select view")}
          </p>
          <button
            :for={scale <- @scales}
            type="button"
            role="menuitemradio"
            id={"#{@id}-scale-#{scale}"}
            tabindex="-1"
            aria-checked={to_string(scale == @scale)}
            aria-keyshortcuts={@shortcuts && scale_key(scale)}
            data-key={@shortcuts && String.downcase(scale_key(scale))}
            class="flex h-7 w-full cursor-default items-center gap-4 rounded-sm px-2 text-start text-sm outline-hidden select-none hover:bg-accent hover:text-accent-foreground focus:bg-accent focus:text-accent-foreground aria-checked:font-medium pointer-coarse:h-9"
            phx-click={@choose}
            value={scale}
          >
            {scale_name(scale)}
            <kbd
              :if={@shortcuts}
              aria-hidden="true"
              class="ms-auto inline-flex size-5 items-center justify-center rounded-xs border bg-card font-sans text-xs font-normal text-muted-foreground"
            >
              {scale_key(scale)}
            </kbd>
          </button>
        </div>
        <div class={["flex items-center", @list && "@max-lg:hidden"]}>
          <.button
            :for={
              {name, by, icon, label} <- [
                {"previous", -1, "chevron-left", dgettext("moja_ui", "Previous")},
                {"next", 1, "chevron-right", dgettext("moja_ui", "Next")}
              ]
            }
            variant="ghost"
            size="icon-sm"
            id={"#{@id}-#{name}"}
            class={[@square, "aria-disabled:opacity-50"]}
            label={label}
            data-gantt-page={by}
            data-hint={label}
          >
            <.icon name={icon} class="rtl:-scale-x-100" />
          </.button>
        </div>
        <p
          id={"#{@id}-title"}
          data-slot="gantt-title"
          phx-update="ignore"
          class={["ms-3 py-1 text-sm font-semibold", @list && "@max-lg:ms-2"]}
        >
          {@title}
        </p>
        <p id={"#{@id}-shown"} role="status" phx-update="ignore" class="sr-only"></p>
      </div>
      <div :if={@actions != []} class="ms-auto flex flex-wrap items-center gap-2">
        <span class={["flex flex-wrap items-center gap-2", @controls_class]}>
          {render_slot(@actions)}
        </span>
      </div>
      <div
        :if={@controls}
        id={"#{@id}-hint"}
        popover="manual"
        phx-update="ignore"
        aria-hidden="true"
        class="fixed inset-auto m-0 max-w-72 rounded-md border-0 bg-foreground px-3 py-1.5 text-xs text-background open:animate-enter"
      >
      </div>
    </div>
    """
  end

  # The key of a scale is the letter it has in English, in every language: a letter that
  # changes with the language would not be free in all of them.
  defp scale_key("day"), do: "D"
  defp scale_key("week"), do: "W"
  defp scale_key("month"), do: "M"
  defp scale_key("quarter"), do: "Q"

  # --- A row ------------------------------------------------------------------

  attr :row, :map, required: true
  attr :root, :string, required: true
  attr :range, :any, required: true
  attr :look, :map, required: true
  attr :first, :boolean, required: true
  attr :chosen, :boolean, required: true
  attr :cols, :list, required: true
  attr :name, :list, required: true
  attr :bar, :list, required: true
  attr :tooltip_content, :list, required: true

  defp task_row(assigns) do
    assigns =
      assign(assigns,
        item: row_item(assigns.row),
        notes: assigns.row.bars |> Enum.flat_map(& &1.notes) |> Enum.uniq()
      )

    ~H"""
    <div
      id={part_id(@root, "row", @row.id)}
      role="row"
      tabindex={if @first, do: "0", else: "-1"}
      data-gantt-row={@row.id}
      aria-level={@look.tree && @row.level}
      aria-posinset={@look.tree && @row.position}
      aria-setsize={@look.tree && @row.count}
      aria-expanded={@row.branch && to_string(@row.open)}
      aria-selected={@look.selects && to_string(@chosen)}
      hidden={@row.hidden}
      style={"--row:#{@row.height}px"}
      class={[
        "group/row relative flex h-(--row) outline-hidden hover:bg-foreground/3 [&[hidden]]:hidden",
        @look.selects && "cursor-pointer",
        @look.list && "@max-lg:h-auto @max-lg:min-h-12"
      ]}
    >
      <div
        data-gantt-names
        class={[
          "sticky start-0 z-20 flex w-(--gantt-names) shrink-0 items-center border-e border-b bg-(--gantt-surface) group-last/row:border-b-0",
          "group-hover/row:bg-[color-mix(in_oklab,var(--foreground)_3%,var(--gantt-surface))] group-aria-selected/row:bg-accent",
          "group-focus-visible/row:outline-2 group-focus-visible/row:-outline-offset-2 group-focus-visible/row:outline-ring",
          @look.list &&
            "@max-lg:w-full @max-lg:flex-wrap @max-lg:content-center @max-lg:border-e-0 @max-lg:py-2"
        ]}
      >
        <div
          role="rowheader"
          data-gantt-name
          style={"--level:#{@row.level - 1}"}
          class={[
            "flex min-w-0 flex-1 items-center gap-1.5 pe-2",
            "ps-[calc(--spacing(3)+var(--level)*--spacing(4))] @max-lg:ps-[calc(--spacing(2)+var(--level)*--spacing(2))]",
            @look.list && "@max-lg:basis-full"
          ]}
        >
          <span
            :if={@row.branch}
            data-gantt-toggle
            aria-hidden="true"
            class="-ms-1.5 flex size-6 shrink-0 cursor-pointer items-center justify-center rounded-sm text-muted-foreground hover:text-foreground"
          >
            <.icon
              name="chevron-right"
              class="transition-transform duration-(--motion-fast) group-aria-expanded/row:rotate-90 rtl:-scale-x-100 rtl:group-aria-expanded/row:-rotate-90"
            />
          </span>
          <span :if={@look.tree and !@row.branch} aria-hidden="true" class="-ms-1.5 w-6 shrink-0" />
          <span class={["min-w-0 flex-1 truncate", @row.branch && "font-medium"]} title={@row.label}>
            {if @name != [], do: render_slot(@name, @item), else: @row.label}
          </span>
          <span :if={@notes != []} title={words(@notes)} class="flex shrink-0">
            <.icon
              name="triangle-alert"
              class={
                if Enum.any?(@notes, &(&1.kind == :conflict)),
                  do: "text-destructive",
                  else: "text-warning"
              }
            />
          </span>
        </div>
        <div
          :for={col <- @cols}
          role="gridcell"
          style={"width:#{col[:width] || "6rem"}"}
          class={
            cn([
              "shrink-0 truncate px-2 text-muted-foreground tabular-nums @max-lg:hidden",
              col[:class]
            ])
          }
        >
          {render_slot(col, @item)}
        </div>
        <div
          :if={@look.list}
          role="gridcell"
          style={"--level:#{@row.level - 1};--toggle:#{if @look.tree, do: 1, else: 0}"}
          class="hidden basis-full ps-[calc(--spacing(2)+var(--level)*--spacing(2)+var(--toggle)*--spacing(6))] pe-3 text-xs text-muted-foreground @max-lg:grid @max-lg:gap-1"
        >
          <span :if={@row.bars == []}>{dgettext("moja_ui", "No dates yet")}</span>
          <div :for={bar <- @row.bars} class={["grid gap-1", tone(bar)]}>
            <span>
              <span :if={length(@row.bars) > 1 or bar.label != @row.label} class="text-foreground">
                {bar.label}:
              </span>
              {brief(bar)}
            </span>
            <span
              :if={bar.progress && !bar.milestone}
              aria-hidden="true"
              class="h-1 overflow-hidden rounded-full bg-[color-mix(in_oklab,var(--tone)_22%,var(--gantt-surface))]"
            >
              <span class="block h-full bg-(--tone)" style={"width:#{bar.progress}%"}></span>
            </span>
          </div>
          <span :for={note <- @notes} class={note_class(note)}>{note.text}</span>
        </div>
      </div>
      <div
        role="gridcell"
        class={[
          "relative w-(--span) shrink-0 overflow-x-clip border-b group-last/row:border-b-0",
          @look.list && "@max-lg:hidden"
        ]}
      >
        <span :if={@row.bars == []} class="sr-only">{dgettext("moja_ui", "No dates yet")}</span>
        <.task_bar
          :for={bar <- @row.bars}
          bar={bar}
          alone={length(@row.bars) == 1}
          root={@root}
          range={@range}
          look={@look}
          first={@first}
          slot={@bar}
          tooltip_content={@tooltip_content}
        />
      </div>
    </div>
    """
  end

  attr :bar, :map, required: true
  attr :alone, :boolean, required: true
  attr :root, :string, required: true
  attr :range, :any, required: true
  attr :look, :map, required: true
  attr :first, :boolean, required: true
  attr :slot, :list, required: true
  attr :tooltip_content, :list, required: true

  defp task_bar(assigns) do
    %{bar: bar, look: look, range: range} = assigns
    at = Date.diff(bar.start, range.first)
    days = Date.diff(bar.end, bar.start) + 1
    edits = if bar.summary or bar.locked, do: [], else: look.edits
    edits = if bar.milestone, do: Enum.filter(edits, &(&1 == "move")), else: edits

    assigns =
      assign(assigns,
        at: at,
        days: days,
        drawn:
          Date.compare(bar.end, range.first) != :lt and Date.compare(bar.start, range.last) != :gt,
        edits: edits,
        label: label_place(bar, days * look.day, look, assigns.alone),
        dom: part_id(assigns.root, "bar", bar.id),
        top: bar.lane * look.lane + look.top,
        planned: look.baseline && bar.planned
      )

    ~H"""
    <span class="sr-only">{unless @alone, do: "#{@bar.label}: "}{@bar |> describe() |> Enum.join(", ")}.</span>
    <span
      :if={@planned}
      aria-hidden="true"
      data-gantt-planned
      style={"--at:#{Date.diff(@planned.first, @range.first)};--days:#{days(@planned)};top:#{@top + @look.bar + 3}px"}
      class="absolute start-[calc(var(--at)*var(--day)+1px)] h-[5px] w-[max(calc(var(--days)*var(--day)-2px),5px)] rounded-full bg-muted-foreground/70"
    />
    <div
      :if={@drawn}
      id={@dom}
      data-gantt-bar={@bar.id}
      data-label={@bar.label}
      data-at={@at}
      data-days={@days}
      data-start={Date.to_iso8601(@bar.start)}
      data-end={Date.to_iso8601(@bar.end)}
      data-progress={@bar.progress}
      data-y={@top + div(@look.bar, 2)}
      data-lane={@look.lane}
      data-milestone={@bar.milestone}
      data-summary={@bar.summary}
      data-tip={@look.tooltip && "#{@dom}-tip"}
      data-edit={@edits != [] && Enum.join(@edits, " ")}
      role={@edits != [] && "button"}
      tabindex={@edits != [] && if(@first, do: "0", else: "-1")}
      aria-label={@edits != [] && dgettext("moja_ui", "Change %{label}", label: @bar.label)}
      aria-describedby={@edits != [] && "#{@root}-help"}
      style={"--at:#{@at};--days:#{@days};--progress:#{@bar.progress || 0}%;top:#{@top}px;height:#{@look.bar}px"}
      class={[
        "group/bar absolute start-[calc(var(--at)*var(--day))] z-10 w-[max(calc(var(--days)*var(--day)),6px)]",
        "transition-[inset-inline-start,width] duration-(--motion-base) ease-enter group-data-still/gantt:transition-none data-held:z-20 data-held:transition-none",
        @look.radius,
        "move" in @edits &&
          "cursor-grab select-none [-webkit-touch-callout:none] data-held:cursor-grabbing",
        tone(@bar)
      ]}
    >
      <span
        :if={@bar.milestone}
        class={[
          "absolute start-1/2 top-1/2 size-3.5 -translate-x-1/2 -translate-y-1/2 rotate-45 rtl:translate-x-1/2",
          "group-data-held/bar:shadow-md",
          if(@bar.tentative,
            do: "border-2 border-dashed border-(--tone) bg-(--gantt-surface)",
            else: "bg-(--tone)"
          )
        ]}
      />
      <span
        :if={@bar.summary}
        class="absolute inset-x-0 top-1/2 h-2.5 -translate-y-1/2 bg-[color-mix(in_oklab,var(--foreground)_45%,var(--gantt-surface))] [clip-path:polygon(0_0,100%_0,100%_100%,calc(100%-5px)_55%,5px_55%,0_100%)]"
      >
        <span class="block h-full w-(--progress) bg-foreground" />
      </span>
      <span
        :if={!@bar.milestone and !@bar.summary}
        class={[
          "absolute inset-x-px inset-y-0 overflow-hidden group-data-held/bar:shadow-md",
          @look.radius,
          body_class(@look.variant, @bar.tentative)
        ]}
      >
        <span
          :if={@bar.progress || "progress" in @edits}
          class={[
            "absolute inset-y-0 start-0 w-(--progress)",
            fill_class(@look.variant, @bar.tentative)
          ]}
        />
      </span>
      <span
        :if={@label == :inside}
        class="absolute inset-x-px inset-y-0 flex items-center overflow-hidden px-2 text-xs font-medium"
      >
        <span class="min-w-0 truncate">
          {if @slot != [], do: render_slot(@slot, item(@bar)), else: @bar.label}
        </span>
      </span>
      <span
        :if={@label == :beside}
        data-gantt-beside
        class={[
          "pointer-events-none absolute top-1/2 -translate-y-1/2 text-xs whitespace-nowrap data-flip:start-auto data-flip:ms-0",
          if(@bar.milestone,
            do: "start-1/2 ms-6 data-flip:end-1/2 data-flip:me-6",
            else: "start-full ms-4 data-flip:end-full data-flip:me-4"
          )
        ]}
      >
        {if @slot != [], do: render_slot(@slot, item(@bar)), else: @bar.label}
      </span>
      <span
        :for={grip <- if("resize" in @edits, do: ~w(start end), else: [])}
        data-grip={grip}
        class={[
          "absolute inset-y-0 z-10 w-2 cursor-ew-resize touch-none pointer-coarse:w-5",
          "after:absolute after:inset-y-1 after:w-1 after:rounded-full after:bg-(--tone) after:opacity-0 after:transition-opacity group-hover/bar:after:opacity-100 group-focus-visible/bar:after:opacity-100 group-data-held/bar:after:opacity-100 pointer-coarse:after:opacity-100",
          if(grip == "start",
            do:
              "-start-1 after:start-0 pointer-coarse:-start-4 pointer-coarse:after:start-auto pointer-coarse:after:end-1",
            else:
              "-end-1 after:end-0 pointer-coarse:-end-4 pointer-coarse:after:end-auto pointer-coarse:after:start-1"
          )
        ]}
      />
      <span
        :if={"progress" in @edits}
        data-grip="progress"
        class="absolute -bottom-1.5 start-(--progress) z-10 flex h-3 w-4 -translate-x-1/2 cursor-ew-resize touch-none items-end justify-center opacity-0 transition-opacity group-hover/bar:opacity-100 group-focus-visible/bar:opacity-100 group-data-held/bar:opacity-100 pointer-coarse:-bottom-2.5 pointer-coarse:h-5 pointer-coarse:w-6 pointer-coarse:opacity-100 rtl:translate-x-1/2"
      >
        <span class="h-2 w-2.5 bg-foreground [clip-path:polygon(50%_0,100%_100%,0_100%)]" />
      </span>
    </div>
    <div
      :if={@drawn and @look.tooltip}
      id={"#{@dom}-tip"}
      data-gantt-tip
      popover="manual"
      role="tooltip"
      class="fixed inset-auto m-0 w-max max-w-72 cursor-default rounded-md border bg-popover p-3 text-xs text-popover-foreground shadow-md transition-opacity duration-(--motion-fast) ease-enter starting:opacity-0"
    >
      {if @tooltip_content != [],
        do: render_slot(@tooltip_content, item(@bar)),
        else: details(%{bar: @bar})}
    </div>
    """
  end

  defp details(assigns) do
    ~H"""
    <p class="text-sm font-medium">{@bar.label}</p>
    <p class="mt-1 tabular-nums">{between(@bar.start, @bar.end)}</p>
    <p class="mt-1 text-muted-foreground">{@bar |> facts() |> Enum.join(", ")}</p>
    <p :for={note <- @bar.notes} class={["mt-1 font-medium", note_class(note)]}>{note.text}</p>
    """
  end

  attr :link, :map, required: true

  defp wire(assigns) do
    ~H"""
    <g
      data-gantt-link
      data-from={@link.from}
      data-to={@link.to}
      data-conflict={@link.conflict}
      style={@link.hidden && "display:none"}
      class="group/link text-muted-foreground data-conflict:text-destructive"
    >
      <path
        d={@link.path}
        fill="none"
        stroke="currentColor"
        stroke-width="1.5"
        class="group-data-conflict/link:[stroke-dasharray:4_3]"
      />
      <path d={@link.head} fill="currentColor" />
    </g>
    """
  end

  defp tone(%{tone: tone}), do: Map.fetch!(@tones, tone)

  defp note_class(%{kind: :conflict}), do: "text-destructive"
  defp note_class(_note), do: "text-warning"

  # `in srgb`: Firefox draws a repeating gradient of oklch colours in the wrong places.
  @stripes "bg-[repeating-linear-gradient(-45deg_in_srgb,color-mix(in_oklab,var(--tone)_30%,var(--gantt-surface))_0_4px,var(--gantt-surface)_4px_9px)]"

  defp body_class("soft", true), do: "border border-dashed border-(--tone) #{@stripes}"

  defp body_class("soft", false),
    do: "border border-(--tone) bg-[color-mix(in_oklab,var(--tone)_14%,var(--gantt-surface))]"

  defp body_class("solid", true), do: "border border-dashed border-(--tone) #{@stripes}"

  defp body_class("solid", false),
    do: "border border-(--tone) bg-[color-mix(in_oklab,var(--tone)_35%,var(--gantt-surface))]"

  defp fill_class("soft", _tentative),
    do: "bg-[color-mix(in_oklab,var(--tone)_34%,transparent)]"

  defp fill_class("solid", _tentative), do: "bg-(--tone)"

  # Inside when the name has room there. A letter is about 7 pixels wide.
  defp label_place(_bar, _width, %{label: "none"}, _alone), do: nil
  defp label_place(%{summary: true}, _width, _look, _alone), do: nil
  defp label_place(%{milestone: true}, _width, %{label: "inside"}, _alone), do: nil
  defp label_place(%{milestone: true}, _width, _look, _alone), do: :beside
  defp label_place(_bar, _width, _look, false), do: :inside
  defp label_place(_bar, _width, %{label: "inside"}, _alone), do: :inside
  defp label_place(_bar, _width, %{label: "beside"}, _alone), do: :beside

  defp label_place(bar, width, _look, _alone),
    do: if(text_width(bar) <= width, do: :inside, else: :beside)

  defp text_width(bar), do: ceil(String.length(bar.label) * 6.7) + 20

  # --- Tasks ------------------------------------------------------------------

  # The tree as a flat list of rows, each with its bars.
  defp rows(tasks, level \\ 1) do
    count = length(tasks)

    for {task, index} <- Enum.with_index(tasks, 1),
        row <- row(task, level, index, count),
        do: row
  end

  defp row(task, level, position, count) do
    children = get(task, :children) || []
    below = rows(children, level + 1)

    bars =
      cond do
        children != [] -> summary(task, Enum.filter(below, &(&1.level == level + 1)))
        bars = get(task, :bars) -> Enum.map(bars, &bar/1)
        get(task, :start) -> [bar(task)]
        true -> []
      end

    row = %{
      id: id!(task),
      label: to_string(get(task, :label)),
      task: task,
      level: level,
      position: position,
      count: count,
      branch: children != [],
      bars: bars
    }

    [row | below]
  end

  defp bar(task) do
    milestone = get(task, :milestone) == true
    from = date!(get(task, :start), task)
    to = if milestone, do: from, else: date(get(task, :end)) || from
    tone = to_string(get(task, :tone) || "chart-1")

    if Date.compare(to, from) == :lt do
      raise ArgumentError, "gantt: the task #{inspect(id!(task))} ends before it starts"
    end

    unless is_map_key(@tones, tone) do
      raise ArgumentError,
            "gantt: unknown tone #{inspect(tone)}; use one of #{@tones |> Map.keys() |> Enum.join(", ")}"
    end

    progress = get(task, :progress)

    %{
      id: id!(task),
      label: to_string(get(task, :label)),
      task: task,
      start: from,
      end: to,
      progress: progress && progress |> round() |> max(0) |> min(100),
      milestone: milestone,
      summary: false,
      tone: tone,
      tentative: get(task, :tentative) == true,
      locked: get(task, :locked) == true,
      after: Enum.map(List.wrap(get(task, :after)), &to_string/1),
      planned: planned(get(task, :planned))
    }
  end

  # The bar of a task with parts: from the first start to the last end.
  defp summary(task, rows) do
    case Enum.flat_map(rows, & &1.bars) do
      [] ->
        []

      bars ->
        length = fn bar -> Date.diff(bar.end, bar.start) + 1 end
        work = Enum.reject(bars, & &1.milestone)
        all = work |> Enum.map(length) |> Enum.sum()
        done = work |> Enum.map(&(length.(&1) * (&1.progress || 0))) |> Enum.sum()
        plans = bars |> Enum.map(& &1.planned) |> Enum.reject(&is_nil/1)

        [
          %{
            id: id!(task),
            label: to_string(get(task, :label)),
            task: task,
            start: bars |> Enum.map(& &1.start) |> Enum.min(Date),
            end: bars |> Enum.map(& &1.end) |> Enum.max(Date),
            progress: if(Enum.any?(work, & &1.progress), do: round(done / all)),
            milestone: false,
            summary: true,
            tone: to_string(get(task, :tone) || "primary"),
            tentative: false,
            locked: true,
            after: Enum.map(List.wrap(get(task, :after)), &to_string/1),
            planned:
              planned(get(task, :planned)) ||
                (plans != [] &&
                   Date.range(
                     plans |> Enum.map(& &1.first) |> Enum.min(Date),
                     plans |> Enum.map(& &1.last) |> Enum.max(Date)
                   )) || nil
          }
        ]
    end
  end

  # What a task waits for, in words, and what needs a look.
  defp note(rows, marks, today) do
    known = for row <- rows, bar <- row.bars, into: %{}, do: {bar.id, bar}

    for row <- rows do
      bars =
        for bar <- row.bars do
          before = bar.after |> Enum.map(&known[&1]) |> Enum.reject(&is_nil/1)

          bar
          |> Map.put(:before, Enum.map(before, & &1.label))
          |> Map.put(:notes, if(marks, do: notes(bar, before, today), else: []))
        end

      %{row | bars: bars}
    end
  end

  defp notes(bar, before, today) do
    early =
      for other <- before, early?(bar, other) do
        %{
          kind: :conflict,
          text: dgettext("moja_ui", "Starts before %{label} has ended", label: other.label)
        }
      end

    late = if bar.planned, do: Date.diff(bar.end, bar.planned.last), else: 0

    over =
      today != nil and not bar.summary and bar.progress != nil and bar.progress < 100 and
        Date.compare(bar.end, today) == :lt

    early ++
      if late > 0 do
        [
          %{
            kind: :late,
            text:
              dngettext(
                "moja_ui",
                "1 day later than planned",
                "%{count} days later than planned",
                late,
                count: late
              )
          }
        ]
      else
        []
      end ++
      if(over, do: [%{kind: :over, text: dgettext("moja_ui", "Should have ended")}], else: [])
  end

  defp early?(bar, other), do: Date.compare(bar.start, other.end) != :gt

  # Which rows show, and the lanes of the bars that overlap.
  defp lay(rows, open, lane) do
    {rows, _cut} =
      Enum.map_reduce(rows, :infinity, fn row, cut ->
        hidden = row.level > cut
        opened = open == nil or MapSet.member?(open, row.id)

        cut =
          if hidden, do: cut, else: if(row.branch and not opened, do: row.level, else: :infinity)

        {bars, lanes} = lanes(row.bars)

        {Map.merge(row, %{hidden: hidden, open: opened, bars: bars, height: lanes * lane}), cut}
      end)

    rows
  end

  defp lanes(bars) do
    {bars, ends} =
      bars
      |> Enum.sort_by(& &1.start, Date)
      |> Enum.map_reduce([], fn bar, ends ->
        lane = Enum.find_index(ends, &(Date.compare(&1, bar.start) == :lt)) || length(ends)

        ends =
          if lane == length(ends),
            do: ends ++ [bar.end],
            else: List.replace_at(ends, lane, bar.end)

        {Map.put(bar, :lane, lane), ends}
      end)

    {bars, max(length(ends), 1)}
  end

  # What the slots of a row get: a row with several bars spans all of them.
  defp row_item(%{bars: [bar]} = row), do: %{item(bar) | task: row.task, label: row.label}
  defp row_item(%{bars: []} = row), do: item(row)

  defp row_item(%{bars: bars} = row) do
    Map.merge(item(row), %{
      start: bars |> Enum.map(& &1.start) |> Enum.min(Date),
      end: bars |> Enum.map(& &1.end) |> Enum.max(Date),
      notes: bars |> Enum.flat_map(& &1.notes) |> Enum.map(& &1.text)
    })
  end

  # What the slots of a bar get.
  defp item(row_or_bar) do
    row_or_bar
    |> Map.take([:task, :label, :start, :end, :progress, :summary, :milestone, :notes])
    |> Map.update(:notes, [], fn notes -> Enum.map(notes, & &1.text) end)
    |> then(
      &Map.merge(%{start: nil, end: nil, progress: nil, summary: false, milestone: false}, &1)
    )
  end

  # --- Lines ------------------------------------------------------------------

  defp links(rows, range, look) do
    {places, _y} =
      Enum.reduce(rows, {%{}, 0}, fn row, {places, y} ->
        places =
          for bar <- row.bars, into: places do
            {bar.id,
             %{
               bar: bar,
               hidden: row.hidden,
               y: y + bar.lane * look.lane + look.top + div(look.bar, 2)
             }}
          end

        {places, if(row.hidden, do: y, else: y + row.height)}
      end)

    for row <- rows,
        bar <- row.bars,
        id <- bar.after,
        from = places[id],
        to = places[bar.id],
        shows?(from.bar, range) and shows?(bar, range) do
      {_, x1} = edges(from.bar, range, look.day)
      {x2, _} = edges(bar, range, look.day)

      %{
        from: id,
        to: bar.id,
        conflict: early?(bar, from.bar),
        hidden: from.hidden or to.hidden,
        path: route({x1, from.y}, {x2, to.y}, look.lane),
        head: "M#{num(x2 - 1)},#{to.y}l-6,-3.5v7z"
      }
    end
  end

  defp edges(bar, range, day) do
    at = Date.diff(bar.start, range.first)

    if bar.milestone do
      {(at + 0.5) * day - 9, (at + 0.5) * day + 9}
    else
      {at * day, at * day + max((Date.diff(bar.end, bar.start) + 1) * day, 6)}
    end
  end

  # From the end of one bar to the start of another: right, down and right, or, when there is no
  # room between them, back through the line between two rows. The hook has the same.
  defp route({x1, y1}, {x2, y2}, lane) do
    middle =
      cond do
        x2 - x1 >= 9 and y1 == y2 ->
          []

        x2 - x1 >= 9 ->
          x = min(x1 + 8, x2 - 7)
          [{x, y1}, {x, y2}]

        true ->
          y = if y2 > y1, do: y2 - lane / 2, else: y2 + lane / 2
          [{x1 + 8, y1}, {x1 + 8, y}, {x2 - 8, y}, {x2 - 8, y2}]
      end

    points = [{x1, y1}] ++ middle ++ [{x2 - 1, y2}]

    corners =
      points
      |> Enum.chunk_every(3, 1, :discard)
      |> Enum.map(fn [a, b, c] -> "L#{point(near(b, a))}Q#{point(b)} #{point(near(b, c))}" end)

    "M#{point({x1, y1})}#{corners}L#{point({x2 - 1, y2})}"
  end

  # The point where a corner starts to bend, at most 4 pixels before it.
  defp near({ax, ay}, {bx, by}) do
    far = abs(bx - ax) + abs(by - ay)
    r = min(4, far / 2)
    if far == 0, do: {ax, ay}, else: {ax + (bx - ax) * r / far, ay + (by - ay) * r / far}
  end

  defp point({x, y}), do: "#{num(x)},#{num(y)}"

  defp num(n), do: if(n == trunc(n), do: trunc(n), else: n)

  # --- Time -------------------------------------------------------------------

  # The days that show. Around the tasks there is some room, and whole weeks, months or quarters.
  defp range([], assigns, _look) do
    day = date(assigns.from) || Date.utc_today()
    Date.range(day, day)
  end

  defp range(rows, assigns, look) do
    bars = Enum.flat_map(rows, & &1.bars)

    plans =
      if look.baseline, do: bars |> Enum.map(& &1.planned) |> Enum.reject(&is_nil/1), else: []

    today = Date.utc_today()

    starts = Enum.map(bars, & &1.start) ++ Enum.map(plans, & &1.first)

    ends =
      Enum.map(plans, & &1.last) ++
        for bar <- bars do
          width = (Date.diff(bar.end, bar.start) + 1) * look.day

          # A name beside the last bar needs room too.
          if label_place(bar, width, look, true) == :beside,
            do: Date.add(bar.end, ceil((text_width(bar) + 8) / look.day)),
            else: bar.end
        end

    first =
      date(assigns.from) ||
        starts
        |> Enum.min(Date, fn -> today end)
        |> Date.add(if(assigns.scale == "day", do: -2, else: -1))
        |> beginning(assigns.scale, assigns.week_starts_on)

    last =
      date(assigns.to) ||
        ends
        |> Enum.max(Date, fn -> today end)
        |> Date.add(2)
        |> latest(Date.add(first, div(@min_width, look.day)))
        |> beginning(assigns.scale, assigns.week_starts_on)
        |> following(assigns.scale)
        |> Date.add(-1)

    if Date.compare(last, first) == :lt do
      raise ArgumentError, "gantt: `to` (#{last}) is before `from` (#{first})"
    end

    Date.range(first, last)
  end

  defp latest(a, b), do: Enum.max([a, b], Date)

  defp beginning(date, "day", _start), do: date
  defp beginning(date, "week", start), do: Date.beginning_of_week(date, week_start(start))
  defp beginning(date, "month", _start), do: Date.beginning_of_month(date)

  defp beginning(date, "quarter", _start),
    do: Date.new!(date.year, div(date.month - 1, 3) * 3 + 1, 1)

  defp following(date, "day"), do: Date.add(date, 1)
  defp following(date, "week"), do: Date.add(date, 7)
  defp following(date, "month"), do: Date.shift(date, month: 1)
  defp following(date, "quarter"), do: Date.shift(date, month: 3)
  defp following(date, "year"), do: Date.shift(date, year: 1)

  # Sunday in English and Monday otherwise, as in the calendar.
  defp week_start(nil) do
    case MojaUI.Host.Gettext |> Gettext.get_locale() |> String.replace("-", "_") do
      en when en in ~w(en en_US) -> :sunday
      _ -> :monday
    end
  end

  defp week_start(day),
    do: Enum.at(~w(sunday monday tuesday wednesday thursday friday saturday)a, day)

  # The lower row of the head: days, weeks, months or quarters.
  defp units(scale, range, week_starts_on) do
    range.first
    |> beginning(scale, week_starts_on)
    |> parts(scale, range)
    |> Enum.map(&Map.put(&1, :label, unit_label(scale, &1.date)))
  end

  # The upper row: months over days and weeks, years over the others.
  defp groups(scale, range, day) when scale in ~w(day week) do
    range.first
    |> Date.beginning_of_month()
    |> parts("month", range)
    |> Enum.map(&Map.put(&1, :label, month_label(&1, day)))
  end

  defp groups(_scale, range, _day) do
    Date.new!(range.first.year, 1, 1)
    |> parts("year", range)
    |> Enum.map(&Map.put(&1, :label, to_string(&1.date.year)))
  end

  # A month of which only a few days show has a short name, or none.
  defp month_label(%{date: date, days: days}, day) do
    [
      "#{Enum.at(months(), date.month - 1)} #{date.year}",
      Enum.at(short_months(), date.month - 1)
    ]
    |> Enum.find(&(String.length(&1) * 7 + 18 <= days * day))
  end

  # Steps from `date` to the end of the range, each cut to what shows.
  defp parts(date, step, range) do
    date
    |> Stream.iterate(&following(&1, step))
    |> Enum.take_while(&(Date.compare(&1, range.last) != :gt))
    |> Enum.map(fn date ->
      first = latest(date, range.first)
      last = Enum.min([date |> following(step) |> Date.add(-1), range.last], Date)
      %{date: date, at: Date.diff(first, range.first), days: Date.diff(last, first) + 1}
    end)
  end

  defp unit_label("day", date),
    do: "#{Enum.at(weekdays(), Date.day_of_week(date) - 1)} #{date.day}"

  defp unit_label("week", date), do: short_date(date)
  defp unit_label("month", date), do: Enum.at(short_months(), date.month - 1)

  defp unit_label("quarter", date),
    do: dgettext("moja_ui", "Q%{n}", n: div(date.month - 1, 3) + 1)

  defp now?(_part, nil, _range), do: nil

  defp now?(part, today, range) do
    at = Date.diff(today, range.first)
    at >= part.at and at < part.at + part.days
  end

  # Runs of days off. In the coarser scales they would only be a grey veil.
  defp off(scale, _range, _days, _holidays) when scale in ~w(month quarter), do: []

  defp off(_scale, range, days, holidays) do
    holidays = MapSet.new(holidays, &date!(&1, "holidays"))

    range
    |> Enum.with_index()
    |> Enum.filter(fn {date, _} -> Date.day_of_week(date) in days or date in holidays end)
    |> Enum.map(&elem(&1, 1))
    |> Enum.reduce([], fn
      at, [%{at: first, days: days} | rest] when at == first + days ->
        [%{at: first, days: days + 1} | rest]

      at, runs ->
        [%{at: at, days: 1} | runs]
    end)
    |> Enum.reverse()
  end

  defp place(part), do: "--at:#{part.at};--days:#{part.days}"

  defp days(range), do: Date.diff(range.last, range.first) + 1

  defp in_range?(date, range),
    do: Date.compare(date, range.first) != :lt and Date.compare(date, range.last) != :gt

  defp shows?(bar, range),
    do: Date.compare(bar.end, range.first) != :lt and Date.compare(bar.start, range.last) != :gt

  defp scroll_to("start", _range), do: nil
  defp scroll_to("today", _range), do: "today"
  defp scroll_to(date, _range), do: Date.to_iso8601(date!(date, "scroll_to"))

  defp planned(nil), do: nil
  defp planned(%Date.Range{} = range), do: range
  defp planned({from, to}), do: Date.range(date!(from, "planned"), date!(to, "planned"))
  defp planned([from, to]), do: planned({from, to})

  defp date(value) when value in [nil, ""], do: nil
  defp date(%Date{} = date), do: date
  defp date(%DateTime{} = at), do: DateTime.to_date(at)
  defp date(%NaiveDateTime{} = at), do: NaiveDateTime.to_date(at)

  defp date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} ->
        date

      {:error, _} ->
        raise ArgumentError, "gantt expects a Date or an ISO date, got: #{inspect(value)}"
    end
  end

  defp date!(value, where) do
    date(value) || raise ArgumentError, "gantt: a date is missing in #{inspect(where)}"
  end

  # --- Words ------------------------------------------------------------------

  defp describe(bar) do
    [between(bar.start, bar.end)] ++ facts(bar) ++ Enum.map(bar.notes, & &1.text)
  end

  defp facts(bar) do
    days = Date.diff(bar.end, bar.start) + 1

    [
      if(bar.milestone,
        do: dgettext("moja_ui", "milestone"),
        else: dngettext("moja_ui", "1 day", "%{count} days", days, count: days)
      ),
      bar.progress && !bar.milestone && dgettext("moja_ui", "%{n}% done", n: bar.progress),
      bar.tentative && dgettext("moja_ui", "not certain"),
      bar.before != [] &&
        dgettext("moja_ui", "after %{labels}", labels: Enum.join(bar.before, ", ")),
      bar.planned &&
        dgettext("moja_ui", "planned %{dates}",
          dates: between(bar.planned.first, bar.planned.last)
        )
    ]
    |> Enum.filter(&is_binary/1)
  end

  # The dates in few words, for the list.
  defp brief(bar) do
    dates =
      if bar.start == bar.end,
        do: short_date(bar.start),
        else: "#{short_date(bar.start)} – #{short_date(bar.end)}"

    if bar.progress && !bar.milestone,
      do: "#{dates}, #{dgettext("moja_ui", "%{n}% done", n: bar.progress)}",
      else: dates
  end

  defp words(notes), do: Enum.map_join(notes, ". ", & &1.text)

  defp between(date, date), do: long_date(date)

  defp between(from, to),
    do: dgettext("moja_ui", "%{from} to %{to}", from: long_date(from), to: long_date(to))

  defp long_date(date), do: write(date, dgettext("moja_ui", "{month} {day}, {year}"))
  defp short_date(date), do: write(date, dgettext("moja_ui", "{month} {day}"))

  # The months from one day to another. The hook writes the same for the days that show.
  defp months_between(from, to) do
    cond do
      {from.year, from.month} == {to.year, to.month} -> month_and_year(to)
      from.year == to.year -> months_to(month_name(from), month_and_year(to))
      true -> months_to(month_and_year(from), month_and_year(to))
    end
  end

  defp months_to(from, to), do: dgettext("moja_ui", "%{from} to %{to}", from: from, to: to)
  defp month_name(date), do: Enum.at(months(), date.month - 1)

  defp month_and_year(date),
    do: dgettext("moja_ui", "%{month} %{year}", month: month_name(date), year: date.year)

  defp write(date, pattern) do
    pattern
    |> String.replace("{month}", Enum.at(short_months(), date.month - 1))
    |> String.replace("{day}", to_string(date.day))
    |> String.replace("{year}", to_string(date.year))
  end

  # What the hook says and writes.
  defp texts do
    label = %{label: "{label}", change: "{change}"}

    %{
      months: short_months(),
      long_months: months(),
      month: dgettext("moja_ui", "%{month} %{year}", month: "{month}", year: "{year}"),
      date: dgettext("moja_ui", "{month} {day}, {year}"),
      between: dgettext("moja_ui", "%{from} to %{to}", from: "{from}", to: "{to}"),
      progress: dgettext("moja_ui", "%{n}% done", n: "{n}"),
      lifted: dgettext("moja_ui", "%{label} picked up. %{change}.", label),
      moved: "{change}",
      saved: dgettext("moja_ui", "%{label} saved. %{change}.", label),
      same: dgettext("moja_ui", "%{label} put down as it was.", label),
      canceled: dgettext("moja_ui", "%{label} is back as it was.", label),
      refused: dgettext("moja_ui", "%{label} was not changed.", label),
      gone: dgettext("moja_ui", "%{label} is no longer in the schedule.", label)
    }
  end

  defp scale_name("day"), do: dgettext("moja_ui", "Day")
  defp scale_name("week"), do: dgettext("moja_ui", "Week")
  defp scale_name("month"), do: dgettext("moja_ui", "Month")
  defp scale_name("quarter"), do: dgettext("moja_ui", "Quarter")

  defp weekdays do
    [
      dgettext("moja_ui", "Mo"),
      dgettext("moja_ui", "Tu"),
      dgettext("moja_ui", "We"),
      dgettext("moja_ui", "Th"),
      dgettext("moja_ui", "Fr"),
      dgettext("moja_ui", "Sa"),
      dgettext("moja_ui", "Su")
    ]
  end

  defp months do
    [
      dgettext("moja_ui", "January"),
      dgettext("moja_ui", "February"),
      dgettext("moja_ui", "March"),
      dgettext("moja_ui", "April"),
      dgettext("moja_ui", "May"),
      dgettext("moja_ui", "June"),
      dgettext("moja_ui", "July"),
      dgettext("moja_ui", "August"),
      dgettext("moja_ui", "September"),
      dgettext("moja_ui", "October"),
      dgettext("moja_ui", "November"),
      dgettext("moja_ui", "December")
    ]
  end

  defp short_months do
    [
      dgettext("moja_ui", "Jan"),
      dgettext("moja_ui", "Feb"),
      dgettext("moja_ui", "Mar"),
      dgettext("moja_ui", "Apr"),
      dgettext("moja_ui", "May"),
      dgettext("moja_ui", "Jun"),
      dgettext("moja_ui", "Jul"),
      dgettext("moja_ui", "Aug"),
      dgettext("moja_ui", "Sep"),
      dgettext("moja_ui", "Oct"),
      dgettext("moja_ui", "Nov"),
      dgettext("moja_ui", "Dec")
    ]
  end

  # --- For the host -------------------------------------------------------------

  @doc """
  Scrolls the chart to `"today"`, to a date or to the bar of a task.

      <.button phx-click={MojaUI.Components.Gantt.show("plan", value: "roof")}>The roof</.button>
      <.button phx-click={MojaUI.Components.Gantt.show("plan", date: ~D[2026-10-05])}>October</.button>
  """
  @spec show(String.t(), keyword()) :: JS.t()
  def show(id, to) do
    detail =
      Map.new(to, fn {key, value} when key in [:date, :value] -> {key, to_string(value)} end)

    JS.dispatch("moja:show", to: "##{id}", detail: detail)
  end

  @doc """
  Puts an `on_change` event into `tasks`: the new `start`, `end` and `progress` of the task it names,
  also deeper in the tree or among the `bars` of a row.

  A change that makes no sense (a date that is none, an end before the start) changes nothing.
  """
  @spec put_change([map()], map()) :: [map()]
  def put_change(tasks, %{"value" => id, "start" => from, "end" => to} = params) do
    with {:ok, from} <- iso(from),
         {:ok, to} <- iso(to),
         true <- Date.compare(from, to) != :gt do
      progress = params["progress"]
      progress = if is_integer(progress) and progress in 0..100, do: progress
      put(tasks, to_string(id), %{start: from, end: to, progress: progress})
    else
      _ -> tasks
    end
  end

  def put_change(tasks, _params), do: tasks

  defp iso(value) when is_binary(value), do: Date.from_iso8601(value)
  defp iso(_value), do: :error

  defp put(tasks, id, change) do
    Enum.map(tasks, fn task ->
      if to_string(get(task, :id)) == id and get(task, :children) in [nil, []] do
        change
        |> Enum.reject(fn {key, value} ->
          value == nil or (key == :end and get(task, :milestone) == true)
        end)
        |> Enum.reduce(task, fn {key, value}, task -> Map.put(task, key_of(task, key), value) end)
      else
        Enum.reduce([:children, :bars], task, fn key, task ->
          case get(task, key) do
            list when is_list(list) -> Map.put(task, key_of(task, key), put(list, id, change))
            _ -> task
          end
        end)
      end
    end)
  end

  defp key_of(task, key), do: if(is_map_key(task, "id"), do: Atom.to_string(key), else: key)

  # --- Small things -----------------------------------------------------------

  defp validate!(assigns) do
    for {key, allowed} <- [
          scale: @scales,
          size: Map.keys(@sizes),
          variant: ~w(soft solid),
          bar_label: ~w(auto inside beside none),
          narrow: ~w(list timeline)
        ],
        value = Map.fetch!(assigns, key),
        value not in allowed do
      raise ArgumentError,
            "gantt: unknown #{key} #{inspect(value)}; use one of #{Enum.join(allowed, ", ")}"
    end

    if (wrong = assigns.editable -- @edits) != [] do
      raise ArgumentError,
            "gantt: unknown #{inspect(wrong)} in editable; use any of #{Enum.join(@edits, ", ")}"
    end

    unless assigns.label || assigns.rest[:"aria-labelledby"] do
      raise ArgumentError, "gantt needs a `label` (or `aria-labelledby`)"
    end
  end

  defp names_width(%{col: []} = assigns), do: assigns.name_width

  defp names_width(assigns) do
    widths = [assigns.name_width | Enum.map(assigns.col, &(&1[:width] || "6rem"))]
    "calc(#{Enum.join(widths, " + ")})"
  end

  defp part_id(root, part, id) do
    if id =~ ~r/\A[\w-]+\z/,
      do: "#{root}-#{part}-#{id}",
      else: "#{root}-#{part}-#{Base.url_encode64(id, padding: false)}"
  end

  defp id!(task) do
    case get(task, :id) do
      nil -> raise ArgumentError, "gantt: a task has no `id`: #{inspect(task)}"
      id -> to_string(id)
    end
  end

  defp get(task, key), do: Map.get(task, key, Map.get(task, Atom.to_string(key)))

  defp scale_js(%JS{} = js, _id, _target), do: js
  defp scale_js(event, id, nil), do: JS.push(event, value: %{id: id})
  defp scale_js(event, id, target), do: JS.push(event, value: %{id: id}, target: target)

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)
end
