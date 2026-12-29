defmodule MojaUI.Components.ColorPicker do
  @moduledoc """
  A field for a colour: an area and sliders to drag, a text field, and swatches.

  Markup and a small colocated hook, in a `popover` or in the page
  (`import "moja_ui/popover"`).

      <.field :let={c} field={@form[:accent]} label="Accent colour">
        <.color_picker {c} swatches={[{"Coral", "oklch(0.7 0.17 30)"}, {"Leaf", "oklch(0.65 0.15 150)"}]} />
      </.field>

  `variant="popover"`, the default, is a button with the colour and its text; `trigger="swatch"`
  leaves only the coloured square. `variant="inline"` puts the picker in the page.

  ## The value

  One text, in the format that is chosen: `hex`, `rgb`, `hsl` or `oklch`. With more than one of
  `formats` the person chooses among them. The text field reads all four, whichever is
  chosen, so a colour can be pasted as it is. With `alpha` there is a slider for the opacity,
  and a colour that is not opaque is written with it: `#1a2b3c80`, `rgb(26 43 60 / 50%)`.

  A value comes from the browser, so check it with `valid?/1` before you keep it or write it
  into a style. `to_hex/1` gives any of the four as hex.

  ## What to show

  `parts` lists the parts in the panel: `area`, `sliders`, `text`, `eyedropper`. With `parts={[]}` only the
  `swatches` stay, for a choice among given colours. The eyedropper takes a colour from
  anywhere on the screen. Not every browser has one; the button shows only where it is.

  `contrast` takes a second colour and shows how well text in the chosen one reads on it,
  by the numbers of the WCAG. `contrast/2` gives the same number on the server.

  ## The server owns the value

  A new value from the server moves the handles, and a drag goes on through a patch. While
  a handle is dragged the form is told about ten times a second, and once at the end. When the
  server may refuse a colour, add `data-moja-controlled`: the picker then goes back to the
  server's value if that did not change.

  The area and the sliders keep their direction in right-to-left text, as in other
  programs for colours.

  ## Keyboard

  Pattern: Slider

  | Key | Action |
  |---|---|
  | `ArrowLeft`, `ArrowRight` | In the area: less or more saturation. On a slider: one step |
  | `ArrowUp`, `ArrowDown` | In the area: more or less brightness. On a slider: one step |
  | `Shift` + an arrow key | In the area: ten steps |
  | `Home`, `End` | The least and the most saturation, or the ends of a slider |
  | `PageUp`, `PageDown` | In the area: ten steps of brightness |
  | `Enter` | In the text field: takes the colour |
  | `Escape` | Closes the popover |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.NativeSelect, only: [native_select: 1]
  import MojaUI.Components.Popover, only: [popover: 1, popover_content: 1, popover_trigger: 1]

  @moja_ui_name "color_picker"

  # The box of an input and a select: a field, not an action.
  @field_look "border-input bg-transparent transition-[color,box-shadow] hover:bg-transparent " <>
                "hover:text-foreground active:scale-100 dark:bg-input/30 dark:hover:bg-input/50"

  @formats ~w(hex rgb hsl oklch)
  @parts ~w(area sliders text eyedropper)

  # Squares behind a colour that lets the ground through. `in srgb`: Firefox draws a
  # repeating gradient of oklch colours in the wrong places.
  @checks "[background-image:repeating-conic-gradient(in_srgb,var(--muted-foreground)_0_25%,var(--background)_0_50%)] " <>
            "[background-size:8px_8px] bg-clip-padding"

  @hues "hsl(0 100% 50%), hsl(60 100% 50%), hsl(120 100% 50%), hsl(180 100% 50%), " <>
          "hsl(240 100% 50%), hsl(300 100% 50%), hsl(360 100% 50%)"

  @slider "block h-3 w-full cursor-pointer touch-none appearance-none rounded-full bg-transparent " <>
            "disabled:cursor-not-allowed " <>
            "[&::-webkit-slider-thumb]:size-5 [&::-webkit-slider-thumb]:appearance-none " <>
            "[&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:border-2 " <>
            "[&::-webkit-slider-thumb]:border-white [&::-webkit-slider-thumb]:bg-(--thumb) " <>
            "[&::-webkit-slider-thumb]:shadow-md " <>
            "[&::-moz-range-thumb]:box-border [&::-moz-range-thumb]:size-5 " <>
            "[&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:border-2 " <>
            "[&::-moz-range-thumb]:border-white [&::-moz-range-thumb]:bg-(--thumb) " <>
            "[&::-moz-range-thumb]:shadow-md"

  @panels [
    base: "flex flex-col gap-3",
    variants: [
      size: %{
        "sm" => "w-52 [--area:7rem]",
        "default" => "w-64 [--area:9.5rem]",
        "lg" => "w-80 [--area:13rem]"
      }
    ],
    defaults: [size: "default"]
  ]

  attr :id, :string,
    default: nil,
    doc: "Required unless `field` is given. The ids of the parts come from it."

  attr :name, :string, doc: "The name the colour is sent under. With `field`, it comes from it."

  attr :value, :any,
    doc:
      "The colour, as hex, `rgb()`, `hsl()` or `oklch()`. Anything else is no colour. With `field`, it comes from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:accent]`. Gives id, name, value and `aria-invalid`."

  attr :variant, :string,
    default: "popover",
    values: ~w(popover inline),
    doc: "Behind a button, or in the page."

  attr :trigger, :string,
    default: "button",
    values: ~w(button swatch),
    doc: "The button of the popover: the colour with its text, or only the coloured square."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The panel: 208, 256 or 320 px wide."

  attr :format, :string,
    default: "hex",
    values: @formats,
    doc: "How the colour is written at first."

  attr :formats, :list,
    default: nil,
    doc: "The formats to choose from. Defaults to all four; `[]` or one takes the choice away."

  attr :alpha, :boolean, default: false, doc: "Adds a slider for the opacity."

  attr :parts, :list,
    default: @parts,
    doc: "The parts of the panel: `area`, `sliders`, `text`, `eyedropper`."

  attr :swatches, :list,
    default: [],
    doc: "Colours to press: a text, or `{name, colour}`, which a screen reader reads by name."

  attr :contrast, :string,
    default: nil,
    doc: "Another colour: the panel shows how well the chosen one reads on it as text."

  attr :placeholder, :string,
    default: nil,
    doc: "On the button while there is no colour. Defaults to the translated \"Choose a colour\"."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Inside `<.field>`, its label names the picker."

  attr :side, :string, default: "bottom", values: ~w(top right bottom left)
  attr :align, :string, default: "start", values: ~w(start center end)
  attr :disabled, :boolean, default: false

  attr :on_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}` for a picker outside a form: `%{"id" => id, "value" => colour}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil, doc: "Merged onto the button, or onto the panel in the page."
  attr :rest, :global, doc: "Spread on the root: `aria-*`, `data-*`."

  def color_picker(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> color_picker()
  end

  def color_picker(%{id: nil}) do
    raise ArgumentError, "color_picker needs an `id` (or a `field`), because its hook does"
  end

  def color_picker(assigns) do
    for part <- assigns.parts, part not in @parts, do: unknown!("parts", part, @parts)

    formats =
      for format <- assigns.formats || @formats do
        if format not in @formats, do: unknown!("formats", format, @formats)
        {String.upcase(format), format}
      end

    value = if valid?(assigns[:value]), do: String.trim(assigns.value), else: ""

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign(:formats, formats)
      |> assign(:value, value)
      |> assign(:style, style(value))
      |> assign(:field_look, @field_look)
      |> assign(:checks, @checks)
      |> assign(:change, to_js(assigns.on_change, assigns.target))
      |> assign(:swatch_list, swatches(assigns.swatches))
      |> assign(:placeholder, assigns.placeholder || dgettext("moja_ui", "Choose a colour"))
      |> assign(name_group(assigns))

    ~H"""
    <div
      id={"#{@id}-picker"}
      role="group"
      phx-hook=".ColorPicker"
      data-slot="color-picker"
      data-moja-value={@value}
      data-moja-id={@id}
      data-format={@format}
      data-alpha={@alpha}
      data-disabled={@disabled}
      data-placeholder={@placeholder}
      data-contrast={@contrast && valid?(@contrast) && to_hex(@contrast)}
      data-text={contrast_texts()}
      data-on-change={@change}
      style={@style}
      class={["group/picker", if(@variant == "popover", do: "w-fit", else: @disabled && "opacity-50")]}
      {@rest}
    >
      <span id={"#{@id}-value"} phx-update="ignore" hidden>
        <%!-- No `type="hidden"`: LiveView counts such a field as used from the start, so after a
             lost connection its error would show before anyone chose. --%>
        <input
          type="text"
          id={@id}
          name={@name}
          value={@value}
          disabled={@disabled}
          autocomplete="off"
          tabindex="-1"
          hidden
        />
      </span>
      <.panel :if={@variant == "inline"} {panel_attrs(assigns)} class={@class} />
      <%!-- A disabled fieldset disables the button, which takes no such attribute itself. --%>
      <fieldset :if={@variant == "popover"} disabled={@disabled} class="contents">
        <.popover id={"#{@id}-popover"}>
          <.popover_trigger
            for={"#{@id}-popover"}
            variant="outline"
            class={[
              @field_look,
              "group-aria-invalid/picker:border-destructive",
              if(@trigger == "swatch",
                do: "size-9 p-1",
                else: "min-w-40 justify-start px-2 font-normal"
              ),
              @class
            ]}
            aria-labelledby={@trigger_labelledby && "#{@trigger_labelledby} #{@id}-text"}
            aria-describedby={@rest[:"aria-describedby"]}
          >
            <span
              aria-hidden="true"
              class={[
                "relative shrink-0 overflow-hidden rounded-xs border",
                if(@trigger == "swatch", do: "size-full", else: "size-5"),
                @checks
              ]}
            >
              <span class="absolute inset-0 bg-(--colour)"></span>
            </span>
            <span :if={!@trigger_labelledby} class="sr-only">
              {@label || dgettext("moja_ui", "Colour")}:
            </span>
            <span
              id={"#{@id}-text"}
              data-part="shown"
              class={if @trigger == "swatch", do: "sr-only", else: "truncate tabular-nums"}
            >{if @value == "", do: @placeholder, else: @value}</span>
          </.popover_trigger>
          <.popover_content for={"#{@id}-popover"} side={@side} align={@align} class="w-auto">
            <.panel {panel_attrs(assigns)} class={nil} />
          </.popover_content>
        </.popover>
      </fieldset>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ColorPicker">
      // Colours are kept as hue (0 to 360), saturation, value and opacity (0 to 1), the shape
      // of the picker. Reading and writing goes through red, green and blue from 0 to 1.
      const clamp = (v, max = 1) => Math.min(max, Math.max(0, v));
      const round = (v, places = 0) => Number(v.toFixed(places));

      function toHsv([r, g, b], before) {
        const v = Math.max(r, g, b), d = v - Math.min(r, g, b);
        const s = v ? d / v : before?.s ?? 0;
        // Grey has no hue and black no saturation: the handles stay where they were.
        let h = before?.h ?? 0;
        if (d > 1e-6) {
          h = v === r ? (g - b) / d : v === g ? 2 + (b - r) / d : 4 + (r - g) / d;
          h = (h * 60 + 360) % 360;
        }
        return { h, s, v };
      }

      function toRgb({ h, s, v }) {
        const f = (n) => {
          const k = (n + h / 60) % 6;
          return v - v * s * clamp(Math.min(k, 4 - k));
        };
        return [f(5), f(3), f(1)];
      }

      const linear = (c) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
      const gamma = (c) => (c <= 0.0031308 ? c * 12.92 : 1.055 * c ** (1 / 2.4) - 0.055);

      function toOklch(rgb) {
        const [r, g, b] = rgb.map(linear);
        const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
        const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
        const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
        const x = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
        const y = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
        const c = Math.hypot(x, y);
        const h = c < 5e-4 ? 0 : ((Math.atan2(y, x) * 180) / Math.PI + 360) % 360;
        return [0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s, c, h];
      }

      function fromOklch(light, c, h) {
        const x = c * Math.cos((h * Math.PI) / 180), y = c * Math.sin((h * Math.PI) / 180);
        const l = (light + 0.3963377774 * x + 0.2158037573 * y) ** 3;
        const m = (light - 0.1055613458 * x - 0.0638541728 * y) ** 3;
        const s = (light - 0.0894841775 * x - 1.291485548 * y) ** 3;
        return [
          4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
          -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
          -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
        ].map((v) => clamp(gamma(v)));
      }

      const fromHsl = (h, s, l) => {
        const v = l + s * Math.min(l, 1 - l);
        return toRgb({ h: ((h % 360) + 360) % 360, s: v ? 2 * (1 - l / v) : 0, v });
      };

      function toHsl(rgb) {
        const { h, s, v } = toHsv(rgb);
        const l = v * (1 - s / 2);
        return [h, l && l < 1 ? (v - l) / Math.min(l, 1 - l) : 0, l];
      }

      // `[red, green, blue, opacity]` from 0 to 1, or nothing for a text that is no colour.
      function read(text) {
        text = text.trim().toLowerCase();
        const hex = /^#?([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/.exec(text)?.[1];
        if (hex) {
          const all = hex.length < 5 ? [...hex].map((c) => c + c) : hex.match(/../g);
          const [r, g, b, a = 1] = all.map((c) => parseInt(c, 16) / 255);
          return [r, g, b, a];
        }
        const call = /^(rgb|hsl|oklch)a?\(([^()]+)\)$/.exec(text);
        const parts = call?.[2].replace("/", " ").split(/[\s,]+/).filter(Boolean) ?? [];
        if (parts.length < 3 || parts.length > 4) return;
        if (!parts.every((p) => /^[+-]?(\d+\.?\d*|\.\d+)(%|deg)?$/.test(p))) return;
        // A share of `full`: 50% of it, or the number over `whole`.
        const at = (i, whole, full = 1) =>
          clamp(parts[i].endsWith("%") ? (parseFloat(parts[i]) / 100) * full : (parseFloat(parts[i]) / whole) * full, full);
        const a = parts[3] ? at(3, 1) : 1;
        if (call[1] === "rgb") return [at(0, 255), at(1, 255), at(2, 255), a];
        if (call[1] === "hsl") return [...fromHsl(parseFloat(parts[0]), at(1, 100), at(2, 100)), a];
        return [...fromOklch(at(0, 1), at(1, 0.4, 0.4), parseFloat(parts[2])), a];
      }

      function write(color, format) {
        const rgb = toRgb(color), a = round(color.a, 2);
        const end = a < 1 ? ` / ${round(a * 100)}%)` : ")";
        if (format === "rgb") return `rgb(${rgb.map((c) => round(c * 255)).join(" ")}${end}`;
        if (format === "hsl") {
          const [h, s, l] = toHsl(rgb);
          return `hsl(${round(h, 1)} ${round(s * 100, 1)}% ${round(l * 100, 1)}%${end}`;
        }
        if (format === "oklch") {
          const [l, c, h] = toOklch(rgb);
          return `oklch(${round(l, 4)} ${round(c, 4)} ${round(h, 2)}${end}`;
        }
        const pair = (c) => round(c * 255).toString(16).padStart(2, "0");
        return "#" + rgb.map(pair).join("") + (a < 1 ? pair(a) : "");
      }

      // As in the WCAG: from 1 (the same) to 21 (black on white).
      function ratio(one, other) {
        const light = (rgb) => {
          const [r, g, b] = rgb.map(linear);
          return 0.2126 * r + 0.7152 * g + 0.0722 * b;
        };
        const [a, b] = [light(one), light(other)].sort((x, y) => y - x);
        return (a + 0.05) / (b + 0.05);
      }

      export default {
        mounted() {
          this.input = document.getElementById(this.el.dataset.mojaId);
          this.format = this.wanted = this.el.dataset.format;
          this.server = this.el.dataset.mojaValue || "";
          this.sent = new Map();
          this.adopt(this.server);

          // The fields of the panel have no name and are not the form's; it hears the hidden one.
          for (const type of ["input", "change"])
            this.el.addEventListener(type, (e) => {
              if (e.target === this.input || !e.target.dataset?.part) return;
              e.stopPropagation();
              this.heard(e.target, type);
            });
          this.el.addEventListener("keydown", (e) => this.key(e));
          this.el.addEventListener("click", (e) => this.click(e));
          this.el.addEventListener("focusout", (e) => {
            if (e.target.dataset?.part === "text") this.settle(e.target);
          });
          this.el.addEventListener("pointerdown", (e) => this.press(e));
          this.el.addEventListener("pointermove", (e) => this.held === e.pointerId && this.drag(e));
          for (const type of ["pointerup", "pointercancel", "lostpointercapture"])
            this.el.addEventListener(type, (e) => {
              if (this.held !== e.pointerId) return;
              this.held = null;
              this.tell();
              // The last colour may have been told and refused while the pointer was still down.
              this.answered();
            });
          this.reset = (e) => e.target.contains(this.el) && setTimeout(() => this.adopt(this.server));
          document.addEventListener("reset", this.reset);
          // LiveView's mark on an input goes with the server's answer to its change.
          this.answers = new MutationObserver(() => {
            if (!this.input.hasAttribute("data-phx-ref-lock")) this.waiting = false;
            this.answered();
          });
          this.answers.observe(this.input, { attributeFilter: ["data-phx-ref-lock"] });
        },

        updated() {
          this.input.disabled = "disabled" in this.el.dataset;
          if (this.wanted !== this.el.dataset.format) this.format = this.wanted = this.el.dataset.format;
          const server = this.el.dataset.mojaValue || "";
          if (server !== this.server) {
            this.server = server;
            // A colour of a moment ago, which the server gives back during a drag, is no news.
            const at = this.sent.get(server);
            const echo = this.held || (at && Date.now() - at < 3000);
            if (!echo && server !== this.input.value) return this.adopt(server);
          }
          this.render();
        },

        destroyed() {
          document.removeEventListener("reset", this.reset);
          this.answers.disconnect();
          clearTimeout(this.timer);
        },

        // The server has answered: with `data-moja-controlled` its value counts.
        answered() {
          if (this.waiting || this.held || this.timer) return;
          if (!this.el.hasAttribute("data-moja-controlled")) return;
          const server = this.el.dataset.mojaValue || "";
          if (this.input.value !== server) this.adopt(server);
        },

        part(name) {
          return this.el.querySelector(`[data-part="${name}"]`);
        },

        // The server's value, shown with no event.
        adopt(text) {
          this.sent.clear();
          const rgb = read(text);
          this.color = rgb ? { ...toHsv(rgb, this.color), a: rgb[3] } : { h: 0, s: 0, v: 1, a: 1 };
          this.empty = !rgb;
          this.input.value = rgb ? text : "";
          this.render();
        },

        // The person's colour: shown at once, told to the form now or a little later.
        choose(change, done = true) {
          if ("disabled" in this.el.dataset) return;
          this.color = { ...this.color, ...change };
          if (!("alpha" in this.el.dataset)) this.color.a = 1;
          this.empty = false;
          this.part("text")?.removeAttribute("aria-invalid");
          this.render();
          if (done) this.tell();
          else this.timer ??= setTimeout(() => this.tell(), 100);
        },

        take(text) {
          const rgb = read(text);
          if (rgb) this.choose({ ...toHsv(rgb, this.color), a: rgb[3] });
          return !!rgb;
        },

        tell() {
          clearTimeout(this.timer);
          this.timer = null;
          const value = write(this.color, this.format);
          if (this.empty || value === this.input.value) return;
          this.input.value = value;
          this.sent.set(value, Date.now());
          this.waiting = true;
          this.input.dispatchEvent(new Event("input", { bubbles: true }));
          if (!this.el.dataset.onChange) return;
          const more = { id: this.el.dataset.mojaId, value };
          const ops = JSON.parse(this.el.dataset.onChange).map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...more } }] : [op, args],
          );
          this.js().exec(JSON.stringify(ops));
        },

        render() {
          const { h, s, v, a } = this.color, rgb = toRgb(this.color);
          const text = this.empty ? "" : write(this.color, this.format);
          const solid = write({ ...this.color, a: 1 }, "rgb");
          const set = (name, value) => this.el.style.setProperty(name, value);
          set("--colour", this.empty ? "transparent" : write(this.color, "rgb"));
          set("--solid", solid);
          set("--hue", `hsl(${round(h, 1)} 100% 50%)`);
          set("--sat", round(s, 4));
          set("--bright", round(v, 4));
          const fill = (name, value, said) => {
            const el = this.part(name);
            if (!el) return;
            if (el.value !== String(value)) el.value = value;
            if (said) el.setAttribute("aria-valuetext", said);
          };
          fill("saturation", round(s * 100), `${round(s * 100)}%`);
          fill("brightness", round(v * 100), `${round(v * 100)}%`);
          fill("hue", round(h), `${round(h)}°`);
          fill("opacity", round(a * 100), `${round(a * 100)}%`);
          fill("format", this.format);
          const field = this.part("text");
          // A text that was no colour stays to be put right, until another colour is chosen.
          if (field && field !== document.activeElement && !field.ariaInvalid) field.value = text;
          const shown = this.part("shown");
          if (shown) shown.textContent = text || this.el.dataset.placeholder;
          const hex = this.empty ? "" : write(this.color, "hex");
          for (const button of this.el.querySelectorAll("[data-swatch]"))
            button.setAttribute("aria-pressed", String(button.dataset.swatch === hex));
          const dropper = this.part("eyedropper");
          if (dropper) dropper.hidden = !("EyeDropper" in window);
          this.reads(rgb, a);
        },

        // How the colour reads as text on another one.
        reads(rgb, a) {
          const hint = this.part("contrast"), other = read(this.el.dataset.contrast || "");
          if (!hint || !other) return;
          const on = rgb.map((c, i) => c * a + other[i] * (1 - a));
          const by = ratio(on, other), texts = JSON.parse(this.el.dataset.text);
          const level = by >= 7 ? "best" : by >= 4.5 ? "good" : by >= 3 ? "large" : "poor";
          hint.dataset.level = level;
          // Down, so 4.49 is not called 4.5.
          hint.querySelector("[data-ratio]").textContent = `${(Math.floor(by * 10) / 10).toFixed(1)}:1`;
          hint.querySelector("[data-level-text]").textContent = texts[level];
        },

        heard(el, type) {
          const at = Number(el.value), done = type === "change", part = el.dataset.part;
          if (part === "saturation") this.choose({ s: at / 100 }, done);
          else if (part === "brightness") this.choose({ v: at / 100 }, done);
          else if (part === "hue") this.choose({ h: at }, done);
          else if (part === "opacity") this.choose({ a: at / 100 }, done);
          else if (part === "format" && done) {
            this.format = el.value;
            const field = this.part("text");
            if (field) this.settle(field);
            this.render();
            this.tell();
          } else if (part === "text" && !done) {
            // Half a colour is not wrong yet; a whole one is taken as it is typed.
            el.removeAttribute("aria-invalid");
            this.take(el.value);
          }
        },

        // The text field is left, or Enter is pressed in it.
        settle(field) {
          if (field.value.trim() !== "" && !this.take(field.value)) {
            field.setAttribute("aria-invalid", "true");
            return;
          }
          field.removeAttribute("aria-invalid");
          field.value = this.empty ? "" : write(this.color, this.format);
        },

        key(e) {
          const part = e.target.dataset?.part;
          if (part === "text" && e.key === "Enter") {
            e.preventDefault();
            this.settle(e.target);
          }
          if (part !== "saturation" && part !== "brightness") return;
          if (e.ctrlKey || e.metaKey || e.altKey) return;
          const step = e.shiftKey ? 0.1 : 0.01, { s, v } = this.color;
          const to = {
            ArrowLeft: { s: s - step },
            ArrowRight: { s: s + step },
            ArrowUp: { v: v + step },
            ArrowDown: { v: v - step },
            Home: { s: 0 },
            End: { s: 1 },
            PageUp: { v: v + 0.1 },
            PageDown: { v: v - 0.1 },
          }[e.key];
          if (!to) return;
          e.preventDefault();
          const [axis, value] = Object.entries(to)[0];
          this.choose({ [axis]: clamp(round(value, 2)) }, false);
          // The focus is on what moved, so it is read out.
          this.part(axis === "s" ? "saturation" : "brightness").focus();
        },

        click(e) {
          const swatch = e.target.closest("[data-swatch]");
          if (swatch) this.take(swatch.dataset.swatch);
          else if (e.target.closest("[data-part=eyedropper]"))
            new window.EyeDropper().open().then(({ sRGBHex }) => this.take(sRGBHex), () => {});
        },

        press(e) {
          const area = e.target.closest("[data-part=area]");
          if (!area || e.button !== 0 || this.held || "disabled" in this.el.dataset) return;
          e.preventDefault();
          area.setPointerCapture(e.pointerId);
          this.held = e.pointerId;
          this.part("saturation").focus({ preventScroll: true });
          this.drag(e);
        },

        drag(e) {
          const box = this.part("area").getBoundingClientRect();
          const s = clamp((e.clientX - box.left) / box.width);
          this.choose({ s, v: 1 - clamp((e.clientY - box.top) / box.height) }, false);
        },
      };
    </script>
    """
  end

  attr :id, :string, required: true
  attr :size, :string, required: true
  attr :parts, :list, required: true
  attr :formats, :list, required: true
  attr :format, :string, required: true
  attr :alpha, :boolean, required: true
  attr :swatch_list, :list, required: true
  attr :contrast, :string, required: true
  attr :disabled, :boolean, required: true
  attr :value, :string, required: true
  attr :class, :any, required: true

  defp panel(assigns) do
    hsv = hsv(assigns.value)

    assigns =
      assigns
      |> assign(:hsv, hsv)
      |> assign(:checks, @checks)
      |> assign(:slider, @slider)
      |> assign(:hues, @hues)
      |> assign(:classes, cn([variants(@panels, assigns), "max-w-full", assigns.class]))

    ~H"""
    <div data-slot="color-picker-panel" class={@classes}>
      <div
        :if={"area" in @parts}
        dir="ltr"
        data-part="area"
        data-slot="color-picker-area"
        class={[
          "relative h-(--area) touch-none rounded-md bg-(--hue) select-none",
          "bg-[linear-gradient(to_top,black,transparent),linear-gradient(to_right,white,transparent)]",
          if(@disabled, do: "cursor-not-allowed", else: "cursor-crosshair")
        ]}
      >
        <span class={[
          "absolute start-[calc(var(--sat)*100%)] top-[calc((1-var(--bright))*100%)] size-5",
          "-translate-x-1/2 -translate-y-1/2 rounded-full border-2 border-white bg-(--solid) shadow-md",
          "has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-ring"
        ]}>
          <input
            type="range"
            id={"#{@id}-saturation"}
            data-part="saturation"
            min="0"
            max="100"
            value={round(@hsv.s * 100)}
            disabled={@disabled}
            aria-label={dgettext("moja_ui", "Saturation")}
            class="pointer-events-none absolute inset-0 m-0 size-full appearance-none opacity-0"
          />
          <input
            type="range"
            id={"#{@id}-brightness"}
            data-part="brightness"
            min="0"
            max="100"
            value={round(@hsv.v * 100)}
            disabled={@disabled}
            tabindex="-1"
            aria-orientation="vertical"
            aria-label={dgettext("moja_ui", "Brightness")}
            class="pointer-events-none absolute inset-0 m-0 size-full appearance-none opacity-0"
          />
        </span>
      </div>
      <div
        :if={"sliders" in @parts or "eyedropper" in @parts}
        class="flex items-center gap-3 empty:hidden"
      >
        <.button
          :if={"eyedropper" in @parts}
          id={"#{@id}-eyedropper"}
          variant="outline"
          size="icon-sm"
          label={dgettext("moja_ui", "Take a colour from the screen")}
          title={dgettext("moja_ui", "Take a colour from the screen")}
          data-part="eyedropper"
          disabled={@disabled}
          hidden
        >
          <svg
            aria-hidden="true"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
            class="size-4"
          >
            <path d="m11 7 6 6" />
            <path d="m13 9 3.6-3.6a2 2 0 0 1 2.9 0 2 2 0 0 1 0 2.9L15.9 12" />
            <path d="M13.2 9.2 5 17.4V20h2.6l8.2-8.2" />
          </svg>
        </.button>
        <div :if={"sliders" in @parts} dir="ltr" class="grid flex-1 gap-3">
          <input
            type="range"
            id={"#{@id}-hue"}
            data-part="hue"
            min="0"
            max="360"
            value={round(@hsv.h)}
            disabled={@disabled}
            aria-label={dgettext("moja_ui", "Hue")}
            class={[@slider, "[--thumb:var(--hue)]"]}
            style={"background-image: linear-gradient(to right, #{@hues})"}
          />
          <div :if={@alpha} class={["rounded-full", @checks]}>
            <input
              type="range"
              id={"#{@id}-opacity"}
              data-part="opacity"
              min="0"
              max="100"
              value={round(@hsv.a * 100)}
              disabled={@disabled}
              aria-label={dgettext("moja_ui", "Opacity")}
              class={[@slider, "[--thumb:var(--solid)]"]}
              style="background-image: linear-gradient(to right, transparent, var(--solid))"
            />
          </div>
        </div>
      </div>
      <div :if={"text" in @parts} class="flex gap-2">
        <.native_select
          :if={length(@formats) > 1}
          id={"#{@id}-format"}
          size="sm"
          options={@formats}
          value={@format}
          disabled={@disabled}
          data-part="format"
          aria-label={dgettext("moja_ui", "Format")}
          wrapper_class="w-auto shrink-0"
          class="px-2 pe-7 md:text-xs"
        />
        <.input
          id={"#{@id}-typed"}
          size="sm"
          value={@value}
          disabled={@disabled}
          data-part="text"
          phx-mounted={JS.ignore_attributes("aria-invalid")}
          dir="ltr"
          autocomplete="off"
          spellcheck="false"
          aria-label={dgettext("moja_ui", "Colour as text")}
          class="px-2 tabular-nums md:text-xs"
        />
      </div>
      <div
        :if={@swatch_list != []}
        role="group"
        aria-label={dgettext("moja_ui", "Swatches")}
        data-slot="color-picker-swatches"
        class="flex flex-wrap gap-2"
      >
        <button
          :for={swatch <- @swatch_list}
          type="button"
          aria-label={swatch.name}
          title={swatch.name}
          aria-pressed={to_string(swatch.hex == @hsv.hex)}
          data-swatch={swatch.hex}
          disabled={@disabled}
          class={[
            "relative size-6 cursor-pointer overflow-hidden rounded-sm border disabled:cursor-not-allowed",
            "transition-[scale] duration-(--motion-fast) ease-enter active:scale-(--press)",
            "aria-pressed:ring-2 aria-pressed:ring-foreground aria-pressed:ring-offset-2 " <>
              "aria-pressed:ring-offset-background aria-pressed:focus-visible:outline-offset-4",
            @checks
          ]}
        >
          <span class="absolute inset-0" style={"background: #{swatch.color}"}></span>
        </button>
      </div>
      <%!-- Room for two lines: the text comes with the colour, and must not move the rest. --%>
      <p
        :if={@contrast && valid?(@contrast)}
        data-part="contrast"
        data-slot="color-picker-contrast"
        class="group/contrast flex min-h-8 items-center gap-2 text-xs text-muted-foreground"
      >
        <span
          aria-hidden="true"
          class="grid h-6 w-8 shrink-0 place-items-center rounded-sm border text-(--colour)"
          style={"background: #{to_hex(@contrast)}"}
        >
          <%!-- Drawn letters: this sample may be hard to read, that is what it is for. --%>
          <svg
            viewBox="0 0 24 16"
            fill="none"
            stroke="currentColor"
            stroke-width="2.25"
            stroke-linecap="round"
            stroke-linejoin="round"
            class="h-3.5"
          >
            <path d="M2 14 7 2l5 12M3.8 10h6.4M22 7v7M22 10.5a3.5 3.5 0 1 1-7 0 3.5 3.5 0 0 1 7 0z" />
          </svg>
        </span>
        <span data-ratio class="text-foreground tabular-nums"></span>
        <.icon
          name="check"
          class="size-3.5 text-success group-data-[level=large]/contrast:hidden group-data-[level=poor]/contrast:hidden"
        />
        <.icon
          name="triangle-alert"
          class="size-3.5 text-warning group-data-[level=best]/contrast:hidden group-data-[level=good]/contrast:hidden"
        />
        <span data-level-text></span>
      </p>
    </div>
    """
  end

  defp panel_attrs(assigns) do
    Map.take(
      assigns,
      ~w(id size parts formats format alpha swatch_list contrast disabled value)a
    )
  end

  defp contrast_texts do
    JSON.encode!(%{
      best: dgettext("moja_ui", "Very easy to read"),
      good: dgettext("moja_ui", "Easy to read"),
      large: dgettext("moja_ui", "Only for large text"),
      poor: dgettext("moja_ui", "Hard to read")
    })
  end

  # The first look, before the hook runs.
  defp style(value) do
    %{h: h, s: s, v: v, hex: hex} = hsv(value)

    "--colour: #{hex || "transparent"}; --solid: #{if hex, do: String.slice(hex, 0, 7), else: "white"}; " <>
      "--hue: hsl(#{Float.round(h / 1, 1)} 100% 50%); --sat: #{Float.round(s / 1, 4)}; " <>
      "--bright: #{Float.round(v / 1, 4)}"
  end

  defp hsv(text) do
    case parse(text) do
      {:ok, {r, g, b, a}} ->
        v = Enum.max([r, g, b])
        d = v - Enum.min([r, g, b])

        h =
          cond do
            d < 1.0e-6 -> 0.0
            v == r -> 60 * (g - b) / d
            v == g -> 60 * (2 + (b - r) / d)
            true -> 60 * (4 + (r - g) / d)
          end

        %{
          h: if(h < 0, do: h + 360, else: h),
          s: if(v > 0, do: d / v, else: 0.0),
          v: v,
          a: a,
          hex: to_hex(text)
        }

      :error ->
        %{h: 0.0, s: 0.0, v: 1.0, a: 1.0, hex: nil}
    end
  end

  defp swatches(list) do
    for swatch <- list do
      {name, color} = if is_tuple(swatch), do: swatch, else: {swatch, swatch}

      hex =
        to_hex(color) ||
          raise ArgumentError, "color_picker: the swatch #{inspect(swatch)} is not a colour"

      %{name: name, color: hex, hex: hex}
    end
  end

  @doc "Whether a text is a colour that the picker reads: hex, `rgb()`, `hsl()` or `oklch()`."
  @spec valid?(term()) :: boolean()
  def valid?(text), do: parse(text) != :error

  @doc """
  A colour in any of the four formats as `#rrggbb`, or `#rrggbbaa` when it is not opaque.
  `nil` for a text that is no colour.
  """
  @spec to_hex(term()) :: String.t() | nil
  def to_hex(text) do
    with {:ok, {r, g, b, a}} <- parse(text) do
      opacity = round(a * 255)
      channels = if opacity == 255, do: [r, g, b], else: [r, g, b, a]

      "#" <>
        Enum.map_join(channels, fn channel ->
          (channel * 255)
          |> round()
          |> Integer.to_string(16)
          |> String.downcase()
          |> String.pad_leading(2, "0")
        end)
    else
      :error -> nil
    end
  end

  @doc """
  How far apart two colours are in light, from 1 (the same) to 21 (black on white), as the
  WCAG counts it. Text needs 4.5, large text 3. A colour that is not opaque counts as it
  looks on the second one.
  """
  @spec contrast(String.t(), String.t()) :: float()
  def contrast(color, on) do
    with {:ok, {r, g, b, a}} <- parse(color), {:ok, {x, y, z, _opacity}} <- parse(on) do
      mix = fn one, other -> one * a + other * (1 - a) end
      lights = [light({mix.(r, x), mix.(g, y), mix.(b, z)}), light({x, y, z})]
      (Enum.max(lights) + 0.05) / (Enum.min(lights) + 0.05)
    else
      :error -> raise ArgumentError, "contrast/2 needs two colours"
    end
  end

  defp light({r, g, b}), do: 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)

  defp linear(c) when c <= 0.04045, do: c / 12.92
  defp linear(c), do: :math.pow((c + 0.055) / 1.055, 2.4)

  # Red, green, blue and opacity from 0 to 1. The hook reads the same texts.
  defp parse(text) when is_binary(text) and byte_size(text) < 100 do
    text = text |> String.trim() |> String.downcase()

    case Regex.run(~r/\A(rgb|hsl|oklch)a?\(([^()]+)\)\z/, text) do
      [_, space, inner] -> parse(space, inner |> String.replace("/", " ", global: false))
      nil -> parse_hex(String.replace_prefix(text, "#", ""))
    end
  end

  defp parse(_text), do: :error

  defp parse(space, inner) do
    parts = String.split(inner, ~r/[\s,]+/, trim: true)

    if length(parts) in 3..4 and
         Enum.all?(parts, &(&1 =~ ~r/\A[+-]?(\d+\.?\d*|\.\d+)(%|deg)?\z/)) do
      [x, y, z | rest] = parts
      a = if rest == [], do: 1.0, else: part(hd(rest), 1)
      {r, g, b} = to_rgb(space, x, y, z)
      {:ok, {r, g, b, a}}
    else
      :error
    end
  end

  defp parse_hex(hex) do
    if hex =~ ~r/\A([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})\z/ do
      size = if byte_size(hex) < 5, do: 1, else: 2

      channels =
        for <<channel::binary-size(^size) <- hex>> do
          String.to_integer(if(size == 1, do: channel <> channel, else: channel), 16) / 255
        end

      {:ok, List.to_tuple(Enum.take(channels ++ [1.0], 4))}
    else
      :error
    end
  end

  defp to_rgb("rgb", r, g, b), do: {part(r, 255), part(g, 255), part(b, 255)}

  defp to_rgb("hsl", h, s, l) do
    {s, l} = {part(s, 100), part(l, 100)}
    turn = number(h) / 30
    a = s * min(l, 1 - l)

    f = fn n ->
      k = :math.fmod(:math.fmod(n + turn, 12) + 12, 12)
      l - a * max(-1.0, min(min(k - 3, 9 - k), 1.0))
    end

    {f.(0), f.(8), f.(4)}
  end

  defp to_rgb("oklch", light, chroma, h) do
    light = part(light, 1)
    chroma = part(chroma, 0.4) * 0.4
    x = chroma * :math.cos(number(h) * :math.pi() / 180)
    y = chroma * :math.sin(number(h) * :math.pi() / 180)
    l = cube(light + 0.3963377774 * x + 0.2158037573 * y)
    m = cube(light - 0.1055613458 * x - 0.0638541728 * y)
    s = cube(light - 0.0894841775 * x - 1.291485548 * y)

    {gamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
     gamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
     gamma(-0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s)}
  end

  # A percentage, or a number over `whole`, from 0 to 1.
  defp part(text, whole) do
    share = if String.ends_with?(text, "%"), do: number(text) / 100, else: number(text) / whole
    share |> max(0.0) |> min(1.0)
  end

  defp number(text) do
    {number, _rest} =
      text
      |> String.replace_prefix("+", "")
      |> String.replace(~r/\A(-?)\./, "\\g{1}0.")
      |> Float.parse()

    number
  end

  defp cube(x), do: x * x * x

  defp gamma(c) when c <= 0.0031308, do: max(c * 12.92, 0.0)
  defp gamma(c), do: min(1.055 * :math.pow(c, 1 / 2.4) - 0.055, 1.0)

  # `<.field>` passes `aria-describedby`, also when it is empty, and its label has
  # the id `<id>-label`: that label names the group and the button.
  defp name_group(%{rest: rest} = assigns) do
    named = rest[:"aria-labelledby"]

    cond do
      assigns.label ->
        %{rest: Map.put(rest, :"aria-label", assigns.label), trigger_labelledby: nil}

      named ->
        %{trigger_labelledby: named}

      Map.has_key?(rest, :"aria-describedby") ->
        by = "#{assigns.id}-label"
        %{rest: Map.put(rest, :"aria-labelledby", by), trigger_labelledby: by}

      true ->
        %{
          rest: Map.put_new(rest, :"aria-label", dgettext("moja_ui", "Colour")),
          trigger_labelledby: nil
        }
    end
  end

  defp unknown!(attribute, value, allowed) do
    raise ArgumentError,
          "color_picker: #{attribute} has #{inspect(value)}, which is none of #{Enum.join(allowed, ", ")}"
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil), do: JS.push(event)
  defp to_js(event, target), do: JS.push(event, target: target)
end
