defmodule MojaUI.Components.SignInEmail do
  @moduledoc """
  A sign-in form that asks for an email only, then says where to look for the link.

  A block, for signing in without a password. It sends no email and signs nobody
  in: the host takes `on_submit`, sends the link and sets `step="sent"`.

      <.sign_in_email id="sign-in" form={@form} step={@step} on_change="keep"
        on_submit="send" on_resend="send" on_back="start_again" />

  The form's one field is `email`.

  ## Steps

  `step="email"` asks for the email. `step="sent"` names the address the link
  went to. There `on_resend` shows "Send it again"; while `resend_in` is more
  than 0 the button waits and shows the seconds, which the host counts down.
  `on_back` lets the person give another email.

  Say the same whether the address has an account or not. A page that answers
  "no such account" tells anybody who has one.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in the field submits the form.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Alert, only: [alert: 1, alert_description: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Field, only: [field: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.SignInSimple, only: [auth_header: 1, auth_providers: 1]

  @moja_ui_name "sign_in_email"

  @touch "max-sm:h-10"

  attr :id, :string, required: true, doc: "Part ids are derived from it."
  attr :form, Phoenix.HTML.Form, required: true, doc: "Its field is `email`."

  attr :step, :string,
    default: "email",
    values: ~w(email sent),
    doc: "`sent` says where the link went."

  attr :on_submit, :any, required: true, doc: "An event name or a `%JS{}` for `phx-submit`."
  attr :on_change, :any, default: nil, doc: "An event name or a `%JS{}` for `phx-change`."
  attr :on_resend, :any, default: nil, doc: "Shows \"Send it again\" and sends this event."
  attr :resend_in, :integer, default: 0, doc: "The seconds until it may be sent again."
  attr :on_back, :any, default: nil, doc: "Shows \"Use another email\" and sends this event."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :error, :string, default: nil, doc: "What went wrong with the whole attempt."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :disabled, :boolean, default: false, doc: "Turns the whole form off."
  attr :description, :string, default: nil, doc: "A line under the title."

  attr :title, :string, default: nil, doc: "Defaults to \"Sign in\"."
  attr :submit_label, :string, default: nil, doc: "Defaults to \"Continue with email\"."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :logo, doc: "A mark above the title."
  slot :providers, doc: "Other ways in, under the form, after \"or\"."
  slot :note, doc: "The small print at the end."

  def sign_in_email(assigns) do
    assigns = assign(assigns, :touch, @touch)

    ~H"""
    <div
      id={@id}
      data-slot="sign-in"
      data-step={@step}
      class={cn(["mx-auto flex w-full max-w-sm flex-col gap-6", @class])}
      {@rest}
    >
      <.link_sent
        :if={@step == "sent"}
        id={"#{@id}-sent"}
        email={@form[:email].value}
        on_resend={@on_resend}
        resend_in={@resend_in}
        on_back={@on_back}
        target={@target}
        loading={@loading}
      />
      <%= if @step == "email" do %>
        <.auth_header
          title={@title || dgettext("moja_ui", "Sign in")}
          description={@description}
          logo={@logo}
        />
        <.alert :if={@error} id={"#{@id}-error"} variant="destructive">
          <:icon><.icon name="circle-alert" /></:icon>
          <.alert_description>{@error}</.alert_description>
        </.alert>
        <.form
          for={@form}
          id={"#{@id}-form"}
          phx-submit={@on_submit}
          phx-change={@on_change}
          phx-target={@target}
        >
          <fieldset disabled={@disabled} class="grid min-w-0 gap-4">
            <.field :let={c} field={@form[:email]} label={dgettext("moja_ui", "Email")}>
              <.input {c} type="email" autocomplete="email" required class={@touch} />
            </.field>
            <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
              {@submit_label || dgettext("moja_ui", "Continue with email")}
            </.button>
          </fieldset>
        </.form>
        <.auth_providers :if={@providers != []}>{render_slot(@providers)}</.auth_providers>
        <div
          :if={@note != []}
          class="text-center text-xs text-balance text-muted-foreground [&_a]:text-foreground [&_a]:underline [&_a]:underline-offset-4"
        >
          {render_slot(@note)}
        </div>
      <% end %>
    </div>
    """
  end

  @doc "\"Look in your email\": where a link went, with a way to send it again."
  attr :id, :string, required: true
  attr :email, :string, default: nil, doc: "Where the link went."
  attr :title, :string, default: nil, doc: "Defaults to \"Look in your email\"."
  attr :on_resend, :any, default: nil, doc: "Shows \"Send it again\" and sends this event."
  attr :resend_in, :integer, default: 0, doc: "The seconds until it may be sent again."
  attr :on_back, :any, default: nil, doc: "Shows \"Use another email\" and sends this event."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :loading, :boolean, default: false

  def link_sent(assigns) do
    assigns = assign(assigns, :touch, @touch)

    ~H"""
    <div id={@id} data-slot="link-sent" class="flex flex-col gap-6">
      <div class="flex flex-col items-center gap-2 text-center">
        <span class="mb-2 grid size-12 place-items-center rounded-lg bg-muted">
          <.icon name="mail" class="size-6" />
        </span>
        <h1
          id={"#{@id}-title"}
          tabindex="-1"
          phx-mounted={JS.focus()}
          class="text-xl font-semibold tracking-tight outline-none"
        >
          {@title || dgettext("moja_ui", "Look in your email")}
        </h1>
        <p role="status" class="text-sm text-balance text-muted-foreground">
          {dgettext("moja_ui", "We sent a link to")}
          <bdi class="font-medium break-all text-foreground">{@email}</bdi>
        </p>
        <p class="text-sm text-balance text-muted-foreground">
          {dgettext("moja_ui", "It may take a minute. Look in the spam folder too.")}
        </p>
      </div>
      <div class="grid gap-2">
        <.button
          :if={@on_resend}
          id={"#{@id}-resend"}
          variant="outline"
          phx-click={@on_resend}
          phx-target={@target}
          disabled={@resend_in > 0}
          loading={@loading}
          class={cn(["w-full tabular-nums", @touch])}
        >
          {if @resend_in > 0,
            do: dgettext("moja_ui", "Send it again in %{seconds} s", seconds: @resend_in),
            else: dgettext("moja_ui", "Send it again")}
        </.button>
        <.button
          :if={@on_back}
          id={"#{@id}-back"}
          variant="ghost"
          phx-click={@on_back}
          phx-target={@target}
          class={cn(["w-full", @touch])}
        >
          <.icon name="arrow-left" class="rtl:-scale-x-100" />{dgettext(
            "moja_ui",
            "Use another email"
          )}
        </.button>
      </div>
    </div>
    """
  end
end
