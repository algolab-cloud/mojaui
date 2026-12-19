defmodule MojaUI.Components.Slider do
  @moduledoc """
  A slider that picks one number from a range.

  Class A: markup only, no JavaScript. It renders a native `<input type="range">`,
  so the arrow keys, `Home`, `End` and `PageUp`/`PageDown` move it, a touch drags
  it, a form submits it, and a screen reader announces its value with no help. The
  track and the thumb are drawn with the browser's slider pseudo-elements.

  The shape is shadcn's: a `h-1.5` rounded track in `bg-muted`, a `bg-primary`
  range up to the thumb, and a `size-4` round thumb with a `border-primary` ring.

      <.slider id="volume" name="volume" value={40} min={0} max={100} step={5} aria-label="Volume" />

  Pass `field={@form[:volume]}` and the id, name and value come from the form
  field. Inside `<.field>` the label, the description and the error text are wired
  for you:

      <.field :let={c} field={@form[:volume]} label="Volume">
        <.slider {c} min={0} max={100} />
      </.field>

  ## What it does not do

  A native range input has one thumb, so there is no two-thumb range slider, and
  it is horizontal only. Choose a range with two sliders (a minimum and a maximum).

  ## The filled part

  Firefox draws the filled part of the track itself, and keeps it under the thumb
  as it moves. Chrome and Safari have no such pseudo-element, so the filled part
  follows the value the server last rendered. In a LiveView form with `phx-change`
  that is every move of the thumb, so the two always agree; in a plain form with
  no `phx-change`, the filled part stays where the value started until the page is
  rendered again. To show the number beside the slider, render it from the same
  `phx-change` event: the browser has nothing to show the number with.

  A slider needs a name: a `<.label for={id}>`, `<.field>`, or `aria-label` in the
  attributes.

  ## Keyboard

  Pattern: Slider

  | Key | Action |
  |---|---|
  | `ArrowRight`, `ArrowUp` | Raises the value by one `step` |
  | `ArrowLeft`, `ArrowDown` | Lowers the value by one `step` |
  | `Home` | Sets the minimum |
  | `End` | Sets the maximum |
  | `PageUp`, `PageDown` | Raises or lowers the value by a larger step |
  """
  use MojaUI.Component

  @moja_ui_name "slider"

  # The class strings of the shadcn/ui new-york v4 `slider` registry item, laid
  # on a native range input: `h-1.5 rounded-full` track, `bg-primary` range, and a
  # `size-4 rounded-full border border-primary bg-white shadow-sm` thumb. WebKit
  # and Blink have no pseudo-element for the filled part, so the track there is a
  # gradient that ends at the thumb's centre (`--moja-slider-fraction`, set from
  # the value on the server); Firefox draws it with `::-moz-range-progress`.
  # The thumb's `-mt-[5px]` centres a 16 px thumb on a 6 px track. The hover halo
  # of shadcn's thumb (`ring-ring/50`) is left out with the rest of its half-opacity
  # rings.
  @base "relative block h-4 w-full cursor-pointer touch-none appearance-none bg-transparent " <>
          "select-none disabled:cursor-not-allowed disabled:opacity-50 " <>
          "[&::-webkit-slider-runnable-track]:h-1.5 " <>
          "[&::-webkit-slider-runnable-track]:rounded-full " <>
          "[&::-webkit-slider-runnable-track]:bg-[linear-gradient(to_right,var(--primary)_calc(0.5rem_+_(100%_-_1rem)_*_var(--moja-slider-fraction,0)),var(--muted)_calc(0.5rem_+_(100%_-_1rem)_*_var(--moja-slider-fraction,0)))] " <>
          "rtl:[&::-webkit-slider-runnable-track]:bg-[linear-gradient(to_left,var(--primary)_calc(0.5rem_+_(100%_-_1rem)_*_var(--moja-slider-fraction,0)),var(--muted)_calc(0.5rem_+_(100%_-_1rem)_*_var(--moja-slider-fraction,0)))] " <>
          "[&::-webkit-slider-thumb]:-mt-[5px] [&::-webkit-slider-thumb]:size-4 " <>
          "[&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:rounded-full " <>
          "[&::-webkit-slider-thumb]:border [&::-webkit-slider-thumb]:border-primary " <>
          "[&::-webkit-slider-thumb]:bg-white [&::-webkit-slider-thumb]:shadow-sm " <>
          "[&::-moz-range-track]:h-1.5 [&::-moz-range-track]:rounded-full " <>
          "[&::-moz-range-track]:bg-muted [&::-moz-range-progress]:h-1.5 " <>
          "[&::-moz-range-progress]:rounded-full [&::-moz-range-progress]:bg-primary " <>
          "[&::-moz-range-thumb]:box-border [&::-moz-range-thumb]:size-4 " <>
          "[&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:border " <>
          "[&::-moz-range-thumb]:border-solid [&::-moz-range-thumb]:border-primary " <>
          "[&::-moz-range-thumb]:bg-white [&::-moz-range-thumb]:shadow-sm"

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."

  attr :value, :any,
    doc:
      "The current number. Without it the thumb starts in the middle, as the browser's " <>
        "does. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:volume]`. Gives id, name, value and `aria-invalid`."

  attr :min, :any, default: 0
  attr :max, :any, default: 100
  attr :step, :any, default: 1
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."

  attr :rest, :global,
    include: ~w(autocomplete form list required),
    doc: "Spread on the `input`: `aria-label`, `aria-valuetext`, other `aria-*`, `phx-*`."

  def slider(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> slider()
  end

  def slider(assigns) do
    lo = number(assigns.min, 0)
    hi = number(assigns.max, 100)
    value = number(assigns[:value], (lo + hi) / 2)

    fraction =
      if hi > lo, do: Enum.min([Enum.max([(value - lo) / (hi - lo), 0.0]), 1.0]), else: 0.0

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:classes, cn([@base, assigns.class]))
      |> assign(:style, "--moja-slider-fraction: #{Float.round(fraction * 1.0, 4)}")

    ~H"""
    <input
      type="range"
      id={@id}
      name={@name}
      value={@value}
      min={@min}
      max={@max}
      step={@step}
      disabled={@disabled}
      data-slot="slider"
      class={@classes}
      style={@style}
      {@rest}
    />
    """
  end

  defp number(value, _default) when is_number(value), do: value

  defp number(value, default) when is_binary(value) do
    case Float.parse(value) do
      {number, _rest} -> number
      :error -> default
    end
  end

  defp number(_value, default), do: default

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
