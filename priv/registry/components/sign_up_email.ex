defmodule MojaUI.Components.SignUpEmail do
  @moduledoc """
  A form that starts an account with an email only, then says where to look for the link.

  A block: `sign_in_email` with the words of a new account.
  It makes nothing: the host sends the link and sets `step="sent"`.

      <.sign_up_email id="sign-up" form={@form} step={@step} on_change="keep"
        on_submit="send" on_resend="send" on_back="start_again" />

  The form's field is `email`. The name and the rest are asked once the link
  is opened, when the email is known to be right.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in the field submits the form.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.SignInEmail, only: [sign_in_email: 1]

  @moja_ui_name "sign_up_email"

  # What goes on to `sign_in_email` as it is.
  @passed ~w(id form step on_submit on_change on_resend resend_in on_back target error loading disabled title description submit_label class rest logo providers note)a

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

  attr :title, :string, default: nil, doc: "Defaults to \"Create an account\"."
  attr :submit_label, :string, default: nil, doc: "Defaults to \"Continue with email\"."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :logo, doc: "A mark above the title."
  slot :providers, doc: "Other ways in, under the form, after \"or\"."
  slot :note, doc: "The small print at the end."

  def sign_up_email(assigns) do
    title = assigns.title || dgettext("moja_ui", "Create an account")
    assigns = assign(assigns, :passed, assigns |> Map.take(@passed) |> Map.put(:title, title))

    ~H"""
    <.sign_in_email {@passed} />
    """
  end
end
