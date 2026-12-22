defmodule MojaUI.Components.TimeInput do
  @moduledoc """
  A time typed by its parts: the hour, the minute and, on a 12 hour clock, AM or PM.

  Class B: markup plus a colocated hook (`.Segments`), no UI SDK. Each part is a
  small text field that reads as an APG spin button, and the parts sit in one box
  like `input`'s: `h-9`, `rounded-md`, a 1 px border.

      <.field :let={c} field={@form[:opens_at]} label="Opens at">
        <.time_input {c} min="08:00" max="18:00" minute_step={15} />
      </.field>

  `hour_cycle="24"` (the default) or `"12"` chooses the clock. The value is
  always the 24 hour `"HH:MM"`, whatever the clock. `value`, `min` and `max`
  take that text or a `Time`.

  ## What the server receives

  The value is carried by an `<input hidden>` with the field's name, so
  `phx-change` and submit receive it, and `Phoenix.LiveViewTest`'s `form/3` can
  set it. A time that is unfinished, or earlier than `min` or later than `max`,
  is sent as `""`. The control then says what is wrong under the box and marks
  itself invalid for the browser, so the form is not submitted with it.

  `minute_step` is the step of the minute's arrow keys; a typed minute that is
  not on a step moves to the nearest one when the minute is left.

  ## Names

  The box is a group named by `"<id>-label"` (the label `<.field>` renders, or
  the `label` attribute, which is rendered visually hidden). The first part has
  the `id` you give, so a `<label for>` focuses it. Each part is named "Hour",
  "Minute" or "AM or PM".

  ## The server owns the value

  `value` reaches the page through `data-moja-value` and is written into the
  parts without an event, so there is no echo. The parts are otherwise left
  alone by patches, so what a person typed stays.

  ## Keyboard

  Pattern: Spin Button

  | Key | Action |
  |---|---|
  | `ArrowUp`, `ArrowDown` | Raises or lowers the part by one step, going round at the end |
  | `ArrowLeft`, `ArrowRight` | Moves to the previous or the next part |
  | `Home`, `End` | Sets the part to its lowest or highest value |
  | `0` to `9` | Types the part, and moves on when it is complete |
  | `A`, `P` | On a 12 hour clock: AM or PM |
  | `:` | Moves to the next part |
  | `Backspace` | Removes the last digit; in an empty part, moves to the previous one |
  | `Delete` | Empties the part |
  | `Tab` | Moves to the next part, then on |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "time_input"
  @default_size MojaUI.default(:size, "default")

  @box [
    base:
      "flex w-full min-w-0 items-center justify-between gap-1 rounded-md border border-input " <>
        "bg-transparent ps-2 pe-1 text-base shadow-xs transition-[color,box-shadow] md:text-sm " <>
        "motion-reduce:transition-none dark:bg-input/30 " <>
        "has-[input:focus-visible]:ring-[1.5px] has-[input:focus-visible]:ring-inset " <>
        "has-[input:focus-visible]:ring-ring " <>
        "has-[input[aria-invalid=true]]:border-destructive " <>
        "has-[input[aria-invalid=true]]:ring-destructive/20 " <>
        "has-[input[aria-invalid=true]:focus-visible]:ring-destructive " <>
        "dark:has-[input[aria-invalid=true]]:ring-destructive/40 " <>
        "data-[disabled=true]:cursor-not-allowed data-[disabled=true]:opacity-50",
    variants: [size: %{"default" => "h-9", "sm" => "h-8"}],
    defaults: [size: @default_size]
  ]

  @segment_class "col-start-1 row-start-1 h-6 w-0 min-w-full rounded-sm bg-transparent px-0.5 py-0 " <>
                   "text-center tabular-nums caret-transparent " <>
                   "outline-none selection:bg-transparent placeholder:text-muted-foreground " <>
                   "focus:bg-accent focus:text-accent-foreground " <>
                   "focus:placeholder:text-accent-foreground disabled:cursor-not-allowed"

  attr :id, :string,
    default: nil,
    doc:
      "The id of the first part, so a `<label for>` focuses it. Required unless `field` is given."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:opens_at]`): gives the id, name, value and errors."

  attr :name, :string, default: nil, doc: "The name the value is sent under."

  attr :value, :any,
    default: nil,
    doc: ~s|The time: `"14:30"` or a `Time`; `nil` for none.|

  attr :hour_cycle, :string, default: "24", values: ~w(24 12), doc: "The clock the parts show."

  attr :minute_step, :integer,
    default: 1,
    doc: "Minutes one arrow press moves, from 1 to 30. A typed minute rounds to it."

  attr :min, :any, default: nil, doc: ~s|The earliest time, `"HH:MM"` or a `Time`.|
  attr :max, :any, default: nil, doc: ~s|The latest time, `"HH:MM"` or a `Time`.|
  attr :size, :string, default: @default_size, values: ~w(default sm)
  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false

  attr :label, :string,
    default: nil,
    doc: "The group's name when no `<.field>` or visible label names it. Not shown."

  attr :class, :any, default: nil, doc: "Merged into the classes of the box."

  attr :rest, :global, doc: "Spread on the wrapper, except `aria-describedby` and `aria-invalid`."

  def time_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field.value, else: assigns.value))
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> time_input()
  end

  def time_input(%{id: nil}) do
    raise ArgumentError, "time_input needs an `id` (or a `field`), so its parts can be named"
  end

  def time_input(assigns) do
    cycle = assigns.hour_cycle
    value = time(assigns.value)
    min = time(assigns.min)
    max = time(assigns.max)
    step = assigns.minute_step |> max(1) |> min(30)
    {hour, minute} = if value, do: split(value), else: {nil, nil}

    shown_hour =
      cond do
        is_nil(hour) -> nil
        cycle == "12" -> rem(hour + 11, 12) + 1
        true -> hour
      end

    parts = [
      %{
        part: "hour",
        label: dgettext("moja_ui", "Hour"),
        placeholder: "--",
        text: pad(shown_hour),
        number: shown_hour,
        min: if(cycle == "12", do: 1, else: 0),
        max: if(cycle == "12", do: 12, else: 23),
        separator: nil
      },
      %{
        part: "minute",
        label: dgettext("moja_ui", "Minute"),
        placeholder: "--",
        text: pad(minute),
        number: minute,
        min: 0,
        max: 59,
        separator: ":"
      }
    ]

    parts =
      if cycle == "12" do
        period = hour && if(hour < 12, do: 0, else: 1)

        parts ++
          [
            %{
              part: "period",
              label: dgettext("moja_ui", "AM or PM"),
              placeholder: "--",
              text: period && Enum.at(periods(), period),
              number: period,
              min: 0,
              max: 1,
              separator: nil
            }
          ]
      else
        parts
      end

    messages = %{
      incomplete: dgettext("moja_ui", "Finish the time."),
      low:
        min &&
          dgettext("moja_ui", "Choose %{time} or later.", time: show(min, cycle)),
      high:
        max &&
          dgettext("moja_ui", "Choose %{time} or earlier.", time: show(max, cycle))
    }

    assigns =
      assigns
      |> assign(:value, value)
      |> assign(:min, min)
      |> assign(:max, max)
      |> assign(:step, step)
      |> assign(:parts, parts)
      |> assign(:messages, messages)
      |> assign(:periods, periods())

    ~H"""
    <.segments
      id={@id}
      kind="time"
      name={@name}
      value={@value}
      parts={@parts}
      min={@min}
      max={@max}
      step={@step}
      cycle={@hour_cycle}
      periods={@periods}
      messages={@messages}
      size={@size}
      disabled={@disabled}
      required={@required}
      label={@label}
      class={@class}
      rest={@rest}
    />
    """
  end

  @doc false
  # The box of parts and its hook, shared with `date_input`: a `kind` of "time"
  # or "date" says how the parts make one value.
  attr :id, :string, required: true
  attr :kind, :string, required: true
  attr :name, :string, default: nil
  attr :value, :string, default: nil
  attr :parts, :list, required: true
  attr :min, :string, default: nil
  attr :max, :string, default: nil
  attr :step, :integer, default: 1
  attr :cycle, :string, default: nil
  attr :periods, :list, default: []
  attr :messages, :map, required: true
  attr :size, :string, default: "default"
  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false
  attr :label, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :map, default: %{}
  slot :addon

  def segments(assigns) do
    {aria, rest} = Map.split(assigns.rest, [:"aria-describedby", :"aria-invalid"])

    # What is inside the ignored box: a change mounts it again.
    remount =
      {assigns.name, assigns.kind, assigns.cycle, assigns.required,
       Enum.map(assigns.parts, &{&1.part, &1.label, &1.placeholder})}

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:describedby, aria[:"aria-describedby"])
      |> assign(:invalid, aria[:"aria-invalid"] in ["true", true])
      |> assign(:box_class, cn([variants(@box, assigns), assigns.class]))
      |> assign(:segment_class, @segment_class)
      |> assign(:parts_id, "#{assigns.id}-parts-#{:erlang.phash2(remount)}")

    ~H"""
    <div
      id={"#{@id}-root"}
      phx-hook=".Segments"
      data-slot={"#{@kind}-input"}
      data-kind={@kind}
      data-moja-value={@value}
      data-min={@min}
      data-max={@max}
      data-step={@step}
      data-cycle={@cycle}
      data-periods={JSON.encode!(@periods)}
      data-messages={JSON.encode!(@messages)}
      data-disabled={@disabled && "true"}
      data-invalid={@invalid && "true"}
      data-describedby={@describedby}
      class="grid w-full gap-1.5"
      {@rest}
    >
      <span :if={@label} id={"#{@id}-label"} class="sr-only">{@label}</span>
      <div
        role="group"
        aria-labelledby={"#{@id}-label"}
        data-segments-box
        data-disabled={@disabled && "true"}
        class={@box_class}
      >
        <div id={@parts_id} phx-update="ignore" dir="ltr" class="flex min-w-0 items-center">
          <%= for {part, index} <- Enum.with_index(@parts) do %>
            <span
              :if={part.separator}
              data-separator
              aria-hidden="true"
              class="px-1 text-muted-foreground"
            >
              {part.separator}
            </span>
            <span class={["inline-grid tabular-nums", part.part == "period" && "ms-1.5"]}>
              <%!-- It gives the part its width, so it holds no space of the template. --%>
              <span
                aria-hidden="true"
                class="invisible col-start-1 row-start-1 h-0 px-0.5 whitespace-pre"
                phx-no-format
              >{part.text || part.placeholder}</span>
              <input
                type="text"
                id={if index == 0, do: @id, else: "#{@id}-#{part.part}"}
                role="spinbutton"
                inputmode={if part.part == "period", do: "text", else: "numeric"}
                autocomplete="off"
                spellcheck="false"
                size="1"
                value={part.text}
                placeholder={part.placeholder}
                aria-label={part.label}
                aria-valuemin={part.min}
                aria-valuemax={part.max}
                aria-valuenow={part.number}
                aria-valuetext={part.text || part.placeholder}
                aria-describedby={@describedby}
                aria-invalid={@invalid && "true"}
                required={@required}
                disabled={@disabled}
                data-part={part.part}
                class={@segment_class}
              />
            </span>
          <% end %>
          <input
            type="text"
            hidden
            id={"#{@id}-value"}
            name={@name}
            value={@value}
            disabled={@disabled}
            data-segments-value
          />
        </div>
        {render_slot(@addon)}
      </div>
      <p
        id={"#{@id}-problem"}
        phx-update="ignore"
        hidden
        class="text-sm text-destructive"
        aria-live="polite"
      >
      </p>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Segments">
      // Parts of a time or a date, one text field each. The hook holds the
      // numbers, types and steps them, makes one canonical value ("14:30",
      // "2026-12-22"), and puts it in the hidden input with a real `input`
      // event. The parts are outside LiveView's patches; the server's value and
      // state arrive as data attributes on the root.
      const pad = (n, width) => String(n).padStart(width, "0");
      const daysIn = (year, month) => new Date(Date.UTC(2000 + (year % 400), month, 0)).getUTCDate();
      const WIDTH = { year: 4 };

      export default {
        mounted() {
          this.sent = new Map();
          this.buffer = "";
          this.left = false;
          this.server = this.el.dataset.mojaValue || "";
          this.load(this.server);

          this.el.addEventListener("keydown", (e) => this.onKeydown(e));
          this.el.addEventListener("beforeinput", (e) => this.onBeforeInput(e));
          this.el.addEventListener("paste", (e) => this.onPaste(e));
          // The parts have no name: their own events stay inside, so a form
          // hears only the hidden value.
          for (const type of ["input", "change"]) {
            this.el.addEventListener(type, (e) => {
              if (e.target.matches("[data-part]")) {
                e.stopPropagation();
                if (type === "input") this.reread(e.target);
              }
            });
          }
          this.el.addEventListener("focusin", (e) => {
            if (!e.target.matches("[data-part]")) return;
            this.buffer = "";
            e.target.select();
          });
          this.el.addEventListener("focusout", (e) => {
            if (e.target.matches("[data-part]")) this.settle(e.target);
            if (!this.el.contains(e.relatedTarget)) this.leave();
          });
          // A press on the box, not on a part, starts at the first empty one.
          this.el.addEventListener("pointerdown", (e) => {
            if (e.target.closest("input, button, ui-popover-content")) return;
            if (!e.target.closest("[data-segments-box]")) return;
            e.preventDefault();
            const parts = this.parts();
            (parts.find((p) => p.value === "") || parts[0])?.focus();
          });
          // The calendar beside a date: it speaks MojaUI's events, not UI SDK's.
          this.el.addEventListener("moja:change", (e) => this.onPicked(e));
          this.el.addEventListener("moja:open-change", (e) => this.onOpen(e));
          this.watchPresses();
          this.sync();
        },

        // The line with the reason moves what is under the box. Shown while a
        // button there is still pressed, it would take the button from under
        // the pointer, so it waits for the press to end.
        leave() {
          const show = () => {
            this.left = true;
            this.sync();
          };
          if (!this.pressing) return show();
          window.addEventListener("pointerup", () => setTimeout(show), { once: true });
        },

        // A submit the browser refused: say why, and go to the box.
        refuse(input) {
          this.left = true;
          this.sync();
          const first = [...(input.form?.elements || [])].find((el) => el.willValidate && !el.validity.valid);
          if (first === input) input.focus();
        },

        watchPresses() {
          this.press = (e) => (this.pressing = e.type === "pointerdown");
          for (const type of ["pointerdown", "pointerup", "pointercancel"]) window.addEventListener(type, this.press, true);
          this.el.addEventListener("invalid", (e) => this.refuse(e.target), true);
        },

        destroyed() {
          for (const type of ["pointerdown", "pointerup", "pointercancel"]) window.removeEventListener(type, this.press, true);
        },

        updated() {
          const server = this.el.dataset.mojaValue || "";
          if (server !== this.server) {
            this.server = server;
            const held = this.hidden().value;
            const at = this.sent.get(server);
            const echo = at !== undefined && Date.now() - at < 3000;
            if (server !== held && !echo) {
              this.sent.clear();
              this.left = false;
              this.load(server);
            }
          }
          this.sync();
        },

        parts() {
          return [...this.el.querySelectorAll("[data-part]")];
        },
        part(name) {
          return this.el.querySelector(`[data-part="${name}"]`);
        },
        hidden() {
          return this.el.querySelector("[data-segments-value]");
        },
        data(key) {
          return JSON.parse(this.el.dataset[key] || "null");
        },

        // Writes a canonical value into the parts, with no event.
        load(value) {
          const set = {};
          if (this.el.dataset.kind === "time") {
            const m = /^(\d\d):(\d\d)/.exec(value);
            if (m) {
              let hour = Number(m[1]);
              if (this.el.dataset.cycle === "12") {
                set.period = hour < 12 ? 0 : 1;
                hour = ((hour + 11) % 12) + 1;
              }
              set.hour = hour;
              set.minute = Number(m[2]);
            }
          } else {
            const m = /^(\d{4})-(\d\d)-(\d\d)$/.exec(value);
            if (m) [set.year, set.month, set.day] = [Number(m[1]), Number(m[2]), Number(m[3])];
          }
          for (const input of this.parts()) this.put(input, set[input.dataset.part] ?? null);
          this.hidden().value = value;
        },

        read(input) {
          if (input.value === "") return null;
          if (input.dataset.part === "period") {
            const index = this.data("periods").indexOf(input.value);
            return index < 0 ? null : index;
          }
          return Number(input.value);
        },

        // Writes one part's number: its text and what a screen reader hears.
        put(input, number) {
          const name = input.dataset.part;
          let text = "";
          if (number !== null) {
            text = name === "period" ? this.data("periods")[number] : pad(number, name === "year" ? 1 : 2);
          }
          this.write(input, text, number);
        },

        write(input, text, number) {
          input.value = text;
          input.previousElementSibling.textContent = text || input.placeholder;
          if (number === null) input.removeAttribute("aria-valuenow");
          else input.setAttribute("aria-valuenow", String(number));
          input.setAttribute("aria-valuetext", text || input.placeholder);
        },

        // Text a browser or a password manager put there by itself.
        reread(input) {
          const digits = input.value.replace(/\D/g, "").slice(0, WIDTH[input.dataset.part] || 2);
          if (input.dataset.part !== "period") {
            this.write(input, digits, digits === "" ? null : Number(digits));
          }
          this.commit();
        },

        onBeforeInput(event) {
          const input = event.target;
          if (!input.matches("[data-part]")) return;
          if (event.inputType.startsWith("delete")) {
            event.preventDefault();
            this.backspace(input);
          } else if (event.inputType === "insertText" || event.inputType === "insertCompositionText") {
            event.preventDefault();
            let at = input;
            for (const char of event.data || "") at = this.type(at, char);
          }
        },

        // One typed character in `input`. Returns the part the next one goes to.
        type(input, char) {
          if (input.disabled) return input;
          const name = input.dataset.part;
          if (name === "period" || /[ap]/i.test(char)) {
            const period = this.part("period");
            if (period && /[ap]/i.test(char)) {
              this.put(period, char.toLowerCase() === "a" ? 0 : 1);
              this.commit();
            }
            return input;
          }
          if (/[:/.\- ]/.test(char)) {
            // A separator typed after a part moved on by itself is already done.
            if (this.advanced) {
              this.advanced = false;
              return input;
            }
            return this.move(input, 1);
          }
          if (!/\d/.test(char)) return input;
          this.advanced = false;

          const width = WIDTH[name] || 2;
          const max = Number(input.getAttribute("aria-valuemax"));
          this.buffer += char;
          if (this.buffer.length > width || Number(this.buffer) > max) this.buffer = char;
          const number = Number(this.buffer);
          this.write(input, name === "year" ? this.buffer : pad(number, 2), number);
          const full = this.buffer.length === width || (name !== "year" && number * 10 > max);
          this.commit();
          if (!full) return input;
          this.buffer = "";
          this.advanced = true;
          return this.move(input, 1);
        },

        move(input, by) {
          const parts = this.parts();
          const next = parts[parts.indexOf(input) + by];
          if (!next) return input;
          next.focus();
          return next;
        },

        backspace(input) {
          if (input.value === "") return this.move(input, -1);
          if (input.dataset.part === "period") this.put(input, null);
          else {
            const text = String(Number(input.value)).slice(0, -1);
            this.buffer = text;
            this.write(input, text, text === "" ? null : Number(text));
          }
          this.commit();
        },

        onKeydown(event) {
          const input = event.target;
          if (!input.matches("[data-part]")) return;
          if (event.metaKey || event.ctrlKey || event.altKey) return;
          const name = input.dataset.part;
          const min = Number(input.getAttribute("aria-valuemin"));
          const max = Number(input.getAttribute("aria-valuemax"));
          const run = {
            ArrowUp: () => this.step(input, 1),
            ArrowDown: () => this.step(input, -1),
            ArrowLeft: () => this.move(input, -1),
            ArrowRight: () => this.move(input, 1),
            Home: () => this.set(input, min),
            End: () => this.set(input, name === "minute" ? max - (max % Number(this.el.dataset.step)) : max),
            Backspace: () => this.backspace(input),
            Delete: () => this.set(input, null),
          }[event.key];
          if (!run) return;
          event.preventDefault();
          run();
        },

        set(input, number) {
          this.buffer = "";
          this.put(input, number);
          this.commit();
          input.select();
        },

        step(input, by) {
          const name = input.dataset.part;
          const min = Number(input.getAttribute("aria-valuemin"));
          const max = Number(input.getAttribute("aria-valuemax"));
          const size = name === "minute" ? Number(this.el.dataset.step) : 1;
          let number = this.read(input);
          if (number === null) {
            const now = new Date();
            number = name === "year" ? now.getFullYear() : by > 0 ? min : max - (max % size);
          } else {
            number = by > 0 ? (Math.floor(number / size) + 1) * size : (Math.ceil(number / size) - 1) * size;
            if (number > max) number = min;
            if (number < min) number = max - (max % size);
          }
          this.set(input, number);
        },

        // On leaving a part: a lone 0 where there is no 0 is emptied, a single
        // digit is padded, and a minute moves to its step.
        settle(input) {
          const name = input.dataset.part;
          if (name === "period" || input.value === "" || name === "year") return;
          const size = name === "minute" ? Number(this.el.dataset.step) : 1;
          let number = Number(input.value);
          if (number < Number(input.getAttribute("aria-valuemin"))) number = null;
          else if (size > 1) number = Math.min(Math.round(number / size) * size, 59 - (59 % size));
          this.put(input, number);
          this.commit();
        },

        // A whole time or date pasted into any part.
        onPaste(event) {
          if (!event.target.matches("[data-part]")) return;
          event.preventDefault();
          const text = (event.clipboardData?.getData("text") || "").trim();
          const iso = /^(\d{4})-(\d\d)-(\d\d)$/.test(text);
          if (this.el.dataset.kind === "date" && iso) {
            this.load(text);
            this.hidden().value = this.server;
            return this.commit();
          }
          const chunks = text.match(/\d+|[ap]\.?m\.?/gi) || [];
          let at = this.el.dataset.kind === "time" || chunks.length > 1 ? this.parts()[0] : event.target;
          for (const chunk of chunks) {
            if (!at) break;
            if (/^[ap]/i.test(chunk)) {
              this.type(at, chunk[0]);
              continue;
            }
            const width = WIDTH[at.dataset.part] || 2;
            const number = Number(chunk.slice(0, width));
            this.put(at, Math.min(number, Number(at.getAttribute("aria-valuemax"))));
            at = this.parts()[this.parts().indexOf(at) + 1];
          }
          this.buffer = "";
          this.commit();
        },

        // The value the parts make, and what is wrong with them.
        compose() {
          const values = {};
          for (const input of this.parts()) values[input.dataset.part] = this.read(input);
          const all = Object.values(values);
          if (all.every((v) => v === null)) return { value: "" };
          if (all.some((v) => v === null)) return { value: "", problem: "incomplete" };
          let value;
          if (this.el.dataset.kind === "time") {
            let hour = values.hour;
            if ("period" in values) hour = (hour % 12) + values.period * 12;
            value = `${pad(hour, 2)}:${pad(values.minute, 2)}`;
          } else {
            const { year, month, day } = values;
            if (year < 1000) return { value: "", problem: "incomplete" };
            if (month < 1 || day < 1 || day > daysIn(year, month)) return { value: "", problem: "impossible" };
            value = `${year}-${pad(month, 2)}-${pad(day, 2)}`;
          }
          const { min, max } = this.el.dataset;
          if (min && value < min) return { value: "", problem: "low" };
          if (max && value > max) return { value: "", problem: "high" };
          return { value };
        },

        // Sends the value the parts make, when it differs from the one held.
        commit() {
          const { value } = this.compose();
          const hidden = this.hidden();
          if (hidden.value !== value) {
            hidden.value = value;
            this.sent.set(value, Date.now());
            hidden.dispatchEvent(new Event("input", { bubbles: true }));
          }
          this.sync();
        },

        // The state of the parts: disabled, invalid, described, and the message.
        sync() {
          const { problem } = this.compose();
          const messages = this.data("messages");
          const message = (problem && messages[problem]) || "";
          // An unfinished value is not an error while the person is still in it.
          const show = message !== "" && (this.left || (problem !== "incomplete" && this.complete()));
          const line = this.el.querySelector(`[id$="-problem"]`);
          line.textContent = show ? message : "";
          line.hidden = !show;

          const disabled = this.el.dataset.disabled === "true";
          const invalid = this.el.dataset.invalid === "true" || show;
          const described = [this.el.dataset.describedby, show && line.id].filter(Boolean).join(" ");
          this.parts().forEach((input, index) => {
            input.disabled = disabled;
            input.setCustomValidity(index === 0 ? message : "");
            if (invalid) input.setAttribute("aria-invalid", "true");
            else input.removeAttribute("aria-invalid");
            if (described) input.setAttribute("aria-describedby", described);
            else input.removeAttribute("aria-describedby");
          });
          this.hidden().disabled = disabled;
        },

        // Whether every part is filled (a year with all four digits).
        complete() {
          return this.parts().every(
            (input) => input.value !== "" && (input.dataset.part !== "year" || input.value.length === 4),
          );
        },

        onPicked(event) {
          const value = event.detail?.value;
          if (typeof value !== "string" || !/^\d{4}-\d\d-\d\d$/.test(value)) return;
          event.stopPropagation();
          this.load(value);
          this.hidden().value = "";
          this.commit();
          this.el
            .querySelector("[data-segments-picker]")
            ?.dispatchEvent(new CustomEvent("moja:close", { bubbles: true }));
        },

        // Opening the calendar shows the date typed so far.
        onOpen(event) {
          if (!event.detail?.open) return;
          const calendar = this.el.querySelector("[data-segments-picker] [data-slot=calendar]");
          const value = this.compose().value;
          if (calendar && value && calendar.value !== value) calendar.value = value;
        },
      };
    </script>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp periods, do: [dgettext("moja_ui", "AM"), dgettext("moja_ui", "PM")]

  # `"HH:MM"`, or `nil` for nothing that reads as a time.
  defp time(%Time{} = time), do: time |> Time.to_iso8601() |> binary_part(0, 5)

  defp time(<<hour::binary-size(2), ":", minute::binary-size(2), _::binary>>) do
    case Time.from_iso8601("#{hour}:#{minute}:00") do
      {:ok, time} -> time(time)
      {:error, _} -> nil
    end
  end

  defp time(_value), do: nil

  defp split(<<hour::binary-size(2), ":", minute::binary-size(2)>>),
    do: {String.to_integer(hour), String.to_integer(minute)}

  defp pad(nil), do: nil
  defp pad(number), do: number |> Integer.to_string() |> String.pad_leading(2, "0")

  # A time as the clock shows it, for the messages.
  defp show(time, "24"), do: time

  defp show(time, "12") do
    {hour, minute} = split(time)

    "#{rem(hour + 11, 12) + 1}:#{pad(minute)} #{Enum.at(periods(), if(hour < 12, do: 0, else: 1))}"
  end
end
