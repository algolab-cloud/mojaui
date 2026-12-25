defmodule MojaUI.Components.DatePicker do
  @moduledoc """
  A field that opens a calendar in a popup to choose a date, a range of dates or a date and time.

  Class C. Strategy: ignore. shadcn/ui's date picker is a popover around a
  calendar, and so is this one: UI SDK's `ui-popover` (the popup, Escape,
  a press outside, focus return) around UI SDK's `ui-calendar` (the grid and
  its keys), with the calendar's classes and names from `calendar`.

      <.date_picker id="due" name="due" value={@due} />

  In a form, pass `field={@form[:due]}`, or spread what `field` yields:

      <.field :let={c} field={@form[:due]} label="Due date">
        <.date_picker {c} />
      </.field>

  The value is an ISO date string (`"2026-10-16"`). It is carried by an
  `<input hidden>` with the field's name, so `phx-change` and submit receive
  it with no hook, and `Phoenix.LiveViewTest`'s `form/3` can set it like any
  other field. Choosing a date sends an `input` event from that input. With
  `on_change`, the server is also sent `%{"id" => id, "value" => value}`.

  The trigger has the box of an `input` (`h-9 rounded-md border`, the same
  width and padding), shows the chosen date in the page's language
  ("16 Oktoba 2026") or the placeholder, and draws Lucide `calendar`. The
  popup opens under it, start-aligned, 4 px away. The trigger has the `id`
  you give. Its accessible name is the field's label followed by what it
  shows ("Due date, 16 October 2026"), through `aria-labelledby` on
  `"<id>-label"` (the `label` of `field`, or the `label` attribute, rendered
  visually hidden) and `"<id>-text"`, so the visible text is always part of
  the name.

  The server owns the value. A new `value` reaches the open page through
  `data-moja-value` and is not sent back. The inside is rendered once and then
  left to UI SDK (`phx-update="ignore"`); the bounds reach it the same way as
  the value. When the placeholder, the errors or the presets change, the
  wrapper's id changes with them and the picker mounts again.

  ## Presets

  `show_today` adds a "Today" button above the calendar (today in the
  browser). Each `:preset` slot adds a button for a date of your own:

      <.date_picker id="due" name="due" show_today>
        <:preset value={Date.add(Date.utc_today(), 7)}>In a week</:preset>
      </.date_picker>

  ## A range

  `mode="range"` chooses a first and a last day, on two months side by side:

      <.date_picker id="stay" mode="range" name="stay" value={{~D[2026-10-12], ~D[2026-10-16]}} />

  The popup closes when the last day is chosen, and the server hears once. The
  form sends `stay[from]` and `stay[to]`; `end_field` or `end_name` gives the
  last day a field of its own, and the name you gave stays the first day's.
  `on_change` receives `["2026-10-12", "2026-10-16"]`. `value` takes what the
  calendar's range takes, a map with `from` and `to` among them.

  `periods` adds ready-made ones beside the calendar, counted from today in the
  browser: `today`, `yesterday`, `last_7_days`, `last_30_days`, `this_month`,
  `last_month`, `this_year`. Their names are translated. A `:preset` of your own
  takes a range as its value.

  ## A date with a time

  `time` puts a time field under the calendar. The value is then a date and a
  time, `"2026-10-16T14:30"`, as a `NaiveDateTime` or an `Ecto` field of that
  type takes it. The popup stays open after a day is chosen, and its Close button
  closes it. `default_time` is the time a first chosen day gets.

  For a date years away, such as a date of birth, `caption="dropdown"` adds a
  list of months and a list of years (see `calendar`).

  ## Keyboard

  Pattern: Date Picker Dialog

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | On the trigger: opens the calendar and focuses the chosen date, or today. On a date: chooses it, closes the calendar and returns focus to the trigger; in a range, the last date does |
  | `ArrowLeft`, `ArrowRight` | Moves to the previous or the next day |
  | `ArrowUp`, `ArrowDown` | Moves to the same day of the previous or the next week |
  | `Home`, `End` | Moves to the first or the last day of the week |
  | `PageUp`, `PageDown` | Moves to the same day of the previous or the next month |
  | `Shift + PageUp`, `Shift + PageDown` | Moves to the same day of the previous or the next year |
  | `Escape` | Drops a range that is only begun; else closes the calendar without choosing and returns focus to the trigger |
  | `Tab` | Moves between the presets, the month buttons, the grid and the time |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.SDK, only: [sdk_root: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Calendar, only: [calendar_element: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias MojaUI.Components.Calendar

  @moja_ui_name "date_picker"
  @default_size MojaUI.default(:size, "default")

  # The trigger is the box of an `input` (M1-10, and the select's trigger), so
  # a date picker and an input in one column line up; shadcn's demo puts a
  # Lucide `CalendarIcon` and `font-normal` in an outline button.
  @trigger [
    base:
      "flex w-full items-center gap-2 rounded-md border border-input bg-transparent px-3 py-1 " <>
        "text-start text-sm font-normal whitespace-nowrap shadow-xs transition-[color,box-shadow] " <>
        "disabled:cursor-not-allowed disabled:opacity-50 aria-invalid:border-destructive " <>
        "aria-invalid:ring-destructive/20 data-placeholder:text-muted-foreground " <>
        "dark:bg-input/30 dark:hover:bg-input/50 dark:aria-invalid:ring-destructive/40 " <>
        "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
    variants: [size: %{"default" => "h-9", "sm" => "h-8"}],
    defaults: [size: @default_size]
  ]

  # shadcn's `PopoverContent className="w-auto p-0"` on the popover box
  # (M3-01), with presets: `flex w-auto flex-col gap-2 p-2` and the calendar in
  # a bordered box. The presets sit in two columns, so the popup keeps the
  # calendar's width. `m-0`: the top layer's `margin: auto` would centre it.
  @content "z-50 m-0 max-h-(--available-height) w-auto overflow-y-auto origin-(--transform-origin) rounded-md border bg-popover p-0 " <>
             "text-popover-foreground shadow-md transition-[opacity,scale] duration-150 ease-out " <>
             "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
             "data-ending-style:scale-95 data-ending-style:opacity-0 motion-reduce:transition-none"

  # The native time field, in the look of `input` at its small size.
  @time_input "h-8 min-w-0 flex-1 rounded-md border border-input bg-transparent px-3 text-sm shadow-xs " <>
                "outline-none focus-visible:ring-[1.5px] focus-visible:ring-inset " <>
                "focus-visible:ring-ring dark:bg-input/30"

  @content_with_presets "flex flex-col gap-2 p-2"

  attr :id, :string,
    required: true,
    doc:
      "The trigger button's id. The other ids are derived from it. A label whose id is " <>
        "`\"<id>-label\"` (as `field` renders) names it."

  attr :mode, :string,
    default: "single",
    values: ~w(single range),
    doc: "One date, or a range from a first to a last date."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:due]`): gives the name, the value and the errors."

  attr :end_field, Phoenix.HTML.FormField,
    default: nil,
    doc: "In a range, the form field of the last day; `field` is then the first day's."

  attr :end_name, :string,
    default: nil,
    doc: "In a range, the name the last day submits under; `name` is then the first day's."

  attr :name, :string, default: nil, doc: "The name the value submits under."

  attr :value, :any,
    default: nil,
    doc:
      ~s|The chosen date: `"2026-10-16"` or a `Date`; `nil` for none. With `time`, | <>
        ~s|`"2026-10-16T14:30"` or a `NaiveDateTime`. In a range, `{from, to}`, `[from, to]` | <>
        ~s|or a `Date.Range`.|

  attr :placeholder, :string,
    default: nil,
    doc:
      ~s(Shown while no date is chosen. Defaults to the translated "Pick a date", or "Pick dates" in a range.)

  attr :label, :string,
    default: nil,
    doc: "The field's name for screen readers, when no visible label names it. Not shown."

  attr :min, :any, default: nil, doc: "The earliest date that can be chosen."
  attr :max, :any, default: nil, doc: "The latest date that can be chosen."

  attr :unavailable, :list,
    default: [],
    doc: "Dates that cannot be chosen (ISO strings, `Date`s or `Date.Range`s)."

  attr :months, :integer,
    default: nil,
    doc: "How many months are shown side by side. Defaults to 1, or 2 in a range."

  attr :min_days, :integer, default: nil, doc: "The fewest days a range has, both ends counted."
  attr :max_days, :integer, default: nil, doc: "The most days a range has, both ends counted."

  attr :periods, :list,
    default: [],
    doc:
      "Ready-made ranges beside the calendar: any of `today`, `yesterday`, `last_7_days`, " <>
        "`last_30_days`, `this_month`, `last_month`, `this_year`."

  attr :time, :boolean, default: false, doc: "Adds a time to the date. Not with a range."

  attr :default_time, :string,
    default: "09:00",
    doc: "With `time`, the time a day gets when none was chosen."

  attr :caption, :string,
    default: "label",
    values: ~w(label dropdown),
    doc: "`dropdown` lets the person choose the month and the year from two lists, as `calendar`."

  attr :week_starts_on, :integer,
    default: nil,
    values: [nil, 0, 1, 2, 3, 4, 5, 6],
    doc:
      "The first day of the week, 0 for Sunday. Defaults to Sunday in English, Monday otherwise."

  attr :locale, :string,
    default: nil,
    doc: "The language of the day labels screen readers hear. Defaults to the Gettext locale."

  attr :today, :any, default: nil, doc: "Pins today's date. Defaults to today in the browser."
  attr :show_today, :boolean, default: false, doc: ~s(Adds a "Today" preset above the calendar.)
  attr :size, :string, default: @default_size, values: ~w(default sm)

  attr :side, :string,
    default: "bottom",
    values: ~w(top right bottom left),
    doc: "The edge the popup opens on. It flips to the other side when there is no room."

  attr :align, :string,
    default: "start",
    values: ~w(start center end),
    doc: "How the popup lines up along that edge. `start` and `end` follow the page's direction."

  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false

  attr :on_change, :any,
    default: nil,
    doc: ~s(An event name or a `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :on_open_change, :any,
    default: nil,
    doc: ~s(An event name or a `%JS{}`; receives `%{"id" => id, "open" => boolean}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :class, :any, default: nil, doc: "Merged into the trigger's classes."
  attr :content_class, :any, default: nil, doc: "Merged into the popup's classes."

  attr :rest, :global,
    doc:
      "Spread on the wrapper, except `aria-describedby` and `aria-invalid`, which go on the trigger."

  slot :preset, doc: "A preset date, as a button above the calendar; in a range, beside it." do
    attr :value, :any,
      required: true,
      doc: ~s|The date it chooses: `"2026-10-23"` or a `Date`; in a range, a range.|
  end

  def date_picker(%{mode: "range", time: true}) do
    raise ArgumentError, "date_picker: time is for a single date, not for mode=\"range\""
  end

  def date_picker(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    last = assigns.end_field

    errors =
      for %Phoenix.HTML.FormField{} = f <- [field, last],
          Phoenix.Component.used_input?(f),
          error <- f.errors,
          do: error

    assigns
    |> assign(field: nil, end_field: nil)
    |> assign(:name, assigns.name || field.name)
    |> assign(:end_name, assigns.end_name || (last && last.name))
    |> assign(:value, if(is_nil(assigns.value), do: form_value(assigns), else: assigns.value))
    |> assign(:invalid, errors != [])
    |> render_picker()
  end

  # What `field` yields is the first day's name and value; `end_field` is the last's.
  def date_picker(%{end_field: %Phoenix.HTML.FormField{} = last} = assigns) do
    assigns
    |> assign(:field, %{last | name: assigns.name, value: assigns.value, errors: []})
    |> assign(:value, nil)
    |> date_picker()
  end

  def date_picker(assigns) do
    assigns
    |> assign(:invalid, false)
    |> render_picker()
  end

  # A form gives back what was sent to it, which need not be a date.
  defp form_value(%{mode: "range", field: from, end_field: %Phoenix.HTML.FormField{} = to}),
    do: {field_date(from.value), field_date(to.value)}

  defp form_value(%{mode: "range", field: %{value: %{"from" => from, "to" => to}}}),
    do: {field_date(from), field_date(to)}

  defp form_value(%{mode: "range", field: %{value: value}}) do
    Calendar.iso_value("range", value)
  rescue
    ArgumentError -> nil
  end

  defp form_value(%{time: true, field: %{value: value}}) do
    split_time(value)
    value
  rescue
    ArgumentError -> nil
  end

  defp form_value(%{field: field}), do: field_date(field.value)

  defp field_date(%Date{} = date), do: date

  defp field_date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      {:error, _} -> nil
    end
  end

  defp field_date(_value), do: nil

  # A date and a time apart: the calendar takes the one, the time field the other.
  defp split_time(value) when value in [nil, ""], do: {nil, nil}
  defp split_time(%Date{} = date), do: {date, nil}

  defp split_time(%struct{} = value) when struct in [NaiveDateTime, DateTime],
    do: {Calendar.iso_date(date_of(value)), time_of(value)}

  defp split_time(<<date::binary-size(10)>>), do: {Calendar.iso_date(date), nil}

  defp split_time(<<_date::binary-size(10), sep, time::binary>> = value) when sep in ~c"T " do
    full = if byte_size(time) == 5, do: value <> ":00", else: value

    case NaiveDateTime.from_iso8601(full) do
      {:ok, at} -> split_time(at)
      {:error, _} -> not_a_date_time(value)
    end
  end

  defp split_time(value), do: not_a_date_time(value)

  defp not_a_date_time(value) do
    raise ArgumentError,
          "date_picker with time expects \"2026-10-16T14:30\" or a NaiveDateTime, got: " <>
            inspect(value)
  end

  defp date_of(%NaiveDateTime{} = at), do: NaiveDateTime.to_date(at)
  defp date_of(%DateTime{} = at), do: DateTime.to_date(at)

  defp time_of(%struct{} = at),
    do: at |> struct.to_time() |> Time.to_iso8601() |> binary_part(0, 5)

  # The periods the browser works out from its own today.
  @periods ~w(today yesterday last_7_days last_30_days this_month last_month this_year)

  defp period_label("today"), do: dgettext("moja_ui", "Today")
  defp period_label("yesterday"), do: dgettext("moja_ui", "Yesterday")
  defp period_label("last_7_days"), do: dgettext("moja_ui", "Last 7 days")
  defp period_label("last_30_days"), do: dgettext("moja_ui", "Last 30 days")
  defp period_label("this_month"), do: dgettext("moja_ui", "This month")
  defp period_label("last_month"), do: dgettext("moja_ui", "Last month")
  defp period_label("this_year"), do: dgettext("moja_ui", "This year")

  defp periods(names) do
    for name <- Enum.map(names, &to_string/1) do
      if name not in @periods do
        raise ArgumentError,
              "date_picker: unknown period #{inspect(name)}, expected one of " <>
                Enum.join(@periods, ", ")
      end

      {name, period_label(name)}
    end
  end

  defp inputs(%{names: [name]} = assigns) do
    value = assigns.value && if(assigns.time, do: "#{assigns.value}T#{assigns.time_value}")
    [%{id: "input", name: name, value: value || assigns.value}]
  end

  defp inputs(%{names: [first, last], value: value}) do
    [from, to] = value || [nil, nil]
    [%{id: "input", name: first, value: from}, %{id: "input-end", name: last, value: to}]
  end

  defp input_names(%{mode: "range", name: nil}), do: [nil, nil]

  defp input_names(%{mode: "range", end_name: nil, name: name}),
    do: ["#{name}[from]", "#{name}[to]"]

  defp input_names(%{mode: "range", name: name, end_name: last}), do: [name, last]
  defp input_names(%{name: name}), do: [name]

  # What the button shows: "October 16, 2026", "Oct 12, 2026 – Oct 16, 2026" or
  # "October 16, 2026, 14:30". js/src/date_picker.js writes the same.
  defp shown(%{value: nil}, _pattern), do: nil

  defp shown(%{mode: "range", value: [from, to]}, pattern) do
    names = Calendar.short_month_names()

    dgettext("moja_ui", "{from} – {to}")
    |> String.replace("{from}", Calendar.format_date(from, pattern, names))
    |> String.replace("{to}", Calendar.format_date(to, pattern, names))
  end

  defp shown(%{time: true, value: value, time_value: time}, pattern) do
    dgettext("moja_ui", "{date}, {time}")
    |> String.replace("{date}", Calendar.format_date(value, pattern))
    |> String.replace("{time}", time)
  end

  defp shown(%{value: value}, pattern), do: Calendar.format_date(value, pattern)

  defp render_picker(assigns) do
    {aria, rest} = Map.split(assigns.rest, [:"aria-describedby", :"aria-invalid"])
    invalid = assigns.invalid or aria[:"aria-invalid"] in ["true", true]

    range = assigns.mode == "range"

    {value, time} =
      if assigns.time, do: split_time(assigns.value), else: {assigns.value, nil}

    assigns =
      assigns
      |> assign(:range, range)
      |> assign(:value, value)
      |> assign(:time_value, assigns.time && (time || assigns.default_time))
      |> assign(:months, assigns.months || if(range, do: 2, else: 1))
      |> assign(:names, input_names(assigns))
      |> assign(:rest, rest)
      |> assign(:describedby, aria[:"aria-describedby"])
      |> assign(:invalid, invalid)
      |> Calendar.prepare()

    placeholder =
      assigns.placeholder ||
        if(range, do: dgettext("moja_ui", "Pick dates"), else: dgettext("moja_ui", "Pick a date"))

    pattern = Calendar.date_pattern()

    presets =
      for preset <- assigns.preset do
        value = assigns.mode |> Calendar.iso_value(preset.value) |> List.wrap() |> Enum.join(",")
        %{slot: preset, value: value}
      end

    periods = periods(assigns.periods)
    has_presets = assigns.show_today or presets != [] or periods != []

    # Everything rendered inside the ignored wrapper but the value: when it
    # changes, the wrapper gets a new DOM id and the picker mounts again.
    remount =
      {assigns.remount, placeholder, assigns.label, assigns.name, assigns.size, assigns.disabled,
       assigns.required, invalid, assigns.describedby, assigns.show_today,
       Enum.map(presets, & &1.value), assigns.content_class,
       {assigns.names, assigns.periods, assigns.time, assigns.default_time}}

    assigns =
      assigns
      |> assign(:remount, remount)
      |> assign(:placeholder, placeholder)
      |> assign(:pattern, pattern)
      |> assign(:shown, shown(assigns, pattern))
      |> assign(:inputs, inputs(assigns))
      |> assign(:periods, periods)
      |> assign(:presets, presets)
      |> assign(:has_presets, has_presets)
      |> assign(:trigger_class, cn([variants(@trigger, assigns), assigns.class]))
      |> assign(
        :content_classes,
        cn([
          @content,
          has_presets && @content_with_presets,
          has_presets && range && "sm:flex-row",
          assigns.content_class
        ])
      )
      |> assign(
        :preset_class,
        cn([
          button_variants(variant: "outline", size: "sm"),
          "w-full aria-pressed:bg-accent aria-pressed:text-accent-foreground",
          range && "sm:justify-start sm:border-transparent sm:bg-transparent sm:shadow-none"
        ])
      )

    assigns =
      assigns
      |> assign(:time_class, @time_input)
      |> assign(:done_class, button_variants(size: "sm"))

    ~H"""
    <.sdk_root
      id={@id}
      remount={@remount}
      strategy="ignore"
      value={@value}
      on_change={@on_change}
      on_open_change={@on_open_change}
      target={@target}
      data-moja-date-picker
      data-moja-min={@min}
      data-moja-max={@max}
      data-moja-unavailable={@unavailable != [] && Enum.join(@unavailable, ",")}
      data-moja-placeholder={@placeholder}
      data-moja-format={@pattern}
      data-moja-range-format={@range && dgettext("moja_ui", "{from} – {to}")}
      data-moja-time-format={@time && dgettext("moja_ui", "{date}, {time}")}
      data-moja-time={@time_value}
      data-moja-own-change={@time}
      {@rest}
    >
      <input
        :for={input <- @inputs}
        type="text"
        hidden
        id={"#{@id}-#{input.id}"}
        name={input.name}
        value={input.value}
        required={@required}
        disabled={@disabled}
        data-moja-date-input
      />
      <span :if={@label} id={"#{@id}-label"} class="sr-only">{@label}</span>
      <ui-popover id={"#{@id}-popover"}>
        <ui-popover-trigger id={"#{@id}-trigger"}>
          <button
            type="button"
            id={@id}
            data-size={@size}
            data-placeholder={is_nil(@shown)}
            aria-labelledby={"#{@id}-label #{@id}-text"}
            aria-describedby={@describedby}
            aria-invalid={@invalid && "true"}
            disabled={@disabled}
            class={@trigger_class}
          >
            <.icon name="calendar" class="size-4 text-muted-foreground" />
            <span id={"#{@id}-text"} data-moja-date-label class="truncate">
              {@shown || @placeholder}
            </span>
          </button>
        </ui-popover-trigger>
        <ui-popover-content
          hidden
          id={"#{@id}-content"}
          side={@side}
          align={@align}
          side-offset="4"
          initial-focus="ui-calendar-day[tabindex='0']"
          class={@content_classes}
        >
          <div
            :if={@has_presets}
            class={["grid grid-cols-2 gap-2", @range && "sm:flex sm:w-36 sm:flex-col sm:gap-1"]}
          >
            <button
              :if={@show_today}
              type="button"
              id={"#{@id}-preset-today"}
              data-moja-preset="today"
              class={@preset_class}
            >
              {dgettext("moja_ui", "Today")}
            </button>
            <button
              :for={{name, label} <- @periods}
              type="button"
              id={"#{@id}-period-#{name}"}
              data-moja-preset={name}
              class={@preset_class}
            >
              {label}
            </button>
            <button
              :for={{preset, index} <- Enum.with_index(@presets)}
              type="button"
              id={"#{@id}-preset-#{index}"}
              data-moja-preset={preset.value}
              class={@preset_class}
            >
              {render_slot(preset.slot)}
            </button>
          </div>
          <div class={@has_presets && "flex justify-center rounded-md border"}>
            <.calendar_element
              id={@id}
              mode={@mode}
              value={@value}
              month={@month}
              months={@months}
              min_days={@min_days}
              max_days={@max_days}
              phone_month
              min={@min}
              max={@max}
              unavailable={@unavailable}
              caption={@caption}
              week_starts_on={@week_starts_on}
              locale={@locale}
              today={@today}
              data-moja-el
            />
          </div>
          <%!-- No name: the hidden input sends the date and the time together. --%>
          <div :if={@time} class="flex items-center gap-2 border-t p-3">
            <input
              type="time"
              id={"#{@id}-time"}
              value={@time_value}
              aria-label={dgettext("moja_ui", "Time")}
              data-moja-time-input
              class={@time_class}
            />
            <button type="button" id={"#{@id}-done"} data-moja-done class={@done_class}>
              {dgettext("moja_ui", "Close")}
            </button>
          </div>
        </ui-popover-content>
      </ui-popover>
    </.sdk_root>
    """
  end
end
