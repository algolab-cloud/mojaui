defmodule MojaUI.Components.DateInput do
  @moduledoc """
  A date typed by its parts, day first, with a calendar beside it when wanted.

  Class C through what it holds: the parts are `time_input`'s (a colocated hook,
  APG spin buttons), and `calendar` adds a button that opens `calendar` in a
  `popover`. The box is `input`'s: `h-9`, `rounded-md`, a 1 px border.

      <.field :let={c} field={@form[:born_on]} label="Date of birth">
        <.date_input {c} calendar />
      </.field>

  For a field that is only a calendar, use `date_picker`.

  ## The order of the parts

  The order follows the page's language: the translated pattern
  `"{day}/{month}/{year}"` puts the day first, and a translation may move the
  three around. `order="mdy"` or `"ymd"` chooses it for one field.

  ## What the server receives

  The value is the ISO date (`"2026-12-22"`), carried by an `<input hidden>`
  with the field's name, so `phx-change` and submit receive it, and
  `Phoenix.LiveViewTest`'s `form/3` can set it. A date that is unfinished, does
  not exist, or is outside `min` and `max` is sent as `""`. The control then says
  what is wrong under the box and marks itself invalid for the browser, so the
  form is not submitted with it.

  A date can also be pasted, as `"2026-12-22"` or day, month and year.

  ## Names

  The box is a group named by `"<id>-label"` (the label `<.field>` renders, or
  the `label` attribute, which is rendered visually hidden). The first part has
  the `id` you give, so a `<label for>` focuses it. Each part is named "Day",
  "Month" or "Year".

  ## Keyboard

  Pattern: Spin Button

  | Key | Action |
  |---|---|
  | `ArrowUp`, `ArrowDown` | Raises or lowers the part by one, going round at the end |
  | `ArrowLeft`, `ArrowRight` | Moves to the previous or the next part |
  | `Home`, `End` | Sets the part to its lowest or highest value |
  | `0` to `9` | Types the part, and moves on when it is complete |
  | `/` | Moves to the next part |
  | `Backspace` | Removes the last digit; in an empty part, moves to the previous one |
  | `Delete` | Empties the part |
  | `Enter`, `Space` | On the calendar button: opens the calendar; on a day: chooses it |
  | `Escape` | Closes the calendar and returns focus to its button |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.TimeInput, only: [segments: 1]
  import MojaUI.Components.Calendar, only: [calendar: 1]
  import MojaUI.Components.Popover
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "date_input"
  @default_size MojaUI.default(:size, "default")

  attr :id, :string,
    default: nil,
    doc:
      "The id of the first part, so a `<label for>` focuses it. Required unless `field` is given."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:born_on]`): gives the id, name, value and errors."

  attr :name, :string, default: nil, doc: "The name the value is sent under."

  attr :value, :any, default: nil, doc: ~s|The date: `"2026-12-22"` or a `Date`; `nil` for none.|
  attr :min, :any, default: nil, doc: "The earliest date."
  attr :max, :any, default: nil, doc: "The latest date."

  attr :order, :string,
    default: nil,
    values: [nil, "dmy", "mdy", "ymd"],
    doc: "The order of the parts. Defaults to the page language's, day first."

  attr :calendar, :boolean, default: false, doc: "Adds a button that opens a calendar."

  attr :caption, :string,
    default: "dropdown",
    values: ~w(label dropdown),
    doc: "The calendar's caption, as on `calendar`."

  attr :size, :string, default: @default_size, values: ~w(default sm)
  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false

  attr :label, :string,
    default: nil,
    doc: "The group's name when no `<.field>` or visible label names it. Not shown."

  attr :class, :any, default: nil, doc: "Merged into the classes of the box."

  attr :rest, :global, doc: "Spread on the wrapper, except `aria-describedby` and `aria-invalid`."

  def date_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field.value, else: assigns.value))
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> date_input()
  end

  def date_input(%{id: nil}) do
    raise ArgumentError, "date_input needs an `id` (or a `field`), so its parts can be named"
  end

  def date_input(assigns) do
    value = date(assigns.value)
    min = date(assigns.min)
    max = date(assigns.max)
    order = assigns.order || order(dgettext("moja_ui", "{day}/{month}/{year}"))

    all = %{
      "d" => %{
        part: "day",
        label: dgettext("moja_ui", "Day"),
        placeholder: dgettext("moja_ui", "dd"),
        text: value && pad(value.day),
        number: value && value.day,
        min: 1,
        max: 31,
        width: "w-8"
      },
      "m" => %{
        part: "month",
        label: dgettext("moja_ui", "Month"),
        placeholder: dgettext("moja_ui", "mm"),
        text: value && pad(value.month),
        number: value && value.month,
        min: 1,
        max: 12,
        width: "w-8"
      },
      "y" => %{
        part: "year",
        label: dgettext("moja_ui", "Year"),
        placeholder: dgettext("moja_ui", "yyyy"),
        text: value && Integer.to_string(value.year),
        number: value && value.year,
        min: 1,
        max: 9999,
        width: "w-14"
      }
    }

    parts =
      order
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.map(fn {letter, index} ->
        Map.put(all[letter], :separator, if(index > 0, do: "/"))
      end)

    messages = %{
      incomplete: dgettext("moja_ui", "Finish the date."),
      impossible: dgettext("moja_ui", "That date does not exist."),
      low: min && dgettext("moja_ui", "Choose %{date} or later.", date: show(min, order)),
      high: max && dgettext("moja_ui", "Choose %{date} or earlier.", date: show(max, order))
    }

    assigns =
      assigns
      |> assign(:value, value && Date.to_iso8601(value))
      |> assign(:min, min && Date.to_iso8601(min))
      |> assign(:max, max && Date.to_iso8601(max))
      |> assign(:parts, parts)
      |> assign(:messages, messages)

    ~H"""
    <.segments
      id={@id}
      kind="date"
      name={@name}
      value={@value}
      parts={@parts}
      min={@min}
      max={@max}
      messages={@messages}
      size={@size}
      disabled={@disabled}
      required={@required}
      label={@label}
      class={@class}
      rest={@rest}
    >
      <:addon :if={@calendar}>
        <.popover id={"#{@id}-picker"} data-segments-picker>
          <.popover_trigger
            for={"#{@id}-picker"}
            variant="ghost"
            size="icon-sm"
            label={dgettext("moja_ui", "Choose a date")}
            {%{disabled: @disabled}}
            class={["shrink-0 text-muted-foreground", @size == "sm" && "size-7"]}
          >
            <.icon name="calendar" />
          </.popover_trigger>
          <.popover_content
            for={"#{@id}-picker"}
            align="end"
            class="w-auto p-0"
            aria-label={dgettext("moja_ui", "Choose a date")}
            {%{"initial-focus" => "ui-calendar-day[tabindex='0']"}}
          >
            <.calendar
              id={"#{@id}-calendar"}
              value={@value}
              min={@min}
              max={@max}
              caption={@caption}
            />
          </.popover_content>
        </.popover>
      </:addon>
    </.segments>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  # "dmy" from the translated pattern.
  defp order(pattern) do
    ["day", "month", "year"]
    |> Enum.sort_by(fn part ->
      case :binary.match(pattern, "{#{part}}") do
        {at, _} -> at
        :nomatch -> 99
      end
    end)
    |> Enum.map_join(&String.first/1)
  end

  # A `Date`, or `nil` for nothing that reads as one.
  defp date(%Date{} = date), do: date

  defp date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      {:error, _} -> nil
    end
  end

  defp date(_value), do: nil

  defp pad(number), do: number |> Integer.to_string() |> String.pad_leading(2, "0")

  # A date in the order the parts are typed, for the messages.
  defp show(date, order) do
    order
    |> String.graphemes()
    |> Enum.map_join("/", fn
      "d" -> pad(date.day)
      "m" -> pad(date.month)
      "y" -> Integer.to_string(date.year)
    end)
  end
end
