defmodule MojaUI.Components.DatePicker do
  @moduledoc """
  A field that opens a calendar in a popup to choose one date.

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

  Range selection is not offered yet.

  For a date years away, such as a date of birth, `caption="dropdown"` adds a
  list of months and a list of years (see `calendar`).

  ## Keyboard

  Pattern: Date Picker Dialog

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | On the trigger: opens the calendar and focuses the chosen date, or today. On a date: chooses it, closes the calendar and returns focus to the trigger |
  | `ArrowLeft`, `ArrowRight` | Moves to the previous or the next day |
  | `ArrowUp`, `ArrowDown` | Moves to the same day of the previous or the next week |
  | `Home`, `End` | Moves to the first or the last day of the week |
  | `PageUp`, `PageDown` | Moves to the same day of the previous or the next month |
  | `Shift + PageUp`, `Shift + PageDown` | Moves to the same day of the previous or the next year |
  | `Escape` | Closes the calendar without choosing and returns focus to the trigger |
  | `Tab` | Moves between the presets, the month buttons and the grid |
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
  @content "z-50 m-0 w-auto origin-(--transform-origin) rounded-md border bg-popover p-0 " <>
             "text-popover-foreground shadow-md transition-[opacity,scale] duration-150 ease-out " <>
             "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
             "data-ending-style:scale-95 data-ending-style:opacity-0 motion-reduce:transition-none"

  @content_with_presets "flex flex-col gap-2 p-2"

  attr :id, :string,
    required: true,
    doc:
      "The trigger button's id. The other ids are derived from it. A label whose id is " <>
        "`\"<id>-label\"` (as `field` renders) names it."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:due]`): gives the name, the value and the errors."

  attr :name, :string, default: nil, doc: "The name the value submits under."

  attr :value, :any,
    default: nil,
    doc: ~s|The chosen date: `"2026-10-16"` or a `Date`; `nil` for none.|

  attr :placeholder, :string,
    default: nil,
    doc: ~s(Shown while no date is chosen. Defaults to the translated "Pick a date".)

  attr :label, :string,
    default: nil,
    doc: "The field's name for screen readers, when no visible label names it. Not shown."

  attr :min, :any, default: nil, doc: "The earliest date that can be chosen."
  attr :max, :any, default: nil, doc: "The latest date that can be chosen."

  attr :unavailable, :list,
    default: [],
    doc: "Dates that cannot be chosen (ISO strings or `Date`s)."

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

  slot :preset, doc: "A preset date, as a button above the calendar." do
    attr :value, :any, required: true, doc: ~s|The date it chooses: `"2026-10-23"` or a `Date`.|
  end

  def date_picker(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field_date(field.value), else: assigns.value))
    |> assign(:invalid, errors != [])
    |> render_picker()
  end

  def date_picker(assigns) do
    assigns
    |> assign(:invalid, false)
    |> render_picker()
  end

  # A form gives back what was sent to it, which need not be a date.
  defp field_date(%Date{} = date), do: date

  defp field_date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      {:error, _} -> nil
    end
  end

  defp field_date(_value), do: nil

  defp render_picker(assigns) do
    {aria, rest} = Map.split(assigns.rest, [:"aria-describedby", :"aria-invalid"])
    invalid = assigns.invalid or aria[:"aria-invalid"] in ["true", true]

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:describedby, aria[:"aria-describedby"])
      |> assign(:invalid, invalid)
      |> Calendar.prepare()

    placeholder = assigns.placeholder || dgettext("moja_ui", "Pick a date")
    pattern = Calendar.date_pattern()

    presets =
      for preset <- assigns.preset do
        %{slot: preset, value: Calendar.iso_date(preset.value)}
      end

    has_presets = assigns.show_today or presets != []

    # Everything rendered inside the ignored wrapper but the value: when it
    # changes, the wrapper gets a new DOM id and the picker mounts again.
    remount =
      {assigns.remount, placeholder, assigns.label, assigns.name, assigns.size, assigns.disabled,
       assigns.required, invalid, assigns.describedby, assigns.show_today,
       Enum.map(presets, & &1.value), assigns.content_class}

    assigns =
      assigns
      |> assign(:remount, remount)
      |> assign(:placeholder, placeholder)
      |> assign(:pattern, pattern)
      |> assign(:shown, Calendar.format_date(assigns.value, pattern))
      |> assign(:presets, presets)
      |> assign(:has_presets, has_presets)
      |> assign(:trigger_class, cn([variants(@trigger, assigns), assigns.class]))
      |> assign(
        :content_classes,
        cn([@content, has_presets && @content_with_presets, assigns.content_class])
      )
      |> assign(:preset_class, cn([button_variants(variant: "outline", size: "sm"), "w-full"]))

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
      {@rest}
    >
      <input
        type="text"
        hidden
        id={"#{@id}-input"}
        name={@name}
        value={@value}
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
          side="bottom"
          align="start"
          side-offset="4"
          initial-focus="ui-calendar-day[tabindex='0']"
          class={@content_classes}
        >
          <div :if={@has_presets} class="grid grid-cols-2 gap-2">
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
              :for={{preset, index} <- Enum.with_index(@presets)}
              type="button"
              id={"#{@id}-preset-#{index}"}
              data-moja-preset={preset.value}
              class={@preset_class}
            >
              {render_slot(preset.slot)}
            </button>
          </div>
          <div class={@has_presets && "rounded-md border"}>
            <.calendar_element
              id={@id}
              value={@value}
              month={@month}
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
        </ui-popover-content>
      </ui-popover>
    </.sdk_root>
    """
  end
end
