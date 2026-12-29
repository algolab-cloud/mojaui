defmodule MojaUI.Components.HoldButton do
  @moduledoc """
  A button that acts only after it has been held, for something that is hard to undo.

      <.hold_button id="delete-order" on_confirm="delete">Hold to delete</.hold_button>

  A colour fills the button while it is held, with a finger, the mouse, `Enter` or
  `Space`. Letting go before the end takes it back, and nothing happens. The text
  should say that it is to be held.

  A person who cannot hold is not shut out: assistive technology that sends a plain
  click (a screen reader, voice control) gets a second step instead. The first click
  says "Press again to confirm", and a second one within five seconds confirms.

  It is a guard against a slip, not a question. Where the person has to read what
  will be lost, use an `alert_dialog`.

  The filling shows how long is left, so it stays under `prefers-reduced-motion`.

  ## Keyboard

  Pattern: Button

  | Key | Action |
  |---|---|
  | `Enter` | Held to the end, confirms |
  | `Space` | Held to the end, confirms |
  | `Escape` | Takes a started hold back |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button_variants: 1]

  @moja_ui_name "hold_button"

  attr :id, :string, required: true, doc: "The hook needs it."

  attr :on_confirm, :any,
    required: true,
    doc: "Event name or `%JS{}`, run once when it has been held to the end."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_confirm`."
  attr :duration, :integer, default: 1200, doc: "How long to hold, in milliseconds."
  attr :variant, :string, default: "outline", doc: "As on `button`."
  attr :size, :string, default: "default", doc: "As on `button`."

  attr :tone, :string,
    default: "destructive",
    values: ~w(destructive primary),
    doc: "The colour that fills it."

  attr :again_text, :string,
    default: nil,
    doc: "Said after a plain click. Defaults to \"Press again to confirm\"."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(disabled)
  slot :inner_block, required: true, doc: "Say that it is held: \"Hold to delete\"."

  def hold_button(assigns) do
    assigns =
      assign(assigns,
        again_text: assigns.again_text || dgettext("moja_ui", "Press again to confirm"),
        confirm: confirm(assigns.on_confirm, assigns.target),
        classes:
          cn([
            button_variants(variant: assigns.variant, size: assigns.size),
            "relative isolate touch-none overflow-hidden select-none",
            assigns.class
          ])
      )

    ~H"""
    <button
      type="button"
      id={@id}
      phx-hook=".HoldButton"
      phx-mounted={JS.ignore_attributes("data-holding")}
      data-slot="hold-button"
      data-duration={@duration}
      data-again={@again_text}
      data-on-confirm={@confirm}
      style={"--hold: #{@duration}ms"}
      class={["group/hold", @classes]}
      {@rest}
    >
      <span
        aria-hidden="true"
        data-slot="hold-button-fill"
        class={[
          "absolute inset-y-0 start-0 -z-10 w-0 transition-[width] duration-(--motion-base) ease-enter",
          "group-data-holding/hold:w-full group-data-holding/hold:duration-(--hold) group-data-holding/hold:ease-linear",
          if(@tone == "primary", do: "bg-primary/20", else: "bg-destructive/20")
        ]}
      ></span>
      {render_slot(@inner_block)}
    </button>
    <span
      id={"#{@id}-status"}
      role="status"
      phx-update="ignore"
      data-slot="hold-button-status"
      class="sr-only"
    ></span>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".HoldButton">
      // A pointer or a key held to the end confirms, once. A click that no pointer and
      // no key began comes from assistive technology, and confirms at the second.
      export default {
        mounted() {
          const el = this.el;
          el.addEventListener("pointerdown", (e) => {
            if (e.button === 0) this.start();
          });
          for (const type of ["pointerup", "pointerleave", "pointercancel", "blur"])
            el.addEventListener(type, () => this.stop());
          el.addEventListener("contextmenu", (e) => this.timer && e.preventDefault());
          el.addEventListener("keydown", (e) => {
            if (e.key === "Escape" && this.timer) return this.stop();
            if (e.key !== "Enter" && e.key !== " ") return;
            // No click of its own from the key.
            e.preventDefault();
            if (!e.repeat) this.start();
          });
          el.addEventListener("keyup", (e) => {
            if (e.key === "Enter" || e.key === " ") {
              e.preventDefault();
              this.stop();
            }
          });
          el.addEventListener("click", (e) => {
            if (e.detail === 0 && !this.timer) this.step();
          });
        },

        updated() {
          if (this.el.disabled) this.stop();
        },

        destroyed() {
          this.stop();
          clearTimeout(this.asked);
        },

        start() {
          if (this.el.disabled || this.timer) return;
          this.el.toggleAttribute("data-holding", true);
          this.timer = setTimeout(() => {
            this.stop();
            this.confirm();
          }, Number(this.el.dataset.duration));
        },

        stop() {
          clearTimeout(this.timer);
          this.timer = null;
          this.el.removeAttribute("data-holding");
        },

        step() {
          const status = document.getElementById(`${this.el.id}-status`);
          clearTimeout(this.asked);
          if (status.textContent) {
            status.textContent = "";
            return this.confirm();
          }
          status.textContent = this.el.dataset.again;
          this.asked = setTimeout(() => (status.textContent = ""), 5000);
        },

        confirm() {
          this.js().exec(this.el.dataset.onConfirm);
        },
      };
    </script>
    """
  end

  defp confirm(%JS{ops: ops}, _target), do: ops |> Phoenix.json_library().encode!()
  defp confirm(event, nil), do: confirm(JS.push(event), nil)
  defp confirm(event, target), do: confirm(JS.push(event, target: target), nil)
end
