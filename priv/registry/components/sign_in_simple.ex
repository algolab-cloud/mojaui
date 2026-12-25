defmodule MojaUI.Components.SignInSimple do
  @moduledoc """
  A sign-in form in one narrow column, with a place for a second step.

  A block: markup over `field`, `input`, `checkbox`, `button`, `alert` and
  `input_otp`. It signs nobody in. The host takes the form's events (or its
  POST), checks them and says what comes next.

      <.sign_in_simple
        id="sign-in"
        form={@form}
        step={@step}
        error={@error}
        on_change="keep"
        on_submit="sign_in"
        on_back="start_again"
        forgot_href="/password/forgot"
      />

  The form's fields are `email`, `password`, `remember` and, on the second
  step, `code`.

  Give `on_change` too, and keep what it sends in the `form`: without it, a
  patch or a reconnect may empty what the person has typed.

  ## Steps

  `step="credentials"` asks for the email and the password. `step="code"` asks
  for a one-time code in an `input_otp`, in a form of its own, which sends the
  same `on_submit`. The host keeps what the first step gave; the code step sends
  `code` alone. `on_back` shows a "Back" button there.

  ## Errors

  `error` is one line about the whole attempt, announced when it appears. Say
  no more than you must: "Wrong email or password". Errors of one field come
  from the `form`, as with `<.field>`, once the field has been used.

  ## A controller that signs in

  A LiveView cannot set a session cookie. Give `action` the path that does, and
  set `trigger_action` once the values are good: the browser then posts the
  form there, with its CSRF token.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in a field submits the form, and `input_otp` has
  its own keys.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Alert, only: [alert: 1, alert_description: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Field, only: [field: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.InputOtp, only: [input_otp: 1]
  import MojaUI.Components.Label, only: [label: 1]

  @moja_ui_name "sign_in_simple"

  # 40 px under a phone's finger, shadcn's 36 px from `sm` up.
  @touch "max-sm:h-10"
  @link "rounded-md text-sm text-link underline-offset-4 hover:underline " <>
          "max-sm:inline-flex max-sm:min-h-10 max-sm:items-center"

  attr :id, :string, required: true, doc: "Part ids are derived from it."

  attr :form, Phoenix.HTML.Form,
    required: true,
    doc: "Its fields are `email`, `password`, `remember` and `code`."

  attr :step, :string,
    default: "credentials",
    values: ~w(credentials code),
    doc: "`code` is the second step."

  attr :on_submit, :any,
    default: nil,
    doc: "An event name or a `%JS{}` for `phx-submit`. Required unless `action` is given."

  attr :on_change, :any,
    default: nil,
    doc: "An event name or a `%JS{}` for `phx-change`. Keeps what is typed."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."

  attr :action, :string,
    default: nil,
    doc: "Where the browser posts the form, for a controller that sets the session."

  attr :trigger_action, :boolean,
    default: false,
    doc: "Posts the form to `action` now (`phx-trigger-action`)."

  attr :error, :string, default: nil, doc: "What went wrong with the whole attempt."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :disabled, :boolean, default: false, doc: "Turns the whole form off."
  attr :title, :string, default: nil, doc: "Defaults to \"Sign in\"."
  attr :description, :string, default: nil, doc: "A line under the title."
  attr :submit_label, :string, default: nil, doc: "Defaults to \"Sign in\"."
  attr :remember, :boolean, default: true, doc: "Shows \"Keep me signed in\"."
  attr :forgot_href, :string, default: nil, doc: "Shows \"Forgot password?\", linking there."
  attr :code_length, :integer, default: 6, doc: "The digits of the second step's code."

  attr :on_back, :any,
    default: nil,
    doc: "Shows \"Back\" on the second step and sends this event."

  attr :providers_first, :boolean,
    default: false,
    doc: "Puts `:providers` over the form, with \"or\" between them."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :logo, doc: "A mark above the title."
  slot :providers, doc: "Other ways to sign in, under the form, after \"or\"."
  slot :footer, doc: "A last line, such as a link to sign up."

  def sign_in_simple(assigns) do
    if is_nil(assigns.on_submit) and is_nil(assigns.action) do
      raise ArgumentError, "<.sign_in_simple> needs `on_submit` or `action`"
    end

    assigns =
      assigns
      |> assign(:touch, @touch)
      |> assign(:link, @link)

    ~H"""
    <div
      id={@id}
      data-slot="sign-in"
      data-step={@step}
      class={cn(["mx-auto flex w-full max-w-sm flex-col gap-6", @class])}
      {@rest}
    >
      <.auth_header
        title={
          @title ||
            if(@step == "code",
              do: dgettext("moja_ui", "Two-step check"),
              else: dgettext("moja_ui", "Sign in")
            )
        }
        description={@description}
        logo={@logo}
      />

      <.alert :if={@error} id={"#{@id}-error"} variant="destructive">
        <:icon><.icon name="circle-alert" /></:icon>
        <.alert_description>{@error}</.alert_description>
      </.alert>

      <.auth_providers
        :if={@providers != [] and @providers_first and @step == "credentials"}
        first
      >
        {render_slot(@providers)}
      </.auth_providers>

      <.form
        :if={@step == "credentials"}
        for={@form}
        id={"#{@id}-form"}
        method="post"
        action={@action}
        phx-submit={@on_submit}
        phx-change={@on_change}
        phx-target={@target}
        phx-trigger-action={@trigger_action}
      >
        <fieldset disabled={@disabled} class="grid min-w-0 gap-4">
          <.field :let={c} field={@form[:email]} label={dgettext("moja_ui", "Email")}>
            <.input {c} type="email" autocomplete="username" required class={@touch} />
          </.field>
          <.field :let={c} field={@form[:password]} label={dgettext("moja_ui", "Password")}>
            <.input {c} type="password" autocomplete="current-password" required class={@touch} />
          </.field>
          <div
            :if={@remember || @forgot_href}
            class="flex flex-wrap items-center justify-between gap-x-4 gap-y-1"
          >
            <div :if={@remember} class="flex items-center gap-2 max-sm:min-h-10">
              <.checkbox field={@form[:remember]} />
              <.label for={@form[:remember].id} class="font-normal">
                {dgettext("moja_ui", "Keep me signed in")}
              </.label>
            </div>
            <.link :if={@forgot_href} href={@forgot_href} class={cn([@link, "ms-auto"])}>
              {dgettext("moja_ui", "Forgot password?")}
            </.link>
          </div>
          <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
            {@submit_label || dgettext("moja_ui", "Sign in")}
          </.button>
        </fieldset>
      </.form>

      <.form
        :if={@step == "code"}
        for={@form}
        id={"#{@id}-code-form"}
        method="post"
        action={@action}
        phx-submit={@on_submit}
        phx-change={@on_change}
        phx-target={@target}
        phx-trigger-action={@trigger_action}
      >
        <fieldset disabled={@disabled} class="grid min-w-0 gap-4">
          <.field
            :let={c}
            field={@form[:code]}
            label={dgettext("moja_ui", "Verification code")}
            description={dgettext("moja_ui", "Enter the %{count}-digit code.", count: @code_length)}
            class="items-center text-center [&>*]:w-auto"
          >
            <.input_otp
              {c}
              length={@code_length}
              disabled={@disabled}
              required
              phx-mounted={JS.focus()}
            />
          </.field>
          <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
            {dgettext("moja_ui", "Verify")}
          </.button>
          <.button
            :if={@on_back}
            variant="ghost"
            phx-click={@on_back}
            phx-target={@target}
            class={cn(["w-full", @touch])}
          >
            <.icon name="arrow-left" class="rtl:-scale-x-100" />{dgettext("moja_ui", "Back")}
          </.button>
        </fieldset>
      </.form>

      <.auth_providers :if={@providers != [] and !@providers_first and @step == "credentials"}>
        {render_slot(@providers)}
      </.auth_providers>

      <div :if={@footer != []} class="text-center text-sm text-muted-foreground">
        {render_slot(@footer)}
      </div>
    </div>
    """
  end

  @doc "The top of a sign-in or sign-up form: the mark, the title and a line under it."
  attr :title, :string, required: true
  attr :description, :string, default: nil
  attr :logo, :list, default: [], doc: "The block's `:logo` slot."

  def auth_header(assigns) do
    ~H"""
    <div class="flex flex-col items-center gap-2 text-center">
      <div :if={@logo != []} class="mb-2 flex">{render_slot(@logo)}</div>
      <h1 class="text-xl font-semibold tracking-tight">{@title}</h1>
      <p :if={@description} class="text-sm text-muted-foreground">{@description}</p>
    </div>
    """
  end

  @doc "Other ways in, under an \"or\" line, or over it with `first`."
  attr :first, :boolean, default: false
  slot :inner_block, required: true

  def auth_providers(assigns) do
    ~H"""
    <div class={["flex gap-4", if(@first, do: "flex-col-reverse", else: "flex-col")]}>
      <div class="flex items-center gap-3 text-xs text-muted-foreground">
        <span class="h-px flex-1 bg-border" aria-hidden="true"></span>
        {dgettext("moja_ui", "or")}
        <span class="h-px flex-1 bg-border" aria-hidden="true"></span>
      </div>
      <div class="grid gap-2 *:min-w-0 *:whitespace-normal">{render_slot(@inner_block)}</div>
    </div>
    """
  end
end
