defmodule MojaUI.Components.CopyButton do
  @moduledoc """
  A button that copies a text and shows that it did.

      <.copy_button id="copy-key" value={@api_key} />
      <.copy_button id="copy-link" value={@url} variant="outline" size="sm" show_label />

  The icon turns into a tick for two seconds, and a screen reader hears "Copied".
  When the browser refuses, it hears "Could not copy" and the icon stays. With
  `show_label` the words stand beside the icon, and the width stays that of the
  longest.

  The value is copied in the browser. Nothing is sent to the server, and the value
  is in the page: do not put a secret there that the person may not see.

  `code_block` has a copy button of its own.

  ## Keyboard

  Pattern: Button

  | Key | Action |
  |---|---|
  | `Enter` | Copies the text |
  | `Space` | Copies the text |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "copy_button"

  @swap "col-start-1 row-start-1 transition-[opacity,scale,visibility] duration-(--motion-base) ease-enter"
  @idle @swap <>
          " group-data-copied/copy:invisible group-data-copied/copy:scale-50 group-data-copied/copy:opacity-0"
  @done @swap <>
          " invisible scale-50 opacity-0 group-data-copied/copy:visible group-data-copied/copy:scale-100 group-data-copied/copy:opacity-100"

  attr :id, :string, required: true, doc: "The hook needs it."
  attr :value, :string, required: true, doc: "The text to copy."

  attr :label, :string,
    default: nil,
    doc: "What it copies, such as \"Copy the link\". Defaults to \"Copy\"."

  attr :copied_label, :string, default: nil, doc: "Said and shown after. Defaults to \"Copied\"."

  attr :failed_label, :string,
    default: nil,
    doc: "Said when the browser refuses. Defaults to \"Could not copy\"."

  attr :show_label, :boolean, default: false, doc: "Shows the words beside the icon."
  attr :variant, :string, default: "ghost", doc: "As on `button`."

  attr :size, :string,
    default: nil,
    doc: "As on `button`. `icon-sm` by default, and `sm` with `show_label`."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(disabled)

  def copy_button(assigns) do
    size = assigns.size || if(assigns.show_label, do: "sm", else: "icon-sm")

    assigns =
      assign(assigns,
        label: assigns.label || dgettext("moja_ui", "Copy"),
        copied_label: assigns.copied_label || dgettext("moja_ui", "Copied"),
        failed_label: assigns.failed_label || dgettext("moja_ui", "Could not copy"),
        classes: cn([button_variants(variant: assigns.variant, size: size), assigns.class]),
        idle: @idle,
        done: @done
      )

    ~H"""
    <button
      type="button"
      id={@id}
      phx-hook=".CopyButton"
      phx-mounted={JS.ignore_attributes("data-copied")}
      aria-label={!@show_label && @label}
      data-slot="copy-button"
      data-value={@value}
      data-done={@copied_label}
      data-failed={@failed_label}
      class={["group/copy", @classes]}
      {@rest}
    >
      <span class="inline-grid place-items-center" aria-hidden="true">
        <.icon name="copy" class={@idle} />
        <.icon name="check" class={@done} />
      </span>
      <span :if={@show_label} class="inline-grid justify-items-start">
        <span class={@idle}>{@label}</span>
        <span aria-hidden="true" class={@done}>{@copied_label}</span>
      </span>
    </button>
    <span
      id={"#{@id}-status"}
      role="status"
      phx-update="ignore"
      data-slot="copy-button-status"
      class="sr-only"
    ></span>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".CopyButton">
      // Copies `data-value`, shows the tick for two seconds and says so in the
      // status beside the button.
      export default {
        mounted() {
          this.el.addEventListener("click", () => this.copy());
        },

        destroyed() {
          clearTimeout(this.timer);
        },

        async copy() {
          const text = this.el.dataset.value;
          let ok = true;
          try {
            await navigator.clipboard.writeText(text);
          } catch {
            ok = this.fallback(text);
          }
          this.say(ok ? this.el.dataset.done : this.el.dataset.failed);
          clearTimeout(this.timer);
          this.el.toggleAttribute("data-copied", ok);
          if (ok)
            this.timer = setTimeout(() => this.el.removeAttribute("data-copied"), 2000);
        },

        // A page without the async clipboard (plain http, an old browser). The field
        // is beside the button, so a modal dialog around it does not refuse the focus.
        fallback(text) {
          const area = document.createElement("textarea");
          area.value = text;
          area.setAttribute("readonly", "");
          area.style.cssText = "position:fixed;opacity:0";
          this.el.after(area);
          area.select();
          let ok = false;
          try {
            ok = document.execCommand("copy");
          } catch {}
          area.remove();
          this.el.focus({ preventScroll: true });
          return ok;
        },

        // Emptied first, so the same words are said again on a second press.
        say(text) {
          const status = document.getElementById(`${this.el.id}-status`);
          status.textContent = "";
          requestAnimationFrame(() => {
            status.textContent = text;
          });
        },
      };
    </script>
    """
  end
end
