defmodule MojaUI.Components.Slider do
  @moduledoc """
  A slider that picks a number from a range, or two or more numbers.

  With one number it is markup only, no JavaScript: a native `<input type="range">`, so the
  arrow keys, `Home`, `End` and `PageUp`/`PageDown` move it, a touch drags it, a
  form submits it, and a screen reader announces its value with no help. The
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

  ## Two or more handles

  Give a list and every number in it gets a handle of its own:

      <.slider id="price" name="price" value={[20, 80]} min_distance={5} aria-label="Price" />

  Each handle is a native range input too, laid over the thumb, so the keys, a
  form and a screen reader work the same way. The form gets a list: the name is
  sent as `price[]`, one value for each handle, lowest first. With `field`, give
  the form field a list. A handle stops at its neighbour, or `min_distance`
  before it.

  A small colocated hook (`phx-hook=".Slider"`) moves the thumbs and the filled
  part in the browser, and lets a press on the track take the nearest handle, so
  these sliders need an `id`. The `id` is that of the first input, for a label;
  the next ones are `<id>-2`, `<id>-3`, and the box round them is `<id>-slider`.

  `aria-label` names the group, and each handle has a name in it: "Lowest value"
  and "Highest value" when there are two. `labels` gives names of your own.

  ## Upright

  `orientation="vertical"` stands the slider up, with the lowest value at the
  bottom. It fills the height of its box and is at least 11rem tall; `class` sets
  another height (`h-60 min-h-0`).

  ## Size, colour, marks and the value

  `size` is `sm`, `default` or `lg`, `tone` the colour of the filled part. `marks` draws
  a small line at each number you give, with a text under it when you pass
  `{number, text}`; the marks do not hold the handle, `step` does. `bubble` shows the
  number at the handle: `active` while the handle has the focus, `always` all the time,
  with `suffix` after it (`"%"`), which a screen reader hears too.

  With any of these a slider is drawn like one with several handles, by the hook, so it
  needs an `id`.

  ## The filled part

  This is about the plain slider with one handle that lies flat; the others keep their
  filled part right by themselves.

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
  | `Tab` | Moves to the next handle, when there are several |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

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

  # The box, the track across it and the thumb of each size; `--thumb` is the thumb's
  # width, from which the track's ends are counted.
  @sizes %{
    "default" => %{
      flat: "h-4 [--thumb:1rem]",
      upright: "w-4 [--thumb:1rem]",
      track_flat: "inset-y-[5px]",
      track_upright: "inset-x-[5px]",
      thumb: ""
    },
    "sm" => %{
      flat: "h-3 [--thumb:0.75rem]",
      upright: "w-3 [--thumb:0.75rem]",
      track_flat: "inset-y-1",
      track_upright: "inset-x-1",
      thumb: "size-3"
    },
    "lg" => %{
      flat: "h-6 [--thumb:1.5rem]",
      upright: "w-6 [--thumb:1.5rem]",
      track_flat: "inset-y-2",
      track_upright: "inset-x-2",
      thumb: "size-6"
    }
  }

  @range_tones %{
    "primary" => "bg-primary",
    "neutral" => "bg-muted-foreground",
    "success" => "bg-success",
    "destructive" => "bg-destructive"
  }

  @thumb_tones %{
    "primary" => "",
    "neutral" => "border-muted-foreground",
    "success" => "border-success",
    "destructive" => "border-destructive"
  }

  # The number at a handle. The input next to it says the same to a screen reader.
  @bubble "pointer-events-none absolute z-10 rounded-xs bg-primary px-1.5 py-0.5 text-xs " <>
            "font-medium whitespace-nowrap text-primary-foreground tabular-nums"

  @bubble_active "scale-75 opacity-0 transition-[scale,opacity] duration-(--motion-fast) " <>
                   "ease-enter group-has-[input:focus]/thumb:scale-100 " <>
                   "group-has-[input:focus]/thumb:opacity-100"

  @thumb "absolute size-4 rounded-full border border-primary bg-white shadow-sm " <>
           "after:absolute after:-inset-1.5 has-focus-visible:outline-2 " <>
           "has-focus-visible:outline-offset-2 has-focus-visible:outline-ring"

  attr :id, :string,
    default: nil,
    doc: "Needed with several handles and with `orientation=\"vertical\"`."

  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."

  attr :value, :any,
    doc:
      "The current number, or a list of numbers for a handle each. Without it the thumb starts in the middle, as the browser's " <>
        "does. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:volume]`. Gives id, name, value and `aria-invalid`."

  attr :min, :any, default: 0
  attr :max, :any, default: 100
  attr :step, :any, default: 1
  attr :orientation, :string, default: "horizontal", values: ~w(horizontal vertical)

  attr :min_distance, :any,
    default: 0,
    doc: "The least that two neighbouring handles stay apart. Use a multiple of `step`."

  attr :labels, :list,
    default: nil,
    doc: "Names of the handles, lowest first, instead of \"Lowest value\" and \"Highest value\"."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The handle: 12 px, 16 px or 24 px, and a track to match."

  attr :tone, :string,
    default: "primary",
    values: ~w(primary neutral success destructive),
    doc: "The colour of the filled part and the handle's line."

  attr :marks, :list,
    default: [],
    doc: "Numbers to mark on the track, or `{number, text}` to write a text at the mark."

  attr :bubble, :string,
    default: "none",
    values: ~w(none active always),
    doc: "Shows the number at the handle: while it has the focus, or always."

  attr :suffix, :string, default: nil, doc: "Written after the number in the bubble, such as `%`."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."

  attr :rest, :global,
    include: ~w(autocomplete form list required),
    doc:
      "Spread on the `input`: `aria-label`, `aria-valuetext`, other `aria-*`, `phx-*`. With several handles the `aria-*` go to the group."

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

  def slider(%{value: value} = assigns) when is_list(value), do: handles(assigns, value)

  def slider(%{orientation: "vertical"} = assigns), do: handles(assigns, assigns[:value])

  def slider(%{size: size, tone: tone, marks: marks, bubble: bubble} = assigns)
      when size != "default" or tone != "primary" or marks != [] or bubble != "none",
      do: handles(assigns, assigns[:value])

  def slider(assigns) do
    lo = number(assigns.min, 0)
    hi = number(assigns.max, 100)
    value = number(assigns[:value], (lo + hi) / 2)

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:classes, cn([@base, assigns.class]))
      |> assign(:style, "--moja-slider-fraction: #{fraction(value, lo, hi)}")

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

  # One native input for each handle, invisible over a thumb of our own, so the
  # track can stand upright and hold several.
  defp handles(%{id: nil}, _value) do
    raise ArgumentError,
          "slider needs an :id when it has several handles, is vertical, or has a size, tone, marks or bubble"
  end

  defp handles(assigns, value) do
    lo = number(assigns.min, 0)
    hi = number(assigns.max, 100)
    several? = is_list(value)
    values = if several?, do: Enum.sort_by(value, &number(&1, lo)), else: [value]
    count = length(values)
    # The browser starts an input without a value in the middle; so does the bubble.
    shown = Enum.map(values, &(&1 || middle(lo, hi)))
    name = handle_name(assigns[:name], several?)
    fractions = Enum.map(values, &fraction(number(&1, (lo + hi) / 2), lo, hi))

    # `aria-invalid`, `form` and the `phx-*` of an input belong to the inputs;
    # the name and the description to the group, when there is one.
    {group_rest, input_rest} =
      if several?,
        do: Map.split_with(assigns.rest, fn {key, _value} -> group_attr?(to_string(key)) end),
        else: {%{}, assigns.rest}

    handles =
      for {{value, shown, at}, index} <-
            [values, shown, fractions] |> Enum.zip() |> Enum.with_index(1) do
        %{
          id: if(index == 1, do: assigns.id, else: "#{assigns.id}-#{index}"),
          value: value,
          text: "#{shown}#{assigns.suffix}",
          style: "--at: #{at}",
          label: if(several?, do: handle_label(assigns.labels, index, count))
        }
      end

    assigns =
      assigns
      |> assign(:several?, several?)
      |> assign(:shape, Map.fetch!(@sizes, assigns.size))
      |> assign(:range_tone, Map.fetch!(@range_tones, assigns.tone))
      |> assign(:thumb_tone, Map.fetch!(@thumb_tones, assigns.tone))
      |> assign(:mark_list, marks(assigns.marks, lo, hi))
      |> assign(:bubble_class, [@bubble, assigns.bubble == "active" && @bubble_active])
      |> assign(:vertical?, assigns.orientation == "vertical")
      |> assign(:handles, handles)
      |> assign(:name, name)
      |> assign(:input_rest, input_rest)
      |> assign(:group_rest, name_group(group_rest, several?, assigns.id))
      |> assign(
        :style,
        "--low: #{Enum.min(fractions, fn -> 0.0 end)}; --high: #{Enum.max(fractions, fn -> 0.0 end)}"
      )

    ~H"""
    <div
      id={"#{@id}-slider"}
      phx-hook=".Slider"
      role={@several? && "group"}
      data-slot="slider"
      data-orientation={@orientation}
      data-min-distance={@min_distance}
      data-disabled={@disabled}
      data-suffix={@suffix}
      class={
        cn([
          "relative block touch-none select-none",
          if(@vertical?,
            do: ["h-full min-h-44", @shape.upright],
            else: [
              "w-full",
              @shape.flat,
              @bubble == "always" && "mt-8",
              Enum.any?(@mark_list, & &1.text) && "mb-7"
            ]
          ),
          if(@disabled, do: "cursor-not-allowed opacity-50", else: "cursor-pointer"),
          @class
        ])
      }
      style={@style}
      {@group_rest}
    >
      <span
        data-slot="slider-track"
        class={[
          "absolute overflow-hidden rounded-full bg-muted",
          if(@vertical?,
            do: ["inset-y-0", @shape.track_upright],
            else: ["inset-x-0", @shape.track_flat]
          )
        ]}
      >
        <span
          data-slot="slider-range"
          class={[
            "absolute",
            @range_tone,
            if(@vertical?,
              do: "inset-x-0 top-[calc(var(--thumb)/2_+_(100%_-_var(--thumb))_*_(1_-_var(--high)))]",
              else: "inset-y-0 end-[calc(var(--thumb)/2_+_(100%_-_var(--thumb))_*_(1_-_var(--high)))]"
            ),
            range_start(@vertical?, @several?)
          ]}
        ></span>
      </span>
      <span
        :for={mark <- @mark_list}
        aria-hidden="true"
        data-slot="slider-mark"
        class={[
          "pointer-events-none absolute flex items-center gap-1 text-xs text-muted-foreground tabular-nums",
          if(@vertical?,
            do:
              "start-full ms-1 translate-y-1/2 bottom-[calc(var(--thumb)/2_+_(100%_-_var(--thumb))_*_var(--at))]",
            else:
              "top-full mt-1 -translate-x-1/2 flex-col rtl:translate-x-1/2 start-[calc(var(--thumb)/2_+_(100%_-_var(--thumb))_*_var(--at))]"
          )
        ]}
        style={mark.style}
      >
        <span class={["bg-muted-foreground", if(@vertical?, do: "h-px w-1", else: "h-1 w-px")]}></span>
        <span :if={mark.text} class="whitespace-nowrap">{mark.text}</span>
      </span>
      <span
        :for={handle <- @handles}
        data-slot="slider-thumb"
        class={[
          cn(["group/thumb", thumb(), @shape.thumb, @thumb_tone]),
          if(@vertical?,
            do: "inset-x-0 bottom-[calc((100%_-_var(--thumb))_*_var(--at))]",
            else: "inset-y-0 start-[calc((100%_-_var(--thumb))_*_var(--at))]"
          )
        ]}
        style={handle.style}
      >
        <input
          type="range"
          id={handle.id}
          name={@name}
          value={handle.value}
          min={@min}
          max={@max}
          step={@step}
          disabled={@disabled}
          aria-label={handle.label}
          aria-valuetext={@suffix && handle.text}
          aria-orientation={@vertical? && "vertical"}
          class="pointer-events-none absolute inset-0 m-0 size-full appearance-none opacity-0"
          {@input_rest}
        />
        <span
          :if={@bubble != "none"}
          aria-hidden="true"
          data-slot="slider-bubble"
          class={[
            @bubble_class,
            if(@vertical?,
              do: "end-full top-1/2 me-2 -translate-y-1/2",
              else: "start-1/2 bottom-full mb-1.5 -translate-x-1/2 rtl:translate-x-1/2"
            )
          ]}
        >{handle.text}</span>
      </span>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Slider">
      // Several handles, or an upright track. The inputs hold the values; this
      // moves the thumbs and the filled part with them, keeps each handle on its
      // side of the next, and turns a press on the track into a move of the
      // nearest handle.
      export default {
        mounted() {
          this.el.addEventListener("input", (e) => {
            this.keepOrder(e.target)
            this.sync()
          })
          this.el.addEventListener("pointerdown", (e) => this.press(e))
          this.el.addEventListener("pointermove", (e) => this.drag && this.move(e))
          for (const type of ["pointerup", "pointercancel"]) {
            this.el.addEventListener(type, () => this.release())
          }
          this.reset = (e) => e.target.contains(this.el) && setTimeout(() => this.sync())
          document.addEventListener("reset", this.reset)
          this.sync()
        },
        updated() { this.sync() },
        destroyed() { document.removeEventListener("reset", this.reset) },
        inputs() { return [...this.el.querySelectorAll("input[type=range]")] },
        part(input) {
          const min = Number(input.min), max = Number(input.max)
          return max > min ? (Number(input.value) - min) / (max - min) : 0
        },
        sync() {
          const parts = this.inputs().map((input) => {
            const part = this.part(input)
            input.parentElement.style.setProperty("--at", part)
            const text = input.value + (this.el.dataset.suffix || "")
            const bubble = input.parentElement.querySelector("[data-slot=slider-bubble]")
            if (bubble && bubble.textContent !== text) bubble.textContent = text
            if (this.el.dataset.suffix) input.setAttribute("aria-valuetext", text)
            return part
          })
          if (!parts.length) return
          this.el.style.setProperty("--low", Math.min(...parts))
          this.el.style.setProperty("--high", Math.max(...parts))
        },
        keepOrder(input) {
          const inputs = this.inputs(), i = inputs.indexOf(input)
          const apart = Number(this.el.dataset.minDistance) || 0
          const low = inputs[i - 1], high = inputs[i + 1]
          if (high && Number(input.value) > Number(high.value) - apart) input.value = Number(high.value) - apart
          if (low && Number(input.value) < Number(low.value) + apart) input.value = Number(low.value) + apart
        },
        // Where the pointer is on the track, from 0 to 1.
        at(e) {
          const box = this.el.getBoundingClientRect(), half = this.thumb() / 2
          if (this.el.dataset.orientation === "vertical") {
            return (box.bottom - half - e.clientY) / (box.height - 2 * half)
          }
          const at = (e.clientX - box.left - half) / (box.width - 2 * half)
          return getComputedStyle(this.el).direction === "rtl" ? 1 - at : at
        },
        thumb() { return this.el.querySelector("[data-slot=slider-thumb]").offsetWidth },
        press(e) {
          const inputs = this.inputs()
          if (e.button !== 0 || !inputs.length || inputs[0].disabled) return
          e.preventDefault()
          const at = this.at(e)
          const away = inputs.map((input) => Math.abs(this.part(input) - at))
          const least = Math.min(...away)
          const near = inputs.filter((_input, i) => away[i] - least < 1e-6)
          const length = Math.max(this.el.offsetWidth, this.el.offsetHeight) - this.thumb()
          // A press on a thumb takes it where it was held, so it does not jump.
          const held = least * length <= this.thumb() / 2 + 6
          this.drag = {near, from: held ? at : this.part(near[0]), shift: held ? this.part(near[0]) - at : 0}
          this.el.setPointerCapture(e.pointerId)
          this.move(e)
        },
        move(e) {
          const at = this.at(e), drag = this.drag
          if (drag.near.length > 1) {
            // Handles on the same spot: the way of the first move tells which one.
            if (at === drag.from) return
            drag.near = [at > drag.from ? drag.near.at(-1) : drag.near[0]]
          }
          const input = drag.near[0], before = input.value
          const min = Number(input.min), max = Number(input.max)
          input.focus({preventScroll: true})
          input.value = min + Math.min(1, Math.max(0, at + drag.shift)) * (max - min)
          this.keepOrder(input)
          if (input.value === before) return
          drag.moved = true
          input.dispatchEvent(new Event("input", {bubbles: true}))
        },
        release() {
          if (this.drag?.moved) this.drag.near[0].dispatchEvent(new Event("change", {bubbles: true}))
          this.drag = null
        },
      }
    </script>
    """
  end

  defp thumb, do: @thumb

  defp middle(lo, hi) do
    half = (lo + hi) / 2
    if half == trunc(half), do: trunc(half), else: half
  end

  defp marks(marks, lo, hi) do
    for mark <- marks do
      {at, text} = if is_tuple(mark), do: mark, else: {mark, nil}
      %{text: text, style: "--at: #{fraction(number(at, lo), lo, hi)}"}
    end
  end

  # With one handle the filled part starts at the end of the track.
  defp range_start(true, false), do: "bottom-0"
  defp range_start(false, false), do: "start-0"

  defp range_start(true, true),
    do: "bottom-[calc(var(--thumb)/2_+_(100%_-_var(--thumb))_*_var(--low))]"

  defp range_start(false, true),
    do: "start-[calc(var(--thumb)/2_+_(100%_-_var(--thumb))_*_var(--low))]"

  defp group_attr?("aria-invalid"), do: false
  defp group_attr?("aria-" <> _name), do: true
  defp group_attr?("data-" <> _name), do: true
  defp group_attr?(name), do: name in ~w(title dir hidden)

  defp handle_name(nil, _several?), do: nil
  defp handle_name(name, false), do: name

  defp handle_name(name, true),
    do: if(String.ends_with?(name, "[]"), do: name, else: name <> "[]")

  defp handle_label(labels, index, count) do
    cond do
      label = is_list(labels) && Enum.at(labels, index - 1) ->
        label

      count == 2 and index == 1 ->
        dgettext("moja_ui", "Lowest value")

      count == 2 ->
        dgettext("moja_ui", "Highest value")

      true ->
        dgettext("moja_ui", "Value %{number} of %{count}", number: index, count: count)
    end
  end

  # `<.field>` passes `aria-describedby`, also when it is empty, and its label has
  # the id `<id>-label`: that label names the group.
  defp name_group(rest, true, id) do
    in_field? = Map.has_key?(rest, :"aria-describedby")
    named? = rest[:"aria-label"] || rest[:"aria-labelledby"]
    if in_field? and !named?, do: Map.put(rest, :"aria-labelledby", "#{id}-label"), else: rest
  end

  defp name_group(rest, false, _id), do: rest

  defp fraction(value, lo, hi) when hi > lo,
    do: ((value - lo) / (hi - lo)) |> max(0.0) |> min(1.0) |> Float.round(4)

  defp fraction(_value, _lo, _hi), do: 0.0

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
