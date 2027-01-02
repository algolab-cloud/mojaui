defmodule Parity.Cases.SignUpEmail do
  use Parity.Cases
  import MojaUI.Components.SignUpEmail

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"email default",
       ~H|<.sign_up_email id="sue" form={@form} on_submit="send" on_change="keep" />|},
      {"custom title and sent", ~H|<.sign_up_email
  id="sue"
  form={@form}
  step="sent"
  title="Join"
  on_submit="send"
  on_resend="again"
  on_back="back"
/>|}
    ]
  end
end
