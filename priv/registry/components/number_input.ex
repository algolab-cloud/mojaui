defmodule MojaUI.Components.NumberInput do
  @moduledoc """
  A number field with a button to take one step down and one to take one step up.

  Markup plus a colocated hook (`.NumberInput`), no UI SDK. It follows the APG
  Spin Button pattern. The whole control is the box of `input`: `h-9`,
  `rounded-md`, a 1 px border, so it lines up with an input and a select trigger
  in one column. `size="sm"` gives `h-8`.

      <.field :let={c} field={@form[:quantity]} label="Quantity">
        <.number_input {c} min={1} max={10} />
      </.field>

  `variant` is the look of the box: `outline` (a border, the default), `filled` (a
  grey ground) or `underline` (one line below). `size` is `sm`, `default` or `lg`.
  The names are the same on `input`, `textarea`, `native_select`, `number_input`,
  `password_input` and `phone_input`, so the fields of one form can match.

  ## Why a text field

  The field is `type="text"` with `inputmode="decimal"` and `role="spinbutton"`,
  not `type="number"`. A number field draws its own spinner and changes its value
  on a mouse wheel, takes letters in Firefox, shows the value in the browser's
  locale, and returns an empty value while a person is part way through typing
  `1.`. This one keeps the typed text as typed, lets only the characters of a
  number in, sends the value with a `.` as the decimal mark, and does its own
  stepping, so a step of `0.1` never shows `0.30000000000000004`. A phone still
  shows a decimal keypad. The `min`, `max` and `step` are exposed to assistive
  technology as `aria-valuemin`, `aria-valuemax` and `aria-valuenow`.

  ## Stepping

  `min` and `max` bound the value; a step that would pass one stops at it, and
  the button that cannot go further is disabled. `step` (default `1`) is the
  size of one step; `PageUp` and `PageDown` take ten. A value typed by hand is
  kept while the person types, and on leaving the field it is held to `min`
  and `max`. An empty field steps from `0`.

  Holding a button repeats the step after a short pause.

  The value reaches the server as any text field's does: a `phx-change` on the
  form receives it after every step. The buttons are not in the tab order (the
  keys do the same), and are named by `decrease_label` and `increase_label`.

  `controls` is where the buttons are: `split` puts one at each end, `end` puts both at
  the end and the number at the start, and `none` leaves them out, for a narrow column
  where the keys are enough. `animate` lets the number move up or down a little when
  it is stepped, so the direction shows.

  ## The server owns the value

  `value` (or the form field's value) reaches the page through
  `data-moja-value` and is written to the input without an event, so there is
  no echo. After a patch the text the person has typed stays; it is replaced
  only when the server's value has changed since the last patch.

  The input has no visible text of its own. Name it with a `<.label for={id}>`
  or `<.field>`. Errors from `field` show only once the input has been used.

  ## Keyboard

  Pattern: Spin Button

  | Key | Action |
  |---|---|
  | `ArrowUp` | Raises the value by one step |
  | `ArrowDown` | Lowers the value by one step |
  | `PageUp` | Raises the value by ten steps |
  | `PageDown` | Lowers the value by ten steps |
  | `Home` | Sets the value to `min`, when there is one |
  | `End` | Sets the value to `max`, when there is one |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "number_input"
  @default_size MojaUI.default(:size, "default")

  # The box of `input`, with the text-field focus recipe on the wrapper: the
  # input inside it has no ring of its own, so the ring goes round the box.
  @styles [
    base:
      "group/number flex w-full min-w-0 items-center overflow-hidden rounded-md border " <>
        "border-input bg-transparent shadow-xs transition-[color,box-shadow] " <>
        "motion-reduce:transition-none dark:bg-input/30 " <>
        "has-[input:focus-visible]:ring-[1.5px] has-[input:focus-visible]:ring-inset " <>
        "has-[input:focus-visible]:ring-ring " <>
        "has-[input[aria-invalid=true]]:border-destructive " <>
        "has-[input[aria-invalid=true]]:ring-destructive/20 " <>
        "has-[input[aria-invalid=true]:focus-visible]:ring-destructive " <>
        "dark:has-[input[aria-invalid=true]]:ring-destructive/40 " <>
        "data-[disabled=true]:cursor-not-allowed data-[disabled=true]:opacity-50",
    variants: [
      variant: %{
        "outline" => "",
        "filled" => "border-transparent bg-muted shadow-none dark:bg-input/50",
        "underline" =>
          "rounded-b-none border-x-0 border-t-0 border-muted-foreground shadow-none dark:bg-transparent"
      },
      size: %{"default" => "h-9", "sm" => "h-8", "lg" => "h-10"}
    ],
    defaults: [variant: "outline", size: @default_size]
  ]

  @step_class "inline-flex h-full shrink-0 items-center justify-center border-input " <>
                "text-muted-foreground transition-colors select-none " <>
                "hover:bg-accent hover:text-accent-foreground motion-reduce:transition-none " <>
                "disabled:pointer-events-none disabled:opacity-50 [&_svg]:size-4"

  @button_widths %{"default" => "w-9", "sm" => "w-8", "lg" => "w-10"}

  # The place of the lower and of the raise button.
  @ends %{
    "split" => {"border-e", "border-s"},
    "end" => {"order-1 border-s", "order-2 border-s"},
    "none" => {"hidden", "hidden"}
  }

  @field_class "h-full min-w-0 flex-1 bg-transparent px-3 py-1 text-center text-base " <>
                 "tabular-nums outline-none selection:bg-primary " <>
                 "selection:text-primary-foreground placeholder:text-muted-foreground " <>
                 "disabled:pointer-events-none disabled:cursor-not-allowed md:text-sm"

  attr :id, :string,
    default: nil,
    doc:
      "The input's id, so a `<label for>` names it. Required unless `field` is given. " <>
        "The hook's element is `\"\#{id}-root\"`."

  attr :name, :string, doc: "The name the number is sent under. With `field`, it comes from it."

  attr :value, :any,
    doc: "The number the server holds: a number, a `Decimal` or text. With `field`, from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:quantity]`. Gives id, name, value and `aria-invalid`."

  attr :min, :any, default: nil, doc: "The lowest value. A number, or `nil` for none."
  attr :max, :any, default: nil, doc: "The highest value. A number, or `nil` for none."
  attr :step, :any, default: 1, doc: "The size of one step. `PageUp` and `PageDown` take ten."

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled underline),
    doc:
      "The look of the box: `outline` has a border, `filled` a grey ground and `underline` " <>
        "one line below. The same names on every text field."

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm lg),
    doc: "`default` is `h-9` (36 px), `sm` is `h-8` and `lg` is `h-10`."

  attr :controls, :string,
    default: "split",
    values: ~w(split end none),
    doc: "The buttons: one at each end, both at the end, or none."

  attr :animate, :boolean,
    default: false,
    doc: "The number moves a little up or down when it is stepped."

  attr :disabled, :boolean, default: false

  attr :decrease_label, :string,
    default: nil,
    doc: ~s(The name of the lower button. Defaults to the translated "Decrease".)

  attr :increase_label, :string,
    default: nil,
    doc: ~s(The name of the raise button. Defaults to the translated "Increase".)

  attr :class, :any, default: nil, doc: "Merged into the classes of the box, so the caller wins."

  attr :rest, :global,
    include: ~w(autocomplete autofocus form placeholder readonly required),
    doc: "Spread on the `input`: `placeholder`, `aria-*` (such as `aria-describedby`), `phx-*`."

  def number_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> number_input()
  end

  def number_input(%{id: nil}) do
    raise ArgumentError,
          "number_input needs an `id` (or a `field`), so a label can name it and the hook has an element"
  end

  def number_input(assigns) do
    text = text(assigns[:value])
    number = number(text)
    min = number(assigns.min)
    max = number(assigns.max)

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign(:text, text)
      |> assign(:number, number)
      |> assign(:at_min, number != nil and min != nil and number <= min)
      |> assign(:at_max, number != nil and max != nil and number >= max)
      |> assign(:min, min)
      |> assign(:max, max)
      |> assign(:step, number(assigns.step) || 1)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:step_class, @step_class)
      |> assign(
        :field_class,
        cn([
          @field_class,
          assigns.controls != "split" && "text-start",
          (assigns.controls != "split" and assigns.variant == "underline") && "ps-1",
          assigns.size == "lg" && "md:text-base",
          assigns.animate && "duration-(--motion-fast) ease-enter"
        ])
      )
      |> assign(:button_width, Map.fetch!(@button_widths, assigns.size))
      |> assign(:ends, Map.fetch!(@ends, assigns.controls))

    ~H"""
    <div
      id={"#{@id}-root"}
      phx-hook=".NumberInput"
      data-slot="number-input"
      data-min={@min}
      data-max={@max}
      data-step={@step}
      data-moja-value={@text}
      data-disabled={@disabled && "true"}
      data-animate={@animate}
      class={@classes}
    >
      <button
        type="button"
        tabindex="-1"
        aria-controls={@id}
        aria-label={@decrease_label || dgettext("moja_ui", "Decrease")}
        disabled={@disabled || @at_min}
        data-number-step="-1"
        class={cn([@step_class, @button_width, elem(@ends, 0)])}
      >
        <.icon name="minus" />
      </button>
      <input
        type="text"
        id={@id}
        name={@name}
        value={@text}
        disabled={@disabled}
        inputmode="decimal"
        autocomplete="off"
        role="spinbutton"
        aria-valuemin={@min}
        aria-valuemax={@max}
        aria-valuenow={@number}
        data-number-input
        class={@field_class}
        {@rest}
      />
      <button
        type="button"
        tabindex="-1"
        aria-controls={@id}
        aria-label={@increase_label || dgettext("moja_ui", "Increase")}
        disabled={@disabled || @at_max}
        data-number-step="1"
        class={cn([@step_class, @button_width, elem(@ends, 1)])}
      >
        <.icon name="plus" />
      </button>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".NumberInput">
      // One text input, two step buttons. The hook steps the number, holds it to
      // min and max, keeps the buttons and aria-valuenow in step, and tells a
      // form with a real `input` event. The server's value is written without
      // an event, so nothing echoes back.
      const HOLD_DELAY = 400;
      const HOLD_EVERY = 70;

      const parse = (text) => {
        const n = Number.parseFloat(String(text ?? "").trim());
        return Number.isFinite(n) ? n : null;
      };
      const places = (n) => (String(n).split(".")[1] || "").length;

      export default {
        mounted() {
          this.input = this.el.querySelector("[data-number-input]");
          this.down = this.el.querySelector('[data-number-step="-1"]');
          this.up = this.el.querySelector('[data-number-step="1"]');
          this.server = this.el.dataset.mojaValue || "";
          this.valid = this.input.value;
          this.sent = new Map();
          this.read();

          this.input.addEventListener("beforeinput", (e) => this.beforeInput(e));
          this.input.addEventListener("input", () => this.onInput());
          this.input.addEventListener("keydown", (e) => this.onKeydown(e));
          this.input.addEventListener("blur", () => this.commit());

          for (const [button, direction] of [
            [this.down, -1],
            [this.up, 1],
          ]) {
            // Keep the focus where it is, so a press does not blur the input.
            button.addEventListener("mousedown", (e) => e.preventDefault());
            button.addEventListener("pointerdown", (e) => {
              if (e.button !== 0 || button.disabled) return;
              e.preventDefault();
              this.hold(direction);
            });
            // A click from a keyboard or a screen reader has no pointer press.
            button.addEventListener("click", (e) => {
              if (e.detail === 0) this.step(direction);
            });
          }
          this.sync();
        },

        beforeUpdate() {
          // A patch resets an unfocused input to the server's rendering.
          this.kept = this.input.value;
        },

        updated() {
          this.read();
          const server = this.el.dataset.mojaValue || "";
          let value = this.kept ?? this.input.value;
          if (server !== this.server) {
            this.server = server;
            // The server giving back what the person just typed, after they typed on, is no news.
            if (!this.isEcho(server, value)) {
              value = server;
              this.sent.clear();
            }
          }
          if (this.input.value !== value) this.input.value = value;
          this.valid = value;
          this.sync();
        },

        destroyed() {
          this.release();
        },

        // A value this hook sent in the last few seconds, which the server now
        // returns while the field already holds something newer.
        isEcho(server, current) {
          const at = this.sent.get(server);
          return at !== undefined && Date.now() - at < 3000 && server !== current;
        },

        read() {
          this.min = parse(this.el.dataset.min);
          this.max = parse(this.el.dataset.max);
          this.size = parse(this.el.dataset.step) || 1;
        },

        // A key that is not part of a number never reaches the field.
        beforeInput(event) {
          if (event.inputType === "insertText" && event.data && /[^0-9.,-]/.test(event.data)) {
            event.preventDefault();
          }
        },

        onInput() {
          // A comma is a decimal mark in some languages; the value uses a dot.
          const typed = this.input.value.replace(",", ".");
          const negative = this.min === null || this.min < 0;
          const allowed = negative ? /^-?\d*\.?\d*$/ : /^\d*\.?\d*$/;
          if (allowed.test(typed)) {
            if (typed !== this.input.value) this.input.value = typed;
            this.valid = typed;
            this.sent.set(typed, Date.now());
          } else {
            // Not a number (two dots, a dash in the middle): put the last good text back.
            const caret = Math.max(0, (this.input.selectionStart ?? 1) - 1);
            this.input.value = this.valid;
            this.input.setSelectionRange(caret, caret);
          }
          this.sync();
        },

        onKeydown(event) {
          if (event.metaKey || event.ctrlKey || event.altKey) return;
          const keys = {
            ArrowUp: () => this.step(1),
            ArrowDown: () => this.step(-1),
            PageUp: () => this.step(10),
            PageDown: () => this.step(-10),
            Home: () => this.min !== null && this.set(this.min),
            End: () => this.max !== null && this.set(this.max),
          };
          if (event.key === "Enter") return this.commit();
          const run = keys[event.key];
          if (!run) return;
          if ((event.key === "Home" && this.min === null) || (event.key === "End" && this.max === null)) return;
          event.preventDefault();
          run();
        },

        // One step of `direction` (a multiple of the step). Returns whether the
        // value moved, so a held button knows to stop at a limit.
        step(direction) {
          const current = parse(this.input.value);
          const base = current ?? 0;
          const digits = Math.max(places(this.size), places(base));
          const next = this.clamp(Number((base + direction * this.size).toFixed(digits)));
          if (current !== null && next === current) return false;
          this.set(next);
          return true;
        },

        clamp(n) {
          if (this.min !== null && n < this.min) return this.min;
          if (this.max !== null && n > this.max) return this.max;
          return n;
        },

        // Writes a value and tells a form, as typing would.
        set(n) {
          const text = String(n);
          if (this.input.value === text) return this.sync();
          const before = parse(this.input.value);
          this.input.value = text;
          if (before !== null) this.roll(n > before ? 1 : -1);
          this.valid = text;
          this.sent.set(text, Date.now());
          this.input.dispatchEvent(new Event("input", { bubbles: true }));
          this.sync();
        },

        // The new number comes from the side it grows to. Its length is the one of
        // the class on the input, which is 0 when movement is off.
        roll(way) {
          if (!this.el.hasAttribute("data-animate")) return;
          const style = getComputedStyle(this.input);
          const duration = Number.parseFloat(style.transitionDuration) * 1000;
          if (!duration) return;
          this.rolling?.cancel();
          this.rolling = this.input.animate(
            [
              { translate: `0 ${way * 35}%`, opacity: 0.2 },
              { translate: "0 0", opacity: 1 },
            ],
            { duration, easing: style.transitionTimingFunction },
          );
        },

        // On leaving the field: hold what was typed to min and max.
        commit() {
          const text = this.input.value;
          if (text === "") return this.sync();
          const n = parse(text);
          if (n === null) {
            this.input.value = "";
            this.valid = "";
            this.input.dispatchEvent(new Event("input", { bubbles: true }));
            return this.sync();
          }
          const digits = Math.max(places(this.size), places(n));
          const held = this.clamp(Number(n.toFixed(digits)));
          if (String(held) !== text) this.set(held);
          else this.sync();
        },

        hold(direction) {
          this.release();
          this.step(direction);
          const stop = () => this.release();
          window.addEventListener("pointerup", stop);
          window.addEventListener("pointercancel", stop);
          this.stops = [["pointerup", stop], ["pointercancel", stop]];
          this.timer = setTimeout(() => {
            this.every = setInterval(() => {
              if (!this.step(direction)) this.release();
            }, HOLD_EVERY);
          }, HOLD_DELAY);
        },

        release() {
          clearTimeout(this.timer);
          clearInterval(this.every);
          (this.stops || []).forEach(([type, fn]) => window.removeEventListener(type, fn));
          this.stops = [];
        },

        // The buttons stop at the limits; aria-valuenow follows the text.
        sync() {
          const n = parse(this.input.value);
          const off = this.input.disabled;
          this.down.disabled = off || (n !== null && this.min !== null && n <= this.min);
          this.up.disabled = off || (n !== null && this.max !== null && n >= this.max);
          if (n === null) this.input.removeAttribute("aria-valuenow");
          else this.input.setAttribute("aria-valuenow", String(n));
        },
      };
    </script>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp text(nil), do: ""
  defp text(value), do: to_string(value)

  # A number, or `nil` for nothing that reads as one.
  defp number(nil), do: nil
  defp number(value) when is_number(value), do: value

  defp number(value) do
    case value |> to_string() |> String.trim() |> Float.parse() do
      {float, _rest} -> if float == Float.round(float), do: trunc(float), else: float
      :error -> nil
    end
  end
end
