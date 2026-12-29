defmodule MojaUI.Components.Calendar do
  @moduledoc """
  A month grid to choose a date, several dates or a range from.

  The behaviour (the grid, the keyboard, month paging, `min`, `max` and
  unavailable dates) comes from UI SDK's `ui-calendar`; the markup and the
  classes are shadcn/ui's `calendar`.

      <.calendar id="due" value={@due} on_change="due_changed" />

  `value` is an ISO date string (`"2026-10-16"`), or a `Date`; `nil` for none.
  `min`, `max` and `month` take the same forms (`month` as `"2026-10"` too).
  With `on_change`, the server is sent `%{"id" => id, "value" => "2026-10-16"}`
  when the person picks a date.

  `day_shape="round"` draws the days as circles; in a range the band between the two ends
  has round ends too.

  ## Several dates and ranges

  `mode="multiple"` lets the person turn any number of days on and off, and
  `mode="range"` takes a first and a last day:

      <.calendar id="stay" mode="range" months={2} value={@stay} on_change="stay_changed" />

  A list goes in and comes out: `["2026-10-12", "2026-10-16"]`, in order. A
  range is also read from a `Date.Range`, a `{from, to}` pair and a map with
  `from` and `to`. The server hears of a range once both its ends are chosen;
  `Escape` drops a range that is only begun. `min_days` and `max_days` limit its
  length, both ends counted, and it never runs over an unavailable day unless
  `allow_unavailable` is set.

  `months` shows several months side by side, under each other on a phone.
  `show_week_numbers` writes the ISO 8601 number before each week, and says it
  to screen readers as the name of the row.

  The server owns the value. A new `value` reaches the open page through
  `data-moja-value` and is not sent back. The inside is rendered once and then
  left to UI SDK (`phx-update="ignore"`); `min`, `max` and the unavailable
  dates reach it the same way as the value. When the month or the language
  changes, the wrapper's id changes with it and the calendar mounts again.

  ## Language

  Month names and the short weekday names in the grid's header come from
  `dgettext("moja_ui", …)`, so they follow the page's Gettext locale, never UI
  SDK's English. UI SDK formats the screen-reader labels of each day with the
  browser's `Intl` in the same locale (`locale`, which defaults to the Gettext
  locale). The week starts on Monday, except in English, where it starts on
  Sunday as in shadcn/ui; set `week_starts_on` (0 is Sunday) to choose.

  For a field that opens a calendar, use `date_picker`.

  ## Far away dates

  `caption="dropdown"` puts a list of months and a list of years in the
  caption, as shadcn/ui's `captionLayout="dropdown"`: a date of birth is two
  choices away instead of hundreds of presses. The years run from `min` to
  `max`; without them, from 100 years back to 10 years ahead. They are native
  lists, so a phone shows its own wheel.

  ## Keyboard

  Pattern: Date Picker Dialog (the grid)

  | Key | Action |
  |---|---|
  | `ArrowLeft`, `ArrowRight` | Moves to the previous or the next day, into the next month when needed |
  | `ArrowUp`, `ArrowDown` | Moves to the same day of the previous or the next week |
  | `Home`, `End` | Moves to the first or the last day of the week |
  | `PageUp`, `PageDown` | Moves to the same day of the previous or the next month |
  | `Shift + PageUp`, `Shift + PageDown` | Moves to the same day of the previous or the next year |
  | `Enter`, `Space` | Chooses the focused day; in a range, its first day and then its last |
  | `Escape` | Drops a range whose last day is not chosen yet |
  | `Tab` | Moves between the month buttons, the month and year lists and the grid; the grid is one tab stop |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.SDK, only: [sdk_root: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "calendar"

  # shadcn new-york v4 `calendar` (react-day-picker's class names) mapped onto
  # UI SDK's parts. `--cell-size` is 32 px (`size-8` cells).
  @root_class "group/calendar block w-fit bg-background p-3 [--cell-size:--spacing(8)] " <>
                "[[data-slot=card-content]_&]:bg-transparent " <>
                "[[data-slot=popover-content]_&]:bg-transparent"

  # `nav`: Previous and Next sit at the two ends of the caption row.
  @nav_class "absolute inset-x-0 top-0 flex w-full items-center justify-between gap-1"

  # `button_previous`, `button_next`: ghost buttons the size of a cell.
  @nav_button_class "size-(--cell-size) p-0 select-none aria-disabled:opacity-50"

  # `month_caption` and `caption_label`.
  @caption_class "flex h-(--cell-size) w-full items-center justify-center px-(--cell-size)"
  @heading_class "text-sm font-medium select-none"

  # `dropdowns`, `dropdown_root`, `dropdown` and the dropdown `caption_label`:
  # a transparent native list lies over the text it names. The ring follows D7.
  @dropdowns_class "flex items-center justify-center gap-1.5 text-sm font-medium"
  @dropdown_root_class "relative rounded-md border border-input shadow-xs " <>
                         "has-focus-visible:ring-2 has-focus-visible:ring-ring"
  @dropdown_class "absolute inset-0 size-full cursor-pointer appearance-none bg-popover " <>
                    "text-popover-foreground opacity-0"
  @dropdown_label_class "flex h-8 items-center gap-1 rounded-md ps-2 pe-1 text-sm select-none " <>
                          "[&>svg]:size-3.5 [&>svg]:text-muted-foreground"

  # `month_grid`, `weekdays`, `weekday`. UI SDK makes the rows a table; the
  # classes make them shadcn's flex rows.
  # UI SDK writes the days, so until it is defined the grid keeps their room:
  # the weekday row and `--weeks` rows of a cell and its margin.
  @grid_class "flex w-full flex-col " <>
                "in-[ui-calendar:not(:defined)]:w-[calc(var(--cell-size)*7)] " <>
                "in-[ui-calendar:not(:defined)]:h-[calc(1.2rem+(var(--cell-size)+--spacing(2))*var(--weeks))]"
  @weekdays_row_class "flex"

  # `week_number`: a cell before each week, drawn from the number that
  # js/src/shared/calendar_names.js writes on the row, and its blank header.
  @week_number_header_class "before:w-(--cell-size) before:shrink-0"
  @week_number_class "[&>ui-calendar-week]:before:flex [&>ui-calendar-week]:before:w-(--cell-size) " <>
                       "[&>ui-calendar-week]:before:shrink-0 [&>ui-calendar-week]:before:items-center " <>
                       "[&>ui-calendar-week]:before:justify-center [&>ui-calendar-week]:before:text-[0.8rem] " <>
                       "[&>ui-calendar-week]:before:text-muted-foreground [&>ui-calendar-week]:before:select-none " <>
                       "[&>ui-calendar-week]:before:content-[attr(data-moja-week)]"
  @weekday_class "flex flex-1 items-center justify-center rounded-md text-[0.8rem] font-normal " <>
                   "text-muted-foreground select-none"

  # `week`: UI SDK creates the rows, so they are styled from their parent;
  # the blank cells of `show-outside-days="false"` keep their width.
  @weeks_class "flex flex-col [&>ui-calendar-week]:mt-2 [&>ui-calendar-week]:flex " <>
                 "[&>ui-calendar-week]:w-full [&_[role=gridcell]:not(ui-calendar-day)]:flex-1"

  # `day` and `CalendarDayButton` (a ghost icon button): selected `bg-primary`,
  # today `bg-accent`, outside days muted, unavailable days at half opacity.
  # The focus ring is the one recipe in moja_ui.css (D7).
  @day_class "relative flex aspect-square w-full min-w-(--cell-size) flex-1 cursor-default " <>
               "items-center justify-center rounded-md p-0 text-center text-sm leading-none " <>
               "font-normal select-none transition-colors " <>
               "hover:bg-accent hover:text-accent-foreground dark:hover:bg-accent/50 " <>
               "data-today:not-data-selected:bg-accent data-today:not-data-selected:text-accent-foreground " <>
               "data-outside:not-data-selected:text-muted-foreground " <>
               "data-unavailable:text-muted-foreground data-unavailable:line-through " <>
               "data-unavailable:opacity-50 data-disabled:pointer-events-none " <>
               "data-disabled:text-muted-foreground data-disabled:opacity-50"

  @selected_class "data-selected:bg-primary data-selected:text-primary-foreground " <>
                    "data-selected:hover:bg-primary data-selected:hover:text-primary-foreground"

  # `range_start`, `range_middle` and `range_end`: a band of `bg-accent` with a
  # primary button at each end. A day is one element here, so the button is its
  # `::before`, over the band and under the number.
  @range_class "data-range-middle:rounded-none data-range-middle:bg-accent " <>
                 "data-range-middle:text-accent-foreground dark:data-range-middle:hover:bg-accent " <>
                 "data-range-middle:first:rounded-s-md data-range-middle:last:rounded-e-md " <>
                 "data-range-start:not-data-range-end:rounded-e-none " <>
                 "data-range-end:not-data-range-start:rounded-s-none " <>
                 "[&:is([data-range-start],[data-range-end])]:isolate " <>
                 "[&:is([data-range-start],[data-range-end])]:bg-accent " <>
                 "[&:is([data-range-start],[data-range-end])]:text-primary-foreground " <>
                 "[&:is([data-range-start],[data-range-end])]:before:absolute " <>
                 "[&:is([data-range-start],[data-range-end])]:before:inset-0 " <>
                 "[&:is([data-range-start],[data-range-end])]:before:-z-10 " <>
                 "[&:is([data-range-start],[data-range-end])]:before:rounded-md " <>
                 "[&:is([data-range-start],[data-range-end])]:before:bg-primary"

  # `day_shape="round"`: a day is as wide as it is high, so this is a circle.
  @round_day_class "rounded-full"
  @round_range_class "data-range-middle:first:rounded-s-full data-range-middle:last:rounded-e-full " <>
                       "[&:is([data-range-start],[data-range-end])]:before:rounded-full"

  @doc """
  The calendar. See the moduledoc.
  """
  attr :id, :string,
    required: true,
    doc: "The calendar's id. The wrapper's id is derived from it."

  attr :mode, :string,
    default: "single",
    values: ~w(single multiple range),
    doc: "One day, any number of days, or a range from a first to a last day."

  attr :value, :any,
    default: nil,
    doc:
      ~s|The chosen date: `"2026-10-16"` or a `Date`; `nil` for none. A list of them for | <>
        ~s|`multiple`; `[from, to]`, `{from, to}` or a `Date.Range` for `range`.|

  attr :month, :any,
    default: nil,
    doc:
      ~s|The month shown first (`"2026-10"`, or a date in it). Defaults to the value's month, else today's.|

  attr :months, :integer, default: 1, doc: "How many months are shown side by side."

  attr :page_by, :string,
    default: "month",
    values: ~w(month page),
    doc: "Whether the month buttons turn one month, or all the months shown."

  attr :min, :any, default: nil, doc: "The earliest date that can be chosen. Keys stop there."
  attr :max, :any, default: nil, doc: "The latest date that can be chosen."

  attr :unavailable, :list,
    default: [],
    doc:
      "Dates that cannot be chosen (ISO strings, `Date`s or `Date.Range`s). They stay focusable, so keyboard users hear them."

  attr :min_days, :integer, default: nil, doc: "The fewest days a range has, both ends counted."
  attr :max_days, :integer, default: nil, doc: "The most days a range has, both ends counted."

  attr :allow_unavailable, :boolean,
    default: false,
    doc: "Lets a range run over unavailable days. They still cannot be its ends."

  attr :disabled, :boolean, default: false, doc: "Nothing can be focused or chosen."

  attr :show_outside_days, :boolean,
    default: true,
    doc: "Shows the days of the months before and after at the edges, as shadcn/ui does."

  attr :fixed_weeks, :boolean,
    default: false,
    doc: "Always six week rows, so the height never changes."

  attr :day_shape, :string,
    default: "square",
    values: ~w(square round),
    doc: "The shape of a day: the corners of a button, or a circle."

  attr :show_week_numbers, :boolean,
    default: false,
    doc: "Writes the ISO 8601 week number before each week."

  attr :caption, :string,
    default: "label",
    values: ~w(label dropdown),
    doc: "`dropdown` lets the person choose the month and the year from two lists."

  attr :week_starts_on, :integer,
    default: nil,
    values: [nil, 0, 1, 2, 3, 4, 5, 6],
    doc:
      "The first day of the week, 0 for Sunday. Defaults to Sunday in English, Monday otherwise."

  attr :locale, :string,
    default: nil,
    doc: "The language of the day labels screen readers hear. Defaults to the Gettext locale."

  attr :today, :any,
    default: nil,
    doc: "Pins today's date (marked with `aria-current`). Defaults to today in the browser."

  attr :on_change, :any,
    default: nil,
    doc: ~s(An event name or a `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil, doc: "Merged into the calendar's classes."
  attr :rest, :global, doc: "Spread on the wrapper."

  def calendar(assigns) do
    assigns = prepare(assigns)

    ~H"""
    <.sdk_root
      id={@id}
      remount={@remount}
      strategy="ignore"
      value={@value}
      on_change={@on_change}
      target={@target}
      data-moja-min={@min}
      data-moja-max={@max}
      data-moja-unavailable={@unavailable != [] && Enum.join(@unavailable, ",")}
      {@rest}
    >
      <.calendar_element
        id={@id}
        mode={@mode}
        value={@value}
        month={@month}
        months={@months}
        page_by={@page_by}
        min_days={@min_days}
        max_days={@max_days}
        allow_unavailable={@allow_unavailable}
        show_week_numbers={@show_week_numbers}
        min={@min}
        max={@max}
        unavailable={@unavailable}
        disabled={@disabled}
        show_outside_days={@show_outside_days}
        fixed_weeks={@fixed_weeks}
        day_shape={@day_shape}
        caption={@caption}
        week_starts_on={@week_starts_on}
        locale={@locale}
        today={@today}
        class={@class}
        data-moja-el
      />
    </.sdk_root>
    """
  end

  @doc false
  # Normalises the dates, the locale and the first weekday, and computes the
  # remount term. Shared with `date_picker`.
  def prepare(assigns) do
    locale = assigns[:locale] || Gettext.get_locale(MojaUI.Host.Gettext)
    week_starts_on = assigns[:week_starts_on] || default_week_start(locale)

    assigns =
      assigns
      |> Phoenix.Component.assign(:value, iso_value(assigns[:mode] || "single", assigns[:value]))
      |> Phoenix.Component.assign(:month, iso_month(assigns[:month]))
      |> Phoenix.Component.assign(:min, iso_date(assigns[:min]))
      |> Phoenix.Component.assign(:max, iso_date(assigns[:max]))
      |> Phoenix.Component.assign(:today, iso_date(assigns[:today]))
      |> Phoenix.Component.assign(
        :unavailable,
        Enum.flat_map(assigns[:unavailable] || [], &iso_dates/1)
      )
      |> Phoenix.Component.assign(:locale, locale)
      |> Phoenix.Component.assign(:week_starts_on, week_starts_on)

    # `min`, `max` and `unavailable` are not here: a picker whose bounds follow
    # another field (a date range) would remount at every change, and LiveView
    # would reuse the old calendar's parts by id, stripped of their days. They
    # travel as `data-moja-*` on the wrapper and `calendar_bounds.js` writes them
    # to the calendar, which reacts to them.
    remount =
      {assigns.month, assigns[:disabled], assigns[:show_outside_days], assigns[:fixed_weeks],
       assigns[:caption], week_starts_on, locale, assigns.today, assigns[:class],
       {assigns[:mode], assigns[:months], assigns[:page_by], assigns[:min_days],
        assigns[:max_days], assigns[:allow_unavailable], assigns[:show_week_numbers]}}

    Phoenix.Component.assign(assigns, :remount, remount)
  end

  defp day_class(%{day_shape: shape, mode: mode}) do
    base = [@day_class, if(mode == "range", do: @range_class, else: @selected_class)]

    case {shape, mode} do
      {"round", "range"} -> cn([base, @round_day_class, @round_range_class])
      {"round", _mode} -> cn([base, @round_day_class])
      {"square", _mode} -> base
    end
  end

  @doc false
  # The `<ui-calendar>` element and its parts, without the wrapper. `calendar`
  # puts it in its own `sdk_root`; `date_picker` puts it in its popup.
  attr :id, :string, required: true
  attr :mode, :string, default: "single"
  attr :value, :any, default: nil
  attr :month, :string, default: nil
  attr :months, :integer, default: 1
  attr :page_by, :string, default: "month"
  attr :min_days, :integer, default: nil
  attr :max_days, :integer, default: nil
  attr :allow_unavailable, :boolean, default: false
  attr :show_week_numbers, :boolean, default: false

  attr :phone_month, :boolean,
    default: false,
    doc: "One month on a phone, however many `months` says: a popup has no room for two."

  attr :min, :string, default: nil
  attr :max, :string, default: nil
  attr :unavailable, :list, default: []
  attr :disabled, :boolean, default: false
  attr :show_outside_days, :boolean, default: true
  attr :fixed_weeks, :boolean, default: false
  attr :day_shape, :string, default: "square"
  attr :caption, :string, default: "label"
  attr :week_starts_on, :integer, required: true
  attr :locale, :string, required: true
  attr :today, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  def calendar_element(assigns) do
    assigns =
      assigns
      |> assign(:names, names_json())
      |> assign(:unavailable_attr, Enum.join(assigns.unavailable, ","))
      |> assign(:default_value, assigns.value && Enum.join(List.wrap(assigns.value), ","))
      |> assign(:grids, grids(assigns))
      |> assign(:root_class, cn([@root_class, assigns.class]))
      |> assign(:nav_button_class, nav_button_class())
      |> assign(:nav_class, @nav_class)
      |> assign(:caption_class, @caption_class)
      |> assign(
        :heading_class,
        if(assigns.caption == "dropdown" or assigns.months > 1,
          do: "sr-only",
          else: @heading_class
        )
      )
      |> assign(:month_caption_class, @heading_class)
      |> assign(:month_options, Enum.with_index(month_names(), 1))
      |> assign(:dropdowns_class, @dropdowns_class)
      |> assign(:dropdown_root_class, @dropdown_root_class)
      |> assign(:dropdown_class, @dropdown_class)
      |> assign(:dropdown_label_class, @dropdown_label_class)
      |> assign(:grid_class, @grid_class)
      |> assign(:weekdays_row_class, [
        @weekdays_row_class,
        assigns.show_week_numbers && @week_number_header_class
      ])
      |> assign(:weekday_class, @weekday_class)
      |> assign(:weeks_class, [@weeks_class, assigns.show_week_numbers && @week_number_class])
      |> assign(:day_class, day_class(assigns))

    ~H"""
    <ui-calendar
      id={"#{@id}-calendar"}
      data-slot="calendar"
      mode={@mode != "single" && @mode}
      default-value={@default_value}
      default-month={@month}
      months={@months > 1 && @months}
      page-by={@page_by != "month" && @page_by}
      min-days={@min_days}
      max-days={@max_days}
      allow-unavailable={@allow_unavailable}
      min={@min}
      max={@max}
      unavailable={@unavailable_attr != "" && @unavailable_attr}
      disabled={@disabled}
      show-outside-days={to_string(@show_outside_days)}
      fixed-weeks={@fixed_weeks}
      week-starts-on={@week_starts_on}
      locale={@locale}
      today={@today}
      data-moja-names={@names}
      data-moja-week-numbers={@show_week_numbers}
      data-moja-months={@phone_month && @months > 1 && @months}
      class={@root_class}
      {@rest}
    >
      <div class="relative" style={"--weeks:#{hd(@grids).weeks}"}>
        <div class={[
          @nav_class,
          @caption == "dropdown" && "pointer-events-none *:pointer-events-auto"
        ]}>
          <ui-calendar-previous>
            <button
              type="button"
              id={"#{@id}-previous"}
              aria-label={dgettext("moja_ui", "Previous month")}
              class={@nav_button_class}
            >
              <.icon name="chevron-left" class="size-4 rtl:rotate-180" />
            </button>
          </ui-calendar-previous>
          <ui-calendar-next>
            <button
              type="button"
              id={"#{@id}-next"}
              aria-label={dgettext("moja_ui", "Next month")}
              class={@nav_button_class}
            >
              <.icon name="chevron-right" class="size-4 rtl:rotate-180" />
            </button>
          </ui-calendar-next>
        </div>
        <div class="flex flex-col gap-4 sm:flex-row">
          <div
            :for={grid <- @grids}
            class={[
              "flex w-full flex-col gap-4",
              @phone_month && grid.offset > 0 && "max-sm:hidden"
            ]}
            style={grid.offset > 0 && "--weeks:#{grid.weeks}"}
          >
            <div class={@caption_class}>
              <ui-calendar-heading
                :if={grid.offset == 0}
                id={"#{@id}-heading"}
                class={@heading_class}
              >
                <span data-moja-heading>{@grids |> Enum.map(& &1.heading) |> Enum.join(", ")}</span>
              </ui-calendar-heading>
              <span
                :if={@months > 1 and @caption == "label"}
                aria-hidden="true"
                data-moja-month={grid.offset}
                class={@month_caption_class}
              >
                {grid.heading}
              </span>
              <%!-- The lists are written by js/src/shared/calendar_names.js, which
              knows the month on show. They have no name and their events stay
              inside, so a form around the calendar never hears them. --%>
              <div :if={@caption == "dropdown"} class={@dropdowns_class}>
                <div class={@dropdown_root_class}>
                  <select
                    id={"#{@id}-month#{grid.suffix}"}
                    aria-label={dgettext("moja_ui", "Month")}
                    data-moja-caption="month"
                    data-moja-offset={grid.offset}
                    class={@dropdown_class}
                  >
                    <option :for={{name, number} <- @month_options} value={number}>{name}</option>
                  </select>
                  <span aria-hidden="true" class={@dropdown_label_class}>
                    <span data-moja-caption-text="month" data-moja-offset={grid.offset}></span>
                    <.icon name="chevron-down" />
                  </span>
                </div>
                <div class={@dropdown_root_class}>
                  <select
                    id={"#{@id}-year#{grid.suffix}"}
                    aria-label={dgettext("moja_ui", "Year")}
                    data-moja-caption="year"
                    data-moja-offset={grid.offset}
                    class={@dropdown_class}
                  ></select>
                  <span aria-hidden="true" class={@dropdown_label_class}>
                    <span data-moja-caption-text="year" data-moja-offset={grid.offset}></span>
                    <.icon name="chevron-down" />
                  </span>
                </div>
              </div>
            </div>
            <ui-calendar-grid
              id={"#{@id}-grid#{grid.suffix}"}
              offset={@months > 1 && grid.offset}
              class={@grid_class}
            >
              <ui-calendar-weekdays>
                <template>
                  <ui-calendar-weekday class={@weekday_class}>
                    <span data-moja-weekday></span>
                  </ui-calendar-weekday>
                </template>
                <div class={@weekdays_row_class}></div>
              </ui-calendar-weekdays>
              <ui-calendar-weeks class={@weeks_class}>
                <template>
                  <ui-calendar-day class={@day_class}></ui-calendar-day>
                </template>
              </ui-calendar-weeks>
            </ui-calendar-grid>
          </div>
        </div>
      </div>
    </ui-calendar>
    """
  end

  # A ghost icon button (`button_variants/1`) with shadcn's cell-sized box in
  # place of the icon size's `size-9`.
  defp nav_button_class do
    [variant: "ghost", size: "icon"]
    |> button_variants()
    |> String.split()
    |> Enum.reject(&(&1 == "size-9"))
    |> Enum.join(" ")
    |> then(&cn([&1, @nav_button_class]))
  end

  # --- Names -----------------------------------------------------------------

  @doc false
  # The twelve month names, January first, in the Gettext locale.
  def month_names do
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

  @doc false
  # The twelve short month names, for the two dates of a range on a button.
  def short_month_names do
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

  @doc false
  # The seven short weekday names, Sunday first, in the Gettext locale.
  def weekday_names do
    [
      dgettext("moja_ui", "Su"),
      dgettext("moja_ui", "Mo"),
      dgettext("moja_ui", "Tu"),
      dgettext("moja_ui", "We"),
      dgettext("moja_ui", "Th"),
      dgettext("moja_ui", "Fr"),
      dgettext("moja_ui", "Sa")
    ]
  end

  # Read by js/src/calendar.js, which writes them into the heading and the
  # weekday headers in place of UI SDK's own.
  defp names_json do
    JSON.encode!(%{
      months: month_names(),
      short: short_month_names(),
      weekdays: weekday_names(),
      week: dgettext("moja_ui", "Week {number}")
    })
  end

  # "October 2026" for the month of an ISO date or month; nil when unknown
  # (the browser fills it in once UI SDK knows today).
  defp heading_text(<<year::binary-size(4), "-", month::binary-size(2), _::binary>>) do
    "#{Enum.at(month_names(), String.to_integer(month) - 1)} #{year}"
  end

  # The months on show: their heading, how many rows they have, and what their
  # ids end with.
  defp grids(assigns) do
    known = assigns.month || List.first(List.wrap(assigns.value)) || assigns.today

    first =
      case known do
        <<month::binary-size(7), _::binary>> -> Date.from_iso8601!(month <> "-01")
        nil -> Date.beginning_of_month(Date.utc_today())
      end

    for offset <- 0..(max(assigns.months, 1) - 1) do
      month = Date.shift(first, month: offset)

      %{
        offset: offset,
        suffix: if(offset > 0, do: "-#{offset}"),
        heading: known && heading_text(Date.to_iso8601(month)),
        weeks: weeks(month, assigns)
      }
    end
  end

  # How many rows a month has.
  defp weeks(_month, %{fixed_weeks: true}), do: 6

  defp weeks(first, assigns) do
    # Days of the month before in the first row; 0 is Sunday.
    lead = Integer.mod(Date.day_of_week(first) - assigns.week_starts_on, 7)
    ceil((lead + Date.days_in_month(first)) / 7)
  end

  @doc false
  # Sunday first in English, as shadcn/ui; Monday first otherwise (ISO 8601,
  # and Kiswahili).
  def default_week_start(locale) do
    case locale |> to_string() |> String.replace("-", "_") do
      "en" -> 0
      "en_US" -> 0
      _ -> 1
    end
  end

  # --- Dates -----------------------------------------------------------------

  @doc false
  # The value of a mode: a date, a sorted list of dates or `[from, to]`, as ISO
  # strings; nil for none.
  def iso_value("single", value), do: iso_date(value)

  def iso_value("multiple", value) do
    case value |> List.wrap() |> Enum.map(&iso_date/1) |> Enum.reject(&is_nil/1) do
      [] -> nil
      dates -> dates |> Enum.uniq() |> Enum.sort()
    end
  end

  def iso_value("range", value) do
    {from, to} = range_ends(value)

    case {iso_date(from), iso_date(to)} do
      {from, to} when is_nil(from) or is_nil(to) -> nil
      {from, to} -> Enum.sort([from, to])
    end
  end

  defp range_ends(value) when value in [nil, "", []], do: {nil, nil}
  defp range_ends(%Date.Range{first: from, last: to}), do: {from, to}
  defp range_ends({from, to}), do: {from, to}
  defp range_ends([from, to]), do: {from, to}
  defp range_ends(%{from: from, to: to}), do: {from, to}
  defp range_ends(%{"from" => from, "to" => to}), do: {from, to}

  defp range_ends(other) do
    raise ArgumentError,
          "calendar expects a range as [from, to], {from, to}, a map with from and to, " <>
            "or a Date.Range, got: " <> inspect(other)
  end

  defp iso_dates(%Date.Range{} = range), do: Enum.map(range, &iso_date/1)
  defp iso_dates(value), do: [iso_date(value)]

  @doc false
  @spec iso_date(nil | String.t() | Date.t()) :: String.t() | nil
  def iso_date(nil), do: nil
  def iso_date(""), do: nil
  def iso_date(%Date{} = date), do: Date.to_iso8601(date)

  def iso_date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} ->
        Date.to_iso8601(date)

      {:error, _} ->
        raise ArgumentError,
              "calendar expects a date as an ISO string (\"2026-10-16\") or a Date, got: " <>
                inspect(value)
    end
  end

  def iso_date(other) do
    raise ArgumentError,
          "calendar expects a date as an ISO string (\"2026-10-16\") or a Date, got: " <>
            inspect(other)
  end

  defp iso_month(nil), do: nil
  defp iso_month(""), do: nil
  defp iso_month(%Date{} = date), do: date |> Date.to_iso8601() |> binary_part(0, 7)

  defp iso_month(<<_::binary-size(4), "-", _::binary-size(2)>> = month) do
    case Date.from_iso8601(month <> "-01") do
      {:ok, _} ->
        month

      {:error, _} ->
        raise ArgumentError, "calendar expects month as \"2026-10\", got: #{inspect(month)}"
    end
  end

  defp iso_month(value), do: value |> iso_date() |> binary_part(0, 7)

  @doc false
  # "October 16, 2026" in English, "16 Oktoba 2026" in Kiswahili: the
  # translated pattern with {month}, {day} and {year}. date_picker shows it.
  def format_date(iso, pattern, names \\ nil)
  def format_date(nil, _pattern, _names), do: nil

  def format_date(iso, pattern, names) do
    {:ok, date} = Date.from_iso8601(iso)

    pattern
    |> String.replace("{month}", Enum.at(names || month_names(), date.month - 1))
    |> String.replace("{day}", Integer.to_string(date.day))
    |> String.replace("{year}", Integer.to_string(date.year))
  end

  @doc false
  # The translated date pattern, for the server and for js/src/date_picker.js.
  # Translators keep the three placeholders and change their order.
  def date_pattern, do: dgettext("moja_ui", "{month} {day}, {year}")
end
