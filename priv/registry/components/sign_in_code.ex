defmodule MojaUI.Components.SignInCode do
  @moduledoc """
  A page of its own for a one-time code, with where it went and a way to get another.

  A block over `input_otp`. It sends and checks no code: the host takes
  `on_submit` with the field `code`, and `on_resend`.

      <.sign_in_code id="code" form={@form} destination="0712 ••• 345" on_change="keep"
        on_submit="check" on_resend="send" resend_in={@seconds} on_back="start_again" />

  `destination` says where the code went. Show only a part of it: the person
  knows the rest. While `resend_in` is more than 0 the "Send a new code" button
  waits and shows the seconds, which the host counts down.

  After a wrong code set `error` and empty the form's `code`. The message is
  announced, and the field is ready for the next try.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in the code submits it, and `input_otp` has its
  own keys.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Alert, only: [alert: 1, alert_description: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Field, only: [field: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.InputOtp, only: [input_otp: 1]
  import MojaUI.Components.SignInMuted, only: [auth_page: 1]

  @moja_ui_name "sign_in_code"

  @touch "max-sm:h-10"

  attr :id, :string, required: true, doc: "Part ids are derived from it."
  attr :form, Phoenix.HTML.Form, required: true, doc: "Its field is `code`."
  attr :length, :integer, default: 6, doc: "The digits of the code."

  attr :groups, :list,
    default: nil,
    doc: "How the digits stand together, as on `input_otp`: `[3, 3]`. Defaults to one group."

  attr :destination, :string, default: nil, doc: "Where the code went, partly hidden."
  attr :on_submit, :any, required: true, doc: "An event name or a `%JS{}` for `phx-submit`."
  attr :on_change, :any, default: nil, doc: "An event name or a `%JS{}` for `phx-change`."
  attr :on_resend, :any, default: nil, doc: "Shows \"Send a new code\" and sends this event."
  attr :resend_in, :integer, default: 0, doc: "The seconds until a new one may be sent."
  attr :on_back, :any, default: nil, doc: "Shows \"Back\" and sends this event."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :error, :string, default: nil, doc: "What went wrong, such as \"That code is wrong\"."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :disabled, :boolean, default: false, doc: "Turns the whole form off."
  attr :title, :string, default: nil, doc: "Defaults to \"Enter the code\"."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :logo, doc: "Your mark and name, over the card."
  slot :note, doc: "The small print under the card, such as whom to call for help."

  def sign_in_code(assigns) do
    assigns = assign(assigns, :touch, @touch)

    ~H"""
    <.auth_page id={"#{@id}-page"} logo={@logo} note={@note} class={@class} {@rest}>
      <div id={@id} data-slot="sign-in-code" class="flex flex-col gap-6">
        <div class="flex flex-col items-center gap-2 text-center">
          <span class="mb-2 grid size-12 place-items-center rounded-lg bg-muted">
            <.icon name="key-round" class="size-6" />
          </span>
          <h1 class="text-xl font-semibold tracking-tight">
            {@title || dgettext("moja_ui", "Enter the code")}
          </h1>
          <p :if={@destination} class="text-sm text-balance text-muted-foreground">
            {dgettext("moja_ui", "We sent it to")}
            <bdi class="font-medium text-foreground">{@destination}</bdi>
          </p>
        </div>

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
            <.field
              :let={c}
              field={@form[:code]}
              label={dgettext("moja_ui", "Verification code")}
              description={dgettext("moja_ui", "Enter the %{count}-digit code.", count: @length)}
              class="items-center text-center [&>*]:w-auto"
            >
              <.input_otp
                {c}
                length={@length}
                groups={@groups || [@length]}
                disabled={@disabled}
                required
                phx-mounted={JS.focus()}
              />
            </.field>
            <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
              {dgettext("moja_ui", "Verify")}
            </.button>
          </fieldset>
        </.form>

        <div :if={@on_resend || @on_back} class="grid gap-2">
          <.button
            :if={@on_resend}
            id={"#{@id}-resend"}
            variant="ghost"
            phx-click={@on_resend}
            phx-target={@target}
            disabled={@resend_in > 0 || @disabled}
            class={cn(["w-full tabular-nums", @touch])}
          >
            {if @resend_in > 0,
              do: dgettext("moja_ui", "Send a new code in %{seconds} s", seconds: @resend_in),
              else: dgettext("moja_ui", "Send a new code")}
          </.button>
          <.button
            :if={@on_back}
            id={"#{@id}-back"}
            variant="ghost"
            phx-click={@on_back}
            phx-target={@target}
            class={cn(["w-full", @touch])}
          >
            <.icon name="arrow-left" class="rtl:-scale-x-100" />{dgettext("moja_ui", "Back")}
          </.button>
        </div>
      </div>
    </.auth_page>
    """
  end
end
