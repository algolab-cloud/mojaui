defmodule Parity.Cases.SignInEmail do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.SignInEmail

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"email default",
       ~H|<.sign_in_email id="se" form={@form} on_submit="send" on_change="keep" />|},
      {"email error loading slots",
       ~H"""
       <.sign_in_email
         id="se"
         form={@form}
         on_submit="send"
         error="Try again"
         loading
         disabled
         title="Enter email"
         description="No password"
         submit_label="Send"
         class="mt-4"
       >
         <:logo><span>L</span></:logo>
         <:providers><.button variant="outline">SSO</.button></:providers>
         <:note>Terms</:note>
       </.sign_in_email>
       """},
      {"sent countdown", ~H|<.sign_in_email
  id="se"
  form={@form}
  step="sent"
  on_submit="send"
  on_resend="again"
  resend_in={12}
  on_back="back"
/>|},
      {"sent ready", ~H|<.link_sent
  id="ls"
  email="a@example.com"
  title="Check inbox"
  on_resend="again"
  on_back="back"
  loading
/>|}
    ]
  end
end
