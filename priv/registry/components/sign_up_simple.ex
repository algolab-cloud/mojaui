defmodule MojaUI.Components.SignUpSimple do
  @moduledoc """
  A form that makes an account, in one narrow column.

  A block: markup over `field`, `input`, `checkbox`, `button` and `alert`, with
  the header and the "or" line of `sign_in_simple`. It creates nothing. The host
  takes the form's events (or its POST) and checks them.

      <.sign_up_simple
        id="sign-up"
        form={@form}
        on_change="check"
        on_submit="create"
        password_hint="At least 12 characters."
        terms="I accept the terms of use"
        terms_href="/terms"
      />

  The form's fields are `name`, `email`, `password` and `terms`.

  ## Errors

  `error` is one line about the whole attempt, announced when it appears.
  Errors of one field come from the `form`, as with `<.field>`, once the field
  has been used. The host sets the password's rules and says them in
  `password_hint`.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in a field submits the form.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Alert, only: [alert: 1, alert_description: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Field, only: [field: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]

  import MojaUI.Components.SignInSimple, only: [auth_header: 1, auth_providers: 1]

  @moja_ui_name "sign_up_simple"

  @touch "max-sm:h-10"

  attr :id, :string, required: true, doc: "Part ids are derived from it."

  attr :form, Phoenix.HTML.Form,
    required: true,
    doc: "Its fields are `name`, `email`, `password` and `terms`."

  attr :on_submit, :any,
    default: nil,
    doc: "An event name or a `%JS{}` for `phx-submit`. Required unless `action` is given."

  attr :on_change, :any, default: nil, doc: "An event name or a `%JS{}` for `phx-change`."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :action, :string, default: nil, doc: "Where the browser posts the form."

  attr :trigger_action, :boolean,
    default: false,
    doc: "Posts the form to `action` now (`phx-trigger-action`)."

  attr :error, :string, default: nil, doc: "What went wrong with the whole attempt."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :disabled, :boolean, default: false, doc: "Turns the whole form off."
  attr :title, :string, default: nil, doc: "Defaults to \"Create an account\"."
  attr :description, :string, default: nil, doc: "A line under the title."
  attr :submit_label, :string, default: nil, doc: "Defaults to \"Create account\"."
  attr :show_name, :boolean, default: true, doc: "Asks for the person's name."
  attr :password_hint, :string, default: nil, doc: "The password's rules, under the field."

  attr :confirm, :boolean,
    default: false,
    doc: "Asks for the password twice: the field `password_confirmation`."

  attr :providers_first, :boolean,
    default: false,
    doc: "Puts `:providers` over the form, with \"or\" between them."

  attr :terms, :string,
    default: nil,
    doc: "The words beside a checkbox the person must tick. No checkbox without them."

  attr :terms_href, :string, default: nil, doc: "Where the terms are read."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :logo, doc: "A mark above the title."
  slot :providers, doc: "Other ways to sign up, under the form, after \"or\"."
  slot :footer, doc: "A last line, such as a link to sign in."

  def sign_up_simple(assigns) do
    if is_nil(assigns.on_submit) and is_nil(assigns.action) do
      raise ArgumentError, "<.sign_up_simple> needs `on_submit` or `action`"
    end

    assigns = assign(assigns, :touch, @touch)

    ~H"""
    <div
      id={@id}
      data-slot="sign-up"
      class={cn(["mx-auto flex w-full max-w-sm flex-col gap-6", @class])}
      {@rest}
    >
      <.auth_header
        title={@title || dgettext("moja_ui", "Create an account")}
        description={@description}
        logo={@logo}
      />

      <.alert :if={@error} id={"#{@id}-error"} variant="destructive">
        <:icon><.icon name="circle-alert" /></:icon>
        <.alert_description>{@error}</.alert_description>
      </.alert>

      <.auth_providers :if={@providers != [] and @providers_first} first>
        {render_slot(@providers)}
      </.auth_providers>

      <.form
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
          <.field :let={c} :if={@show_name} field={@form[:name]} label={dgettext("moja_ui", "Name")}>
            <.input {c} autocomplete="name" required class={@touch} />
          </.field>
          <.field :let={c} field={@form[:email]} label={dgettext("moja_ui", "Email")}>
            <.input {c} type="email" autocomplete="email" required class={@touch} />
          </.field>
          <.field
            :let={c}
            field={@form[:password]}
            label={dgettext("moja_ui", "Password")}
            description={@password_hint}
          >
            <.input {c} type="password" autocomplete="new-password" required class={@touch} />
          </.field>
          <.field
            :let={c}
            :if={@confirm}
            field={@form[:password_confirmation]}
            label={dgettext("moja_ui", "Password again")}
          >
            <.input {c} type="password" autocomplete="new-password" required class={@touch} />
          </.field>
          <div :if={@terms} class="grid gap-1">
            <.field
              :let={c}
              field={@form[:terms]}
              label={@terms}
              orientation="horizontal"
              class="max-sm:min-h-10 [&>[data-slot=checkbox-wrapper]]:order-first"
            >
              <.checkbox
                field={@form[:terms]}
                required
                aria-invalid={c[:"aria-invalid"]}
                aria-describedby={c[:"aria-describedby"]}
              />
            </.field>
            <.link
              :if={@terms_href}
              href={@terms_href}
              target="_blank"
              class="w-fit rounded-md ps-7 text-sm text-link underline-offset-4 hover:underline max-sm:inline-flex max-sm:min-h-10 max-sm:items-center"
            >
              {dgettext("moja_ui", "Read the terms")}
            </.link>
          </div>
          <.button type="submit" loading={@loading} class={cn(["w-full", @touch])}>
            {@submit_label || dgettext("moja_ui", "Create account")}
          </.button>
        </fieldset>
      </.form>

      <.auth_providers :if={@providers != [] and !@providers_first}>
        {render_slot(@providers)}
      </.auth_providers>

      <div :if={@footer != []} class="text-center text-sm text-muted-foreground">
        {render_slot(@footer)}
      </div>
    </div>
    """
  end
end
