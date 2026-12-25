defmodule MojaUI.Components.SignInReset do
  @moduledoc """
  A forgotten password from start to end: ask for a link, choose a new password, done.

  A block. It changes no password: the host sends the link, checks it, and saves.
  `step` says which of the five pages shows.

      <.sign_in_reset id="reset" step={@step} form={@form} on_change="keep"
        on_submit="next" on_resend="send" sign_in_href="/sign-in" />

  | Step | What it shows |
  |---|---|
  | `ask` | A form with the field `email` |
  | `sent` | Where the link went, and a way to send it again |
  | `new` | A form with `password` and `password_confirmation` |
  | `done` | That the password is changed, with a link to sign in |
  | `expired` | That the link no longer works, with a button for a new one |

  The link in the email opens your page with `step="new"`, or `expired`.
  `strength`, from 0 to 4, comes from the host as on `password_input`.

  Say the same whether the address has an account or not.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in a field submits the form.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Alert, only: [alert: 1, alert_description: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Field, only: [field: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.PasswordInput, only: [password_input: 1]
  import MojaUI.Components.SignInEmail, only: [link_sent: 1]
  import MojaUI.Components.SignInMuted, only: [auth_page: 1]

  @moja_ui_name "sign_in_reset"

  @touch "max-sm:h-10"

  attr :id, :string, required: true, doc: "Part ids are derived from it."

  attr :form, Phoenix.HTML.Form,
    required: true,
    doc: "Its fields are `email`, `password` and `password_confirmation`."

  attr :step, :string,
    default: "ask",
    values: ~w(ask sent new done expired),
    doc: "Which page shows."

  attr :on_submit, :any,
    required: true,
    doc: "An event name or a `%JS{}` for the `phx-submit` of both forms."

  attr :on_change, :any, default: nil, doc: "An event name or a `%JS{}` for `phx-change`."
  attr :on_resend, :any, default: nil, doc: "Shows \"Send it again\" and sends this event."
  attr :resend_in, :integer, default: 0, doc: "The seconds until it may be sent again."

  attr :on_restart, :any,
    default: nil,
    doc: "Goes back to `ask`, from `sent` and `expired`."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :sign_in_href, :string, default: nil, doc: "Where the person signs in."
  attr :strength, :integer, default: nil, doc: "How strong the new password is, 0 to 4."
  attr :password_hint, :string, default: nil, doc: "The password's rules, under the field."
  attr :error, :string, default: nil, doc: "What went wrong with the whole attempt."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :logo, doc: "Your mark and name, over the card."
  slot :note, doc: "The small print under the card."

  def sign_in_reset(assigns) do
    assigns = assign(assigns, :touch, @touch)

    ~H"""
    <.auth_page id={"#{@id}-page"} logo={@logo} note={@note} class={@class} {@rest}>
      <div id={@id} data-slot="sign-in-reset" data-step={@step} class="flex flex-col gap-6">
        <.reset_head :if={@step == "ask"} id={@id} icon="lock">
          <:title>{dgettext("moja_ui", "Forgot your password?")}</:title>
          {dgettext("moja_ui", "Give your email and we send a link to choose a new one.")}
        </.reset_head>
        <.reset_head :if={@step == "new"} id={@id} icon="key-round">
          <:title>{dgettext("moja_ui", "Choose a new password")}</:title>
          {dgettext("moja_ui", "You will use it the next time you sign in.")}
        </.reset_head>
        <.reset_head :if={@step == "done"} id={@id} icon="circle-check" focus>
          <:title>{dgettext("moja_ui", "Your password is changed")}</:title>
          {dgettext("moja_ui", "Sign in with the new one.")}
        </.reset_head>
        <.reset_head :if={@step == "expired"} id={@id} icon="triangle-alert" focus>
          <:title>{dgettext("moja_ui", "This link no longer works")}</:title>
          {dgettext("moja_ui", "A link works once and for a short time. Ask for a new one.")}
        </.reset_head>

        <.alert :if={@error} id={"#{@id}-error"} variant="destructive">
          <:icon><.icon name="circle-alert" /></:icon>
          <.alert_description>{@error}</.alert_description>
        </.alert>

        <.form
          :if={@step == "ask"}
          for={@form}
          id={"#{@id}-ask-form"}
          phx-submit={@on_submit}
          phx-change={@on_change}
          phx-target={@target}
          class="grid gap-4"
        >
          <.field :let={c} field={@form[:email]} label={dgettext("moja_ui", "Email")}>
            <.input {c} type="email" autocomplete="email" required class={@touch} />
          </.field>
          <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
            {dgettext("moja_ui", "Send the link")}
          </.button>
        </.form>

        <.link_sent
          :if={@step == "sent"}
          id={"#{@id}-sent"}
          email={@form[:email].value}
          on_resend={@on_resend}
          resend_in={@resend_in}
          on_back={@on_restart}
          target={@target}
          loading={@loading}
        />

        <.form
          :if={@step == "new"}
          for={@form}
          id={"#{@id}-new-form"}
          phx-submit={@on_submit}
          phx-change={@on_change}
          phx-target={@target}
          class="grid gap-4"
        >
          <.field
            :let={c}
            field={@form[:password]}
            label={dgettext("moja_ui", "New password")}
            description={@password_hint}
          >
            <.password_input
              {c}
              strength={@strength}
              autocomplete="new-password"
              required
              class={@touch}
            />
          </.field>
          <.field
            :let={c}
            field={@form[:password_confirmation]}
            label={dgettext("moja_ui", "Password again")}
          >
            <.password_input {c} autocomplete="new-password" required class={@touch} />
          </.field>
          <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
            {dgettext("moja_ui", "Save the new password")}
          </.button>
        </.form>

        <.button
          :if={@step == "expired" && @on_restart}
          id={"#{@id}-restart"}
          phx-click={@on_restart}
          phx-target={@target}
          class={cn(["w-full", @touch])}
        >
          {dgettext("moja_ui", "Ask for a new link")}
        </.button>

        <.button
          :if={@sign_in_href}
          href={@sign_in_href}
          variant={if @step == "done", do: "default", else: "ghost"}
          class={cn(["w-full", @step == "sent" && "-mt-4", @touch])}
        >
          <.icon :if={@step != "done"} name="arrow-left" class="rtl:-scale-x-100" />
          {back_text(@step)}
        </.button>
      </div>
    </.auth_page>
    """
  end

  defp back_text("done"), do: dgettext("moja_ui", "Sign in")
  defp back_text(_step), do: dgettext("moja_ui", "Back to sign in")

  attr :id, :string, required: true
  attr :icon, :string, required: true
  attr :focus, :boolean, default: false, doc: "Moves the focus here, where no field takes it."
  slot :title, required: true
  slot :inner_block, required: true

  defp reset_head(assigns) do
    ~H"""
    <div class="flex flex-col items-center gap-2 text-center">
      <span class="mb-2 grid size-12 place-items-center rounded-lg bg-muted">
        <.icon name={@icon} class="size-6" />
      </span>
      <h1
        id={"#{@id}-title"}
        tabindex="-1"
        phx-mounted={@focus && JS.focus()}
        class="text-xl font-semibold tracking-tight outline-none"
      >
        {render_slot(@title)}
      </h1>
      <p class="text-sm text-balance text-muted-foreground">{render_slot(@inner_block)}</p>
    </div>
    """
  end
end
