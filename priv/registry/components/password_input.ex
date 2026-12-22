defmodule MojaUI.Components.PasswordInput do
  @moduledoc """
  A password field with a button to show and hide what is typed, a Caps Lock notice and an optional strength line.

  Class B: markup plus a colocated hook (`.PasswordInput`), no UI SDK. There is
  no APG pattern for it. The box is `input`'s: `h-9`, `rounded-md`, a 1 px
  border. `size="sm"` gives `h-8`.

      <.field :let={c} field={@form[:password]} label="Password">
        <.password_input {c} autocomplete="new-password" strength={@strength} />
      </.field>

  `autocomplete` is `current-password` unless you give another one.

  ## Showing the password

  The button at the end switches the field between hidden and shown. It is a
  toggle button named "Show password", pressed while the password shows. The
  field is hidden again when its form is submitted, so a password manager sees a
  password field.

  ## Strength

  The server judges the password and passes `strength`: `0` (nothing to say),
  `1` weak, `2` fair, `3` good or `4` strong. `nil`, the default, draws no line.
  The level is written in words beside the line, is read out when it changes and
  is part of the input's description.

  ## Caps Lock

  A notice shows under the field while it has the focus and Caps Lock is on.

  ## The server owns the value

  `value` (or the form field's value) is written to the input as for `input`.
  After a patch the typed password stays; it is replaced only when the server's
  value has changed since the last patch.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves from the field to the show button |
  | `Enter`, `Space` | On the button, shows or hides the password |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "password_input"
  @default_size MojaUI.default(:size, "default")

  # The box of `input`, with the text-field focus recipe on the wrapper.
  @styles [
    base:
      "flex w-full min-w-0 items-center overflow-hidden rounded-md border border-input " <>
        "bg-transparent shadow-xs transition-[color,box-shadow] motion-reduce:transition-none " <>
        "dark:bg-input/30 " <>
        "has-[input:focus-visible]:ring-[1.5px] has-[input:focus-visible]:ring-inset " <>
        "has-[input:focus-visible]:ring-ring " <>
        "has-[input[aria-invalid=true]]:border-destructive " <>
        "has-[input[aria-invalid=true]]:ring-destructive/20 " <>
        "has-[input[aria-invalid=true]:focus-visible]:ring-destructive " <>
        "dark:has-[input[aria-invalid=true]]:ring-destructive/40 " <>
        "has-[input:disabled]:cursor-not-allowed has-[input:disabled]:opacity-50",
    variants: [
      size: %{"default" => "h-9", "sm" => "h-8"}
    ],
    defaults: [size: @default_size]
  ]

  @field_class "h-full min-w-0 flex-1 bg-transparent ps-3 pe-1 py-1 text-base outline-none " <>
                 "selection:bg-primary selection:text-primary-foreground " <>
                 "placeholder:text-muted-foreground disabled:cursor-not-allowed md:text-sm"

  @button_class "inline-flex h-full w-10 shrink-0 items-center justify-center rounded-md " <>
                  "text-muted-foreground transition-colors hover:text-foreground " <>
                  "motion-reduce:transition-none focus-visible:-outline-offset-2 " <>
                  "disabled:pointer-events-none"

  attr :id, :string,
    default: nil,
    doc:
      "The input's id, so a `<label for>` names it. Required unless `field` is given. " <>
        "The hook's element is `\"\#{id}-root\"`."

  attr :name, :string, doc: "The name the password is sent under. With `field`, it comes from it."

  attr :value, :any, doc: "The password the server holds. With `field`, from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:password]`. Gives id, name, value and `aria-invalid`."

  attr :strength, :integer,
    default: nil,
    values: [nil, 0, 1, 2, 3, 4],
    doc: "The level the server gives, `0` to `4`. `nil` draws no strength line."

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm),
    doc: "`default` is `h-9` (36 px), `sm` is `h-8`."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged into the classes of the box, so the caller wins."

  attr :rest, :global,
    include: ~w(autocomplete autofocus form maxlength minlength pattern placeholder readonly
                required),
    doc: "Spread on the `input`: `placeholder`, `autocomplete`, `aria-*`, `phx-*`."

  def password_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> password_input()
  end

  def password_input(%{id: nil}) do
    raise ArgumentError,
          "password_input needs an `id` (or a `field`), so a label can name it and the hook has an element"
  end

  def password_input(assigns) do
    strength? = assigns.strength != nil
    rest = Map.put_new(assigns.rest, :autocomplete, "current-password")

    describedby =
      [rest[:"aria-describedby"], strength? && "#{assigns.id}-strength"]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    rest =
      if describedby == "", do: rest, else: Map.put(rest, :"aria-describedby", describedby)

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:rest, rest)
      |> assign(:strength?, strength?)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:field_class, @field_class)
      |> assign(:button_class, @button_class)

    ~H"""
    <div
      id={"#{@id}-root"}
      phx-hook=".PasswordInput"
      data-slot="password-input"
      data-moja-value={to_string(@value)}
      class="group/password w-full min-w-0"
    >
      <div data-slot="password-input-box" class={@classes}>
        <input
          type="password"
          id={@id}
          name={@name}
          value={to_string(@value)}
          disabled={@disabled}
          spellcheck="false"
          autocapitalize="none"
          data-password-input
          class={@field_class}
          {@rest}
        />
        <button
          type="button"
          aria-controls={@id}
          aria-label={dgettext("moja_ui", "Show password")}
          aria-pressed="false"
          disabled={@disabled}
          data-password-toggle
          class={@button_class}
        >
          <.icon name="eye" class="group-data-[visible]/password:hidden" />
          <.icon name="eye-off" class="hidden group-data-[visible]/password:block" />
        </button>
      </div>
      <p role="status" class="text-xs text-warning">
        <span hidden data-password-caps class="mt-1.5 flex items-center gap-1.5">
          <.icon name="triangle-alert" class="size-3.5" />
          {dgettext("moja_ui", "Caps Lock is on")}
        </span>
      </p>
      <div
        :if={@strength?}
        data-slot="password-strength"
        data-level={@strength}
        class="mt-2 flex items-center gap-3"
      >
        <span aria-hidden="true" class="flex h-1 flex-1 gap-1">
          <span
            :for={step <- 1..4}
            class={["h-full flex-1 rounded-full", fill(step, @strength)]}
          />
        </span>
        <span
          id={"#{@id}-strength"}
          aria-live="polite"
          class="min-w-14 text-end text-xs text-muted-foreground"
        >
          <%= if @strength > 0 do %>
            <span class="sr-only">{dgettext("moja_ui", "Password strength:")}</span>
            {word(@strength)}
          <% end %>
        </span>
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".PasswordInput">
      // Shows and hides the password, keeps what was typed across patches and
      // says when Caps Lock is on. The server's value is written without an
      // event, so nothing echoes back.
      export default {
        mounted() {
          this.visible = false;
          this.caps = false;
          this.server = this.el.dataset.mojaValue || "";
          this.find();

          // Keep the focus and the caret in the field while the button is pressed.
          this.el.addEventListener("mousedown", (e) => {
            if (e.target.closest("[data-password-toggle]")) e.preventDefault();
          });
          this.el.addEventListener("click", (e) => {
            const button = e.target.closest("[data-password-toggle]");
            if (!button || button.disabled) return;
            this.visible = !this.visible;
            this.paint();
          });
          for (const type of ["keydown", "keyup", "mousedown"]) {
            this.el.addEventListener(type, (e) => {
              if (!e.target.matches("[data-password-input]") || !e.getModifierState) return;
              this.caps = e.getModifierState("CapsLock");
              this.paint();
            });
          }
          this.el.addEventListener("focusout", (e) => {
            if (!e.target.matches("[data-password-input]")) return;
            this.caps = false;
            this.paint();
          });
          this.onSubmit = (e) => {
            if (e.target !== this.input.form) return;
            this.visible = false;
            this.paint();
          };
          document.addEventListener("submit", this.onSubmit, true);
          this.paint();
        },

        beforeUpdate() {
          // A patch resets an unfocused input to the server's rendering.
          this.kept = this.input.value;
        },

        updated() {
          this.find();
          const server = this.el.dataset.mojaValue || "";
          let value = this.kept ?? this.input.value;
          if (server !== this.server) {
            this.server = server;
            // The server giving back the start of what is being typed is no news.
            if (server === "" || !value.startsWith(server)) value = server;
          }
          if (this.input.value !== value) this.input.value = value;
          this.paint();
        },

        destroyed() {
          document.removeEventListener("submit", this.onSubmit, true);
        },

        find() {
          this.input = this.el.querySelector("[data-password-input]");
          this.button = this.el.querySelector("[data-password-toggle]");
          this.notice = this.el.querySelector("[data-password-caps]");
        },

        paint() {
          // LiveView calls the hook only for an element that differs from the
          // server's rendering, and a typed value is no attribute.
          this.el.dataset.live = "";
          const type = this.visible ? "text" : "password";
          if (this.input.type !== type) this.input.type = type;
          this.button.setAttribute("aria-pressed", String(this.visible));
          this.el.toggleAttribute("data-visible", this.visible);
          this.notice.hidden = !this.caps;
        },
      };
    </script>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  # `warning` is for text and dots, so the low levels are two shades of destructive.
  defp fill(step, level) when step > level, do: "bg-muted"
  defp fill(_step, 1), do: "bg-destructive"
  defp fill(_step, 2), do: "bg-destructive/60"
  defp fill(_step, 3), do: "bg-primary"
  defp fill(_step, 4), do: "bg-success"

  defp word(1), do: dgettext("moja_ui", "Weak")
  defp word(2), do: dgettext("moja_ui", "Fair")
  defp word(3), do: dgettext("moja_ui", "Good")
  defp word(4), do: dgettext("moja_ui", "Strong")
end
