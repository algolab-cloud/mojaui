defmodule MojaUI.Components.Calendar do
  @moduledoc """
  A month grid to choose one date from.

  Class C. Strategy: ignore. The behaviour (the grid, the keyboard, month
  paging, `min`, `max` and unavailable dates) comes from UI SDK's
  `ui-calendar`; the markup and the classes are shadcn/ui's `calendar`.

      <.calendar id="due" value={@due} on_change="due_changed" />

  `value` is an ISO date string (`"2026-10-16"`), or a `Date`; `nil` for none.
  `min`, `max` and `month` take the same forms (`month` as `"2026-10"` too).
  With `on_change`, the server is sent `%{"id" => id, "value" => "2026-10-16"}`
  when the person picks a date.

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
  | `Enter`, `Space` | Chooses the focused day |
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
               "data-selected:bg-primary data-selected:text-primary-foreground " <>
               "data-selected:hover:bg-primary data-selected:hover:text-primary-foreground " <>
               "data-unavailable:text-muted-foreground data-unavailable:line-through " <>
               "data-unavailable:opacity-50 data-disabled:pointer-events-none " <>
               "data-disabled:text-muted-foreground data-disabled:opacity-50"

  @doc """
  The calendar. See the moduledoc.
  """
  attr :id, :string,
    required: true,
    doc: "The calendar's id. The wrapper's id is derived from it."

  attr :value, :any,
    default: nil,
    doc: ~s|The chosen date: `"2026-10-16"` or a `Date`; `nil` for none.|

  attr :month, :any,
    default: nil,
    doc:
      ~s|The month shown first (`"2026-10"`, or a date in it). Defaults to the value's month, else today's.|

  attr :min, :any, default: nil, doc: "The earliest date that can be chosen. Keys stop there."
  attr :max, :any, default: nil, doc: "The latest date that can be chosen."

  attr :unavailable, :list,
    default: [],
    doc:
      "Dates that cannot be chosen (ISO strings or `Date`s). They stay focusable, so keyboard users hear them."

  attr :disabled, :boolean, default: false, doc: "Nothing can be focused or chosen."

  attr :show_outside_days, :boolean,
    default: true,
    doc: "Shows the days of the months before and after at the edges, as shadcn/ui does."

  attr :fixed_weeks, :boolean,
    default: false,
    doc: "Always six week rows, so the height never changes."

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
        value={@value}
        month={@month}
        min={@min}
        max={@max}
        unavailable={@unavailable}
        disabled={@disabled}
        show_outside_days={@show_outside_days}
        fixed_weeks={@fixed_weeks}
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
      |> Phoenix.Component.assign(:value, iso_date(assigns[:value]))
      |> Phoenix.Component.assign(:month, iso_month(assigns[:month]))
      |> Phoenix.Component.assign(:min, iso_date(assigns[:min]))
      |> Phoenix.Component.assign(:max, iso_date(assigns[:max]))
      |> Phoenix.Component.assign(:today, iso_date(assigns[:today]))
      |> Phoenix.Component.assign(
        :unavailable,
        Enum.map(assigns[:unavailable] || [], &iso_date/1)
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
       assigns[:caption], week_starts_on, locale, assigns.today, assigns[:class]}

    Phoenix.Component.assign(assigns, :remount, remount)
  end

  @doc false
  # The `<ui-calendar>` element and its parts, without the wrapper. `calendar`
  # puts it in its own `sdk_root`; `date_picker` puts it in its popup.
  attr :id, :string, required: true
  attr :value, :string, default: nil
  attr :month, :string, default: nil
  attr :min, :string, default: nil
  attr :max, :string, default: nil
  attr :unavailable, :list, default: []
  attr :disabled, :boolean, default: false
  attr :show_outside_days, :boolean, default: true
  attr :fixed_weeks, :boolean, default: false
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
      |> assign(:heading, heading_text(assigns.month || assigns.value || assigns.today))
      |> assign(:weeks, weeks(assigns))
      |> assign(:root_class, cn([@root_class, assigns.class]))
      |> assign(:nav_button_class, nav_button_class())
      |> assign(:nav_class, @nav_class)
      |> assign(:caption_class, @caption_class)
      |> assign(
        :heading_class,
        if(assigns.caption == "dropdown", do: "sr-only", else: @heading_class)
      )
      |> assign(:months, Enum.with_index(month_names(), 1))
      |> assign(:dropdowns_class, @dropdowns_class)
      |> assign(:dropdown_root_class, @dropdown_root_class)
      |> assign(:dropdown_class, @dropdown_class)
      |> assign(:dropdown_label_class, @dropdown_label_class)
      |> assign(:grid_class, @grid_class)
      |> assign(:weekdays_row_class, @weekdays_row_class)
      |> assign(:weekday_class, @weekday_class)
      |> assign(:weeks_class, @weeks_class)
      |> assign(:day_class, @day_class)

    ~H"""
    <ui-calendar
      id={"#{@id}-calendar"}
      data-slot="calendar"
      default-value={@value}
      default-month={@month}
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
      class={@root_class}
      {@rest}
    >
      <div class="relative flex flex-col gap-4" style={"--weeks:#{@weeks}"}>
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
        <div class={@caption_class}>
          <ui-calendar-heading id={"#{@id}-heading"} class={@heading_class}>
            <span data-moja-heading>{@heading}</span>
          </ui-calendar-heading>
          <%!-- The lists are written by js/src/shared/calendar_names.js, which
          knows the month on show. They have no name and their events stay
          inside, so a form around the calendar never hears them. --%>
          <div :if={@caption == "dropdown"} class={@dropdowns_class}>
            <div class={@dropdown_root_class}>
              <select
                id={"#{@id}-month"}
                aria-label={dgettext("moja_ui", "Month")}
                data-moja-caption="month"
                class={@dropdown_class}
              >
                <option :for={{name, number} <- @months} value={number}>{name}</option>
              </select>
              <span aria-hidden="true" class={@dropdown_label_class}>
                <span data-moja-caption-text="month"></span>
                <.icon name="chevron-down" />
              </span>
            </div>
            <div class={@dropdown_root_class}>
              <select
                id={"#{@id}-year"}
                aria-label={dgettext("moja_ui", "Year")}
                data-moja-caption="year"
                class={@dropdown_class}
              ></select>
              <span aria-hidden="true" class={@dropdown_label_class}>
                <span data-moja-caption-text="year"></span>
                <.icon name="chevron-down" />
              </span>
            </div>
          </div>
        </div>
        <ui-calendar-grid id={"#{@id}-grid"} class={@grid_class}>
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
  defp names_json, do: JSON.encode!(%{months: month_names(), weekdays: weekday_names()})

  # "October 2026" for the month of an ISO date or month; nil when unknown
  # (the browser fills it in once UI SDK knows today).
  defp heading_text(nil), do: nil

  defp heading_text(<<year::binary-size(4), "-", month::binary-size(2), _::binary>>) do
    "#{Enum.at(month_names(), String.to_integer(month) - 1)} #{year}"
  end

  # How many rows the month on show has.
  defp weeks(%{fixed_weeks: true}), do: 6

  defp weeks(assigns) do
    first =
      case assigns.month || assigns.value || assigns.today do
        <<month::binary-size(7), _::binary>> -> Date.from_iso8601!(month <> "-01")
        nil -> Date.beginning_of_month(Date.utc_today())
      end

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
  def format_date(nil, _pattern), do: nil

  def format_date(iso, pattern) do
    {:ok, date} = Date.from_iso8601(iso)

    pattern
    |> String.replace("{month}", Enum.at(month_names(), date.month - 1))
    |> String.replace("{day}", Integer.to_string(date.day))
    |> String.replace("{year}", Integer.to_string(date.year))
  end

  @doc false
  # The translated date pattern, for the server and for js/src/date_picker.js.
  # Translators keep the three placeholders and change their order.
  def date_pattern, do: dgettext("moja_ui", "{month} {day}, {year}")
end
