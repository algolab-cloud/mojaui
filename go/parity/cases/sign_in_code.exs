defmodule Parity.Cases.SignInCode do
  use Parity.Cases
  import MojaUI.Components.SignInCode

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"code" => "12"}, as: "u")
    }

    [
      {"default", ~H|<.sign_in_code id="sc" form={@form} on_submit="check" on_change="keep" />|},
      {"groups destination countdown error",
       ~H"""
       <.sign_in_code
         id="sc"
         form={@form}
         length={6}
         groups={[3, 3]}
         destination="+255 ••• 345"
         on_submit="check"
         on_resend="send"
         resend_in={15}
         on_back="back"
         error="Wrong"
         loading
         disabled
         title="Code"
         class="mt-2"
       >
         <:logo><span>L</span></:logo>
         <:note>Help</:note>
       </.sign_in_code>
       """},
      {"resend ready",
       ~H|<.sign_in_code id="sc" form={@form} length={4} on_submit="check" on_resend="send" resend_in={0} />|}
    ]
  end
end
