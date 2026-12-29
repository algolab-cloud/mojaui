defmodule MojaUI.Components.InputOtp do
  @moduledoc """
  A one-time code field: one real input, drawn as a row of single-character slots.

  Markup plus a colocated hook (`.InputOtp`), no UI SDK. It follows shadcn's
  `input-otp`. There is no APG pattern for it.

  One native `<input>` carries the value, so the form, autofill and assistive
  technology all see an ordinary text field named by `name`, with
  `autocomplete="one-time-code"` and a numeric keypad on phones. It lies over
  the slots and is invisible; the slots only show what it holds. The slots are
  hidden from assistive technology, which reads the input.

      <.field :let={c} field={@form[:code]} label="Verification code">
        <.input_otp {c} length={6} on_complete="verify" />
      </.field>

  `length` is the number of slots (default `6`). `groups` splits them, with a
  separator between the groups: `groups={[3, 3]}` draws `000-000`. The sizes
  must add up to `length`.

  `variant` is `joined` (one row of boxes that share their lines) or `separate` (a box of
  its own for each character). `size` is `sm`, `default` or `lg`. `mask` draws dots in
  the slots, for a PIN typed where others can see the screen; the input itself stays a
  text field, so a screen reader still reads what is typed.

  `success` says that the code was right: the slots take the success colour, a tick
  follows them and "Code accepted" is read out. Pass `false` until then, so the place
  for the message is there. With `animate` each character rises into its slot, and the
  row shakes once when the server refuses the code.

  `pattern` is `"digits"` (the default) or `"alphanumeric"`. A key the pattern
  does not allow is ignored, and a pasted or autofilled code is stripped of
  what it does not allow (`"123 456"` becomes `123456`). A paste of a full code
  fills every slot, wherever the caret was.

  `on_complete` is an event name or a `%JS{}`, sent when a person's typing,
  paste or autofill fills the last slot. It receives `%{"id" => id, "value" =>
  code}`. A value the server sets never sends it.

  ## The server owns the value

  `value` (or the form field's value) reaches the page through
  `data-moja-value` and is written to the input without an event, so there is
  no echo. After a patch the code the person has typed stays; it is replaced
  only when the server's value has changed since the last patch. Inside a form,
  `phx-change` receives the typed code as for any text field.

  The input has no visible text of its own. Name it with a `<.label for={id}>`,
  `<.field>`, or `label` (an `aria-label`). Errors from `field` show only once
  the input has been used, and give the input `aria-invalid` and every slot the
  destructive border.

  The fake caret blinks through the Web Animations API, not a CSS keyframe, so
  the component needs no stylesheet rule; it does not blink when the person
  asks for reduced motion.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `ArrowLeft`, `ArrowRight` | Moves to the previous or next slot (swapped in right-to-left text) |
  | `Home`, `End` | Moves to the first slot, or to the first empty slot (the last when full) |
  | `Backspace` | Clears the slot before the caret, or the selected one, and moves back |
  | `Delete` | Clears the selected slot |
  | A digit (a letter or digit with `alphanumeric`) | Fills the slot and moves on |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "input_otp"

  # shadcn's slot (`h-9 w-9`, joined borders, rounded ends), with logical
  # direction utilities and the text-field focus recipe on the active slot: an
  # inset ring at full strength instead of shadcn's half-opacity 3 px ring.
  @slot_class "group/slot relative flex h-9 w-9 items-center justify-center border-y border-e " <>
                "border-input text-sm shadow-xs transition-all outline-none " <>
                "motion-reduce:transition-none first:rounded-s-md first:border-s " <>
                "last:rounded-e-md dark:bg-input/30 data-[active=true]:z-10 " <>
                "data-[active=true]:border-ring data-[active=true]:ring-[1.5px] " <>
                "data-[active=true]:ring-inset data-[active=true]:ring-ring " <>
                "group-data-[success=true]/otp:border-success " <>
                "group-data-[invalid=true]/otp:border-destructive " <>
                "group-data-[invalid=true]/otp:data-[active=true]:border-destructive " <>
                "group-data-[invalid=true]/otp:data-[active=true]:ring-destructive"

  @slot_styles [
    base: @slot_class,
    variants: [
      variant: %{"joined" => "", "separate" => "rounded-md border-s"},
      size: %{
        "default" => "",
        "sm" => "h-8 w-8",
        "lg" => "h-10 w-10 text-base"
      }
    ],
    defaults: [variant: "joined", size: "default"]
  ]

  @patterns ~w(digits alphanumeric)

  attr :id, :string,
    default: nil,
    doc:
      "The input's id, so a `<label for>` names it. Required unless `field` is given. " <>
        "The hook's element is `\"\#{id}-root\"`."

  attr :name, :string, doc: "The name the code is sent under. With `field`, it comes from it."

  attr :value, :any,
    doc: "The code the server holds. With `field`, it comes from it. Longer than `length` is cut."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:code]`. Gives id, name, value and `aria-invalid`."

  attr :length, :integer, default: 6, doc: "The number of slots."

  attr :groups, :list,
    default: nil,
    doc:
      "Slots per group, such as `[3, 3]`. A separator is drawn between groups. Adds up to `length`."

  attr :pattern, :string,
    default: "digits",
    values: @patterns,
    doc: "`digits` (a numeric keypad) or `alphanumeric` (letters and digits)."

  attr :variant, :string,
    default: "joined",
    values: ~w(joined separate),
    doc: "Boxes that share their lines, or a box for each character."

  attr :size, :string,
    default: "default",
    values: ~w(default sm lg),
    doc: "Slots of 36 px, 32 px or 40 px."

  attr :mask, :boolean, default: false, doc: "Draws a dot in place of each character."

  attr :success, :boolean,
    default: nil,
    doc: "The code was accepted: success colour, a tick and a message. `false` until then."

  attr :animate, :boolean,
    default: false,
    doc: "Characters rise into their slots, and the row shakes when the code is refused."

  attr :label, :string,
    default: nil,
    doc:
      "The accessible name, read by screen readers and not shown. Leave it out when a " <>
        "`<.label for>` or `<.field>` already names the input."

  attr :disabled, :boolean, default: false

  attr :invalid, :boolean,
    default: false,
    doc: "Draws the slots as invalid. With `field`, it follows the field's errors."

  attr :on_complete, :any,
    default: nil,
    doc: ~s(An event name or a `%JS{}`; receives `%{"id" => id, "value" => code}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_complete`."
  attr :class, :any, default: nil, doc: "Merged into the classes of the root element."

  attr :rest, :global,
    include: ~w(autocomplete autofocus form readonly required),
    doc: "Spread on the `input`: `aria-*`, `autofocus`, `required`, `phx-*`."

  def input_otp(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:invalid, errors != [])
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> input_otp()
  end

  def input_otp(%{id: nil}) do
    raise ArgumentError,
          "input_otp needs an `id` (or a `field`), so a label can name it and the hook has an element"
  end

  def input_otp(assigns) do
    length = assigns.length
    groups = groups(assigns.groups, length)
    code = code(assigns[:value], length)
    invalid = assigns.invalid or assigns.rest[:"aria-invalid"] == "true"
    pattern!(assigns.pattern)

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign(:groups, with_starts(groups))
      |> assign(:code, code)
      |> assign(:invalid, invalid)
      |> assign(:chars, chars(code, assigns.mask))
      |> assign(:accepted, assigns.success == true and not invalid)
      |> assign(:push_complete, to_js(assigns.on_complete, assigns.target))
      |> assign(:alphanumeric, assigns.pattern == "alphanumeric")

    ~H"""
    <div
      id={"#{@id}-root"}
      phx-hook=".InputOtp"
      data-slot="input-otp"
      data-pattern={@pattern}
      data-invalid={@invalid && "true"}
      data-success={@accepted && "true"}
      data-mask={@mask}
      data-animate={@animate}
      data-moja-value={@code}
      data-moja-id={@id}
      data-on-complete={@push_complete}
      class={cn(["group/otp relative flex w-fit items-center has-disabled:opacity-50", @class])}
    >
      <input
        type="text"
        id={@id}
        name={@name}
        value={@code}
        disabled={@disabled}
        maxlength={@length}
        inputmode={if @alphanumeric, do: "text", else: "numeric"}
        pattern={if @alphanumeric, do: "[a-zA-Z0-9]*", else: "[0-9]*"}
        autocomplete="one-time-code"
        autocapitalize="off"
        autocorrect="off"
        spellcheck="false"
        aria-label={@label}
        aria-invalid={@invalid && "true"}
        data-otp-input
        class="absolute inset-0 z-20 size-full cursor-text text-base opacity-0 disabled:cursor-not-allowed"
        {@rest}
      />
      <%!-- The hook draws the characters, the active slot and the caret here, so a
           patch must not undo them. It reads the value from `data-moja-value`. --%>
      <div
        id={"#{@id}-slots"}
        phx-update="ignore"
        aria-hidden="true"
        class={["flex items-center gap-2", @animate && "duration-(--motion-slow) ease-enter"]}
      >
        <%= for {{start, size}, position} <- Enum.with_index(@groups) do %>
          <.input_otp_separator :if={position > 0} />
          <.input_otp_group class={@variant == "separate" && "gap-2"}>
            <.input_otp_slot
              :for={index <- start..(start + size - 1)//1}
              index={index}
              char={Enum.at(@chars, index)}
              variant={@variant}
              size={@size}
            />
          </.input_otp_group>
        <% end %>
      </div>
      <.icon
        :if={@accepted}
        name="check"
        data-slot="input-otp-success"
        class={["ms-2 size-5 text-success", @animate && "animate-enter"]}
      />
      <span :if={@success != nil} role="status" class="sr-only">
        {if @accepted, do: dgettext("moja_ui", "Code accepted")}
      </span>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".InputOtp">
      // The code lives in one real <input> (opacity 0, over the slots). The
      // hook only mirrors it into the slots, keeps the caret on the active
      // slot, and reports a full code. The server's value is written without an
      // event, so nothing echoes back.
      export default {
        mounted() {
          this.input = this.el.querySelector("[data-otp-input]");
          this.slots = Array.from(this.el.querySelectorAll("[data-otp-slot]"));
          this.length = this.slots.length;
          this.reject =
            this.el.dataset.pattern === "alphanumeric" ? /[^0-9A-Za-z]/g : /[^0-9]/g;
          this.server = this.el.dataset.mojaValue || "";
          this.previous = this.input.value;
          this.invalid = this.el.dataset.invalid === "true";
          this.sent = new Map();
          this.blink();

          const on = (type, handler) => this.input.addEventListener(type, handler);
          on("beforeinput", (e) => this.beforeInput(e));
          on("input", () => this.onInput());
          on("paste", (e) => this.onPaste(e));
          on("keydown", (e) => this.onKeydown(e));
          on("click", (e) => this.onClick(e));
          on("focus", () => this.onFocus());
          on("blur", () => this.render());
          this.render();
        },

        beforeUpdate() {
          // A patch resets an unfocused input to the server's rendering.
          this.kept = this.input.value;
        },

        updated() {
          const server = this.el.dataset.mojaValue || "";
          let value = this.kept ?? this.input.value;
          const invalid = this.el.dataset.invalid === "true";
          if (invalid && !this.invalid) this.shake();
          this.invalid = invalid;
          if (server !== this.server) {
            this.server = server;
            // The server giving back what the person just typed, after they typed on, is no news.
            if (!this.isEcho(server, value)) {
              value = server;
              this.sent.clear();
            }
          }
          if (this.input.value !== value) {
            this.input.value = value;
            this.previous = value;
            if (document.activeElement === this.input) this.setActive(value.length);
          }
          this.render();
        },

        destroyed() {
          (this.animations || []).forEach((animation) => animation.cancel());
        },

        clean(text) {
          return text.replace(this.reject, "");
        },

        // A value this hook sent in the last few seconds, which the server now
        // returns while the field already holds something newer.
        isEcho(server, current) {
          const at = this.sent.get(server);
          return at !== undefined && Date.now() - at < 3000 && server !== current;
        },

        // Keeps a key the pattern does not allow out, before it replaces a slot.
        beforeInput(event) {
          if (event.inputType === "insertText" && event.data && this.clean(event.data) === "") {
            event.preventDefault();
          }
        },

        onInput() {
          const typed = this.input.value;
          const value = this.clean(typed).slice(0, this.length);
          if (value !== typed) {
            const caret = Math.min(this.input.selectionStart ?? value.length, value.length);
            this.input.value = value;
            this.input.setSelectionRange(caret, caret);
          }
          this.setActive(this.input.selectionStart ?? value.length);
          this.render();
          const changed = value !== this.previous;
          this.previous = value;
          this.sent.set(value, Date.now());
          if (changed && value.length === this.length) this.complete(value);
        },

        onPaste(event) {
          const text = (event.clipboardData || window.clipboardData)?.getData("text") ?? "";
          const pasted = this.clean(text);
          event.preventDefault();
          if (pasted === "") return;
          const current = this.input.value;
          let value;
          let caret;
          if (pasted.length >= this.length) {
            // A whole code replaces whatever was there.
            value = pasted.slice(0, this.length);
            caret = this.length;
          } else {
            const start = this.input.selectionStart ?? current.length;
            const end = this.input.selectionEnd ?? start;
            value = (current.slice(0, start) + pasted + current.slice(end)).slice(0, this.length);
            caret = Math.min(start + pasted.length, this.length);
          }
          this.input.value = value;
          this.input.setSelectionRange(caret, caret);
          // A real input event, so a form's phx-change sees the new code.
          this.input.dispatchEvent(new Event("input", { bubbles: true }));
        },

        onKeydown(event) {
          if (event.metaKey || event.ctrlKey || event.altKey) return;
          const index = this.input.selectionStart ?? 0;
          const rtl = getComputedStyle(this.el).direction === "rtl";
          let target = null;
          if (event.key === "ArrowLeft") target = index + (rtl ? 1 : -1);
          else if (event.key === "ArrowRight") target = index + (rtl ? -1 : 1);
          else if (event.key === "Home") target = 0;
          else if (event.key === "End") target = this.input.value.length;
          if (target === null) return;
          event.preventDefault();
          this.setActive(target);
          this.render();
        },

        // The input lies over the slots, so a click is placed by where it landed.
        onClick(event) {
          if (this.input.disabled) return;
          let nearest = 0;
          let best = Infinity;
          this.slots.forEach((slot, index) => {
            const box = slot.getBoundingClientRect();
            const gap =
              event.clientX < box.left
                ? box.left - event.clientX
                : event.clientX > box.right
                  ? event.clientX - box.right
                  : 0;
            if (gap < best) {
              best = gap;
              nearest = index;
            }
          });
          this.setActive(nearest);
          this.render();
        },

        onFocus() {
          this.setActive(this.input.value.length);
          this.render();
        },

        // The active slot is the one the selection starts in: a filled slot is
        // selected (a typed key replaces it), an empty one holds the caret.
        setActive(wanted) {
          const length = this.input.value.length;
          const index = Math.max(0, Math.min(wanted, length, this.length - 1));
          if (index < length) this.input.setSelectionRange(index, index + 1);
          else this.input.setSelectionRange(index, index);
        },

        render() {
          const value = this.input.value;
          const focused = document.activeElement === this.input;
          const active = focused
            ? Math.min(this.input.selectionStart ?? value.length, this.length - 1)
            : -1;
          this.slots.forEach((slot, index) => {
            const char = value[index] ?? "";
            const holder = slot.querySelector("[data-otp-char]");
            const shown = char && this.el.hasAttribute("data-mask") ? "•" : char;
            if (holder.textContent !== shown) {
              holder.textContent = shown;
              if (shown && this.drawn) this.rise(holder);
            }
            slot.dataset.active = String(index === active);
            slot.dataset.caret = String(index === active && char === "");
          });
          this.drawn = true;
        },

        // The length and curve of the class on the row; 0 when movement is off.
        move(element, frames, part = 1) {
          if (!this.el.hasAttribute("data-animate")) return;
          const style = getComputedStyle(this.el.querySelector('[id$="-slots"]'));
          const duration = Number.parseFloat(style.transitionDuration) * 1000 * part;
          if (duration) element.animate(frames, { duration, easing: style.transitionTimingFunction });
        },

        rise(holder) {
          this.move(
            holder,
            [
              { translate: "0 40%", opacity: 0 },
              { translate: "0 0", opacity: 1 },
            ],
            0.5,
          );
        },

        shake() {
          const frames = [0, -6, 5, -3, 2, 0].map((x) => ({ translate: `${x}px 0` }));
          this.move(this.el.querySelector('[id$="-slots"]'), frames);
        },

        complete(value) {
          const encoded = this.el.dataset.onComplete;
          const liveSocket = this.liveSocket;
          if (!encoded || !liveSocket) return;
          let ops;
          try {
            ops = JSON.parse(encoded);
          } catch (_) {
            return;
          }
          const payload = { id: this.el.dataset.mojaId, value };
          const merged = ops.map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
              : [op, args],
          );
          liveSocket.execJS(this.el, JSON.stringify(merged));
        },

        // The fake caret blinks with the Web Animations API, so no stylesheet
        // rule is needed. With reduced motion it stays on.
        blink() {
          this.animations = [];
          if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
          this.el.querySelectorAll("[data-otp-caret]").forEach((caret) => {
            this.animations.push(
              caret.animate(
                [
                  { opacity: 1, offset: 0 },
                  { opacity: 1, offset: 0.5 },
                  { opacity: 0, offset: 0.5001 },
                  { opacity: 0, offset: 1 },
                ],
                { duration: 1000, iterations: Infinity },
              ),
            );
          });
        },
      };
    </script>
    """
  end

  @doc "A row of slots, as shadcn's `InputOTPGroup`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def input_otp_group(assigns) do
    ~H"""
    <div data-slot="input-otp-group" class={cn(["flex items-center", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "One character box, as shadcn's `InputOTPSlot`. The hook fills it in."
  attr :index, :integer, required: true, doc: "Its place in the code, from 0."
  attr :char, :string, default: nil, doc: "The character the server renders in it."
  attr :variant, :string, default: "joined", values: ~w(joined separate)
  attr :size, :string, default: "default", values: ~w(default sm lg)
  attr :class, :any, default: nil
  attr :rest, :global

  def input_otp_slot(assigns) do
    assigns = assign(assigns, :slot_class, variants(@slot_styles, assigns))

    ~H"""
    <div
      data-slot="input-otp-slot"
      data-otp-slot={@index}
      data-active="false"
      data-caret="false"
      class={cn([@slot_class, @class])}
      {@rest}
    >
      <span data-otp-char>{@char}</span>
      <div
        data-otp-caret
        class="pointer-events-none absolute inset-0 hidden items-center justify-center group-data-[caret=true]/slot:flex"
      >
        <div class="h-4 w-px bg-foreground"></div>
      </div>
    </div>
    """
  end

  @doc "The dash between two groups, as shadcn's `InputOTPSeparator`."
  attr :class, :any, default: nil
  attr :rest, :global

  def input_otp_separator(assigns) do
    ~H"""
    <div data-slot="input-otp-separator" role="separator" class={cn([@class])} {@rest}>
      <.icon name="minus" />
    </div>
    """
  end

  defp pattern!(pattern) when pattern in @patterns, do: :ok

  defp pattern!(pattern) do
    raise ArgumentError,
          "invalid value #{inspect(pattern)} for attribute pattern of input_otp, " <>
            "expected one of: #{Enum.map_join(@patterns, ", ", &inspect/1)}"
  end

  defp groups(nil, length), do: [length]

  defp groups(groups, length) when is_list(groups) do
    if Enum.all?(groups, &(is_integer(&1) and &1 > 0)) and Enum.sum(groups) == length do
      groups
    else
      raise ArgumentError,
            "input_otp: `groups` must be positive sizes that add up to `length` " <>
              "(#{length}), got: #{inspect(groups)}"
    end
  end

  # `{first slot index, size}` for each group.
  defp with_starts(groups) do
    {pairs, _} = Enum.map_reduce(groups, 0, fn size, start -> {{start, size}, start + size} end)
    pairs
  end

  defp chars(code, true), do: List.duplicate("•", String.length(code))
  defp chars(code, _mask), do: String.graphemes(code)

  defp code(nil, _length), do: ""
  defp code(value, length), do: value |> to_string() |> String.slice(0, length)

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "input_otp expects on_complete as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
