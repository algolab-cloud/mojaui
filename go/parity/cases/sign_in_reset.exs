defmodule Parity.Cases.SignInReset do
  use Parity.Cases
  import MojaUI.Components.SignInReset

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"ask default",
       ~H|<.sign_in_reset id="sr" form={@form} on_submit="next" on_change="keep" sign_in_href="/in" />|},
      {"sent", ~H|<.sign_in_reset
  id="sr"
  form={@form}
  step="sent"
  on_submit="next"
  on_resend="again"
  resend_in={20}
  on_restart="restart"
  sign_in_href="/in"
/>|},
      {"new with strength and error", ~H|<.sign_in_reset
  id="sr"
  form={@form}
  step="new"
  strength={3}
  password_hint="Use 12 chars"
  error="Weak"
  loading
  on_submit="next"
  sign_in_href="/in"
/>|},
      {"done",
       ~H|<.sign_in_reset id="sr" form={@form} step="done" on_submit="next" sign_in_href="/in" />|},
      {"expired",
       ~H"""
       <.sign_in_reset
         id="sr"
         form={@form}
         step="expired"
         on_submit="next"
         on_restart="restart"
         sign_in_href="/in"
         class="mt-2"
       >
         <:logo><span>L</span></:logo>
         <:note>Help</:note>
       </.sign_in_reset>
       """}
    ]
  end
end
