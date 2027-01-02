defmodule Parity.Cases.SignInCard do
  use Parity.Cases
  import MojaUI.Components.SignInCard

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"no aside", ~H|<.sign_in_card id="sc" form={@form} on_submit="go" on_change="keep" />|},
      {"aside start with note",
       ~H"""
       <.sign_in_card id="sc" form={@form} on_submit="go" aside_side="start" class="min-h-96">
         <:aside>
           <p>Side</p>
         </:aside>
         <:note>Terms</:note>
       </.sign_in_card>
       """},
      {"aside end",
       ~H"""
       <.sign_in_card id="sc" form={@form} on_submit="go" aside_side="end">
         <:aside>
           <p>Side</p>
         </:aside>
       </.sign_in_card>
       """}
    ]
  end
end
