defmodule MojaUI.Components.PromptInput do
  @moduledoc ~S'''
  A field for writing to an assistant, with a send button that becomes a stop button.

  Markup plus a colocated hook (`phx-hook=".PromptInput"`), no UI SDK. It is a
  form around an `input_group`: the text, a row of tools under it, and the
  button.

      <.prompt_input id="ask" on_submit="ask" on_stop="stop" busy={@answering} />

  `on_submit` receives the form: `%{"prompt" => text}`, under `name` when you
  set one. A text of only spaces is not sent.

  ## While the answer comes

  Set `busy` while the assistant works. With `on_stop` the send button is then a
  stop button; without it, it is disabled. The person can go on writing: `Enter`
  sends nothing until `busy` is off, and the text stays.

  ## Who owns the text

  The browser does. The field is emptied when the server has received the text,
  not before: when the connection is lost on the way, the text is still there.
  A server update or a new connection does not change what is being written.

  `value` puts a text in the field, such as an earlier message to change. It is
  written there when `value` changes, not on every update.

  ## Tools and files

  `tools` is the row beside the button: a button that adds a file, a menu of
  models. `header` is above the text, for the files that were added. Both are
  inside the form, so a `live_file_input` works there; it needs `on_change`. Set
  `allow_empty` when there are files, so that they can be sent without a text.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Enter` | Sends the text. On a touch screen's keyboard it is a new line |
  | `Shift+Enter` | A new line |
  | `Tab` | Moves to the tools and to the button |
  '''
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.InputGroup

  @moja_ui_name "prompt_input"

  attr :id, :string,
    default: nil,
    doc: "Required unless `field` is given. The form's id; the field is `<id>-text`."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field. Gives name, value and the errors' state."

  attr :name, :string, doc: "The name the text is sent under. `prompt`, or the field's."

  attr :value, :string,
    doc: "Puts this text in the field when it changes. The browser owns the text after that."

  attr :placeholder, :string,
    default: nil,
    doc: "Shown while the field is empty. Defaults to the translated \"Write a message…\"."

  attr :label, :string,
    default: nil,
    doc: "The field's name for a screen reader. Defaults to the translated \"Message\"."

  attr :on_submit, :any,
    required: true,
    doc: "Event name or `%JS{}`, as `phx-submit`; receives the form."

  attr :on_change, :any,
    default: nil,
    doc: "Event name or `%JS{}`, as `phx-change`. A `live_file_input` inside needs it."

  attr :on_stop, :any,
    default: nil,
    doc: "Event name or `%JS{}` of the stop button, which is there while `busy`."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :busy, :boolean, default: false, doc: "The assistant is working: nothing can be sent."
  attr :disabled, :boolean, default: false, doc: "Nothing can be written or sent."

  attr :allow_empty, :boolean,
    default: false,
    doc: "Sends without a text too, such as when files are added."

  attr :rows, :integer, default: 2, doc: "The lines it starts with. It grows with the text."

  attr :send_label, :string, default: nil, doc: "Defaults to the translated \"Send\"."
  attr :stop_label, :string, default: nil, doc: "Defaults to the translated \"Stop\"."
  attr :class, :any, default: nil, doc: "Merged onto the frame, the `input_group`."

  attr :rest, :global,
    include: ~w(autocomplete),
    doc: "Spread on the form: `phx-drop-target`, `data-*`."

  slot :header, doc: "Above the text, such as the files that were added."
  slot :tools, doc: "Beside the button: `input_group_button`s and menus."

  def prompt_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id <> "-form")
    |> assign(:invalid, errors != [])
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> draw()
  end

  def prompt_input(assigns), do: assigns |> assign(:invalid, false) |> draw()

  # Not a clause of prompt_input/1: called again, it would take `invalid` for one of
  # the caller's global attributes.
  defp draw(assigns) do
    if assigns.id in [nil, ""] do
      raise ArgumentError, "<.prompt_input> needs an `id` or a `field`"
    end

    assigns =
      assigns
      |> assign_new(:name, fn -> "prompt" end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:stop?, assigns.busy and assigns.on_stop != nil)
      |> assign(:label, assigns.label || dgettext("moja_ui", "Message"))
      |> assign(:placeholder, assigns.placeholder || dgettext("moja_ui", "Write a message…"))
      |> assign(:send_label, assigns.send_label || dgettext("moja_ui", "Send"))
      |> assign(:stop_label, assigns.stop_label || dgettext("moja_ui", "Stop"))

    ~H"""
    <form
      id={@id}
      phx-hook=".PromptInput"
      phx-submit={@on_submit}
      phx-change={@on_change}
      phx-target={@target}
      data-slot="prompt-input"
      data-busy={@busy && "true"}
      data-allow-empty={@allow_empty && "true"}
      data-value={@value}
      class="group/prompt-input w-full min-w-0"
      {@rest}
    >
      <.input_group disabled={@disabled} class={@class}>
        <.input_group_addon :if={@header != []} align="block-start" class="flex-wrap">
          {render_slot(@header)}
        </.input_group_addon>
        <.input_group_textarea
          id={"#{@id}-text"}
          name={@name}
          value={@value}
          rows={@rows}
          disabled={@disabled}
          placeholder={@placeholder}
          aria-label={@label}
          aria-invalid={@invalid && "true"}
          class="max-h-48 min-h-14 overflow-y-auto"
        />
        <.input_group_addon align="block-end" class="gap-1">
          {render_slot(@tools)}
          <.input_group_button
            id={"#{@id}-send"}
            type={if @stop?, do: "button", else: "submit"}
            variant="default"
            size="icon-sm"
            label={if @stop?, do: @stop_label, else: @send_label}
            disabled={@disabled or (@busy and not @stop?)}
            phx-click={@stop? && @on_stop}
            phx-target={@stop? && @target}
            data-state={if @stop?, do: "stop", else: "send"}
            class={[
              "ms-auto",
              !@allow_empty &&
                "data-[state=send]:group-has-[textarea:placeholder-shown]/prompt-input:opacity-50"
            ]}
          >
            <.icon :if={!@stop?} name="arrow-up" />
            <.icon :if={@stop?} name="square" class="size-3 fill-current" />
          </.input_group_button>
        </.input_group_addon>
      </.input_group>
    </form>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".PromptInput">
      // Enter sends, the field grows with its text, and the text belongs to the
      // browser: it is emptied once the server has it, and no patch touches it.
      const GROWS = CSS.supports("field-sizing", "content");

      export default {
        mounted() {
          this.server = this.el.dataset.value ?? "";
          this.typed = [];

          this.el.addEventListener("keydown", (e) => {
            if (e.target !== this.field() || e.key !== "Enter" || e.shiftKey) return;
            // Enter that ends a composed word (Japanese, Chinese) is not ours;
            // Safari says so only with the old key code.
            if (e.isComposing || e.keyCode === 229) return;
            if (window.matchMedia("(hover: none) and (pointer: coarse)").matches) return;
            e.preventDefault();
            this.el.requestSubmit();
          });

          // On the form, so it comes before LiveView's own on the window.
          this.el.addEventListener("submit", (e) => {
            const ready = this.el.dataset.busy !== "true" && window.liveSocket?.isConnected() !== false;
            const text = this.field().value.trim() !== "";
            if (ready && (text || this.el.dataset.allowEmpty === "true")) {
              this.sent = this.field().value;
              return;
            }
            e.preventDefault();
            e.stopPropagation();
            this.field().focus();
          });

          this.el.addEventListener("input", (e) => {
            if (e.target !== this.field()) return;
            this.typed = [...this.typed.slice(-99), e.target.value];
            this.grow();
          });

          // LiveView takes the class off when the server has answered.
          this.answered = new MutationObserver(() => {
            const loading = this.el.classList.contains("phx-submit-loading");
            if (loading) this.sending = true;
            else if (this.sending) this.received();
          });
          this.answered.observe(this.el, { attributes: true, attributeFilter: ["class"] });
          this.grow();
        },

        beforeUpdate() {
          this.draft = this.field().value;
          this.caret = [this.field().selectionStart, this.field().selectionEnd];
        },

        updated() {
          const field = this.field();
          const value = this.el.dataset.value ?? "";
          const changed = value !== this.server;
          this.server = value;
          // A value the person typed a moment ago is only an echo of it.
          const text = changed && !this.typed.includes(value) ? value : this.draft;
          if (field.value !== text) {
            field.value = text;
            if (text === this.draft) field.setSelectionRange(...this.caret);
          }
          this.grow();
        },

        // The answer to what was sent will not come: the text stays.
        disconnected() {
          this.sending = false;
          this.sent = undefined;
        },

        destroyed() {
          this.answered.disconnect();
        },

        received() {
          this.sending = false;
          const field = this.field();
          if (this.sent === undefined || field.value !== this.sent) return;
          this.sent = undefined;
          field.value = "";
          this.typed = [""];
          this.grow();
          // The button was disabled while it was sent, which drops the focus.
          if (document.activeElement === document.body && matchMedia("(pointer: fine)").matches)
            field.focus();
        },

        field() {
          return this.el.querySelector('[data-slot="textarea"]');
        },

        grow() {
          if (GROWS) return;
          const field = this.field();
          field.style.height = "auto";
          field.style.height = field.scrollHeight + "px";
        },
      };
    </script>
    """
  end
end
