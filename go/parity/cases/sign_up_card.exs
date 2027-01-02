defmodule Parity.Cases.SignUpCard do
  use Parity.Cases
  import MojaUI.Components.SignUpCard

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"no aside",
       ~H|<.sign_up_card id="suc" form={@form} on_submit="create" on_change="check" />|},
      {"aside default start with note",
       ~H"""
       <.sign_up_card id="suc" form={@form} on_submit="create" confirm class="min-h-96">
         <:aside>
           <p>Side</p>
         </:aside>
         <:note>Terms</:note>
       </.sign_up_card>
       """},
      {"aside end",
       ~H"""
       <.sign_up_card id="suc" form={@form} on_submit="create" aside_side="end">
         <:aside>
           <p>Side</p>
         </:aside>
       </.sign_up_card>
       """}
    ]
  end
end
