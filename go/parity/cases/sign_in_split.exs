defmodule Parity.Cases.SignInSplit do
  use Parity.Cases
  import MojaUI.Components.SignInSplit

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"no aside", ~H|<.sign_in_split id="sp" form={@form} on_submit="go" on_change="keep" />|},
      {"aside start",
       ~H"""
       <.sign_in_split id="sp" form={@form} on_submit="go" aside_side="start" class="min-h-96">
         <:aside>
           <p>Side</p>
         </:aside>
       </.sign_in_split>
       """},
      {"aside end",
       ~H"""
       <.sign_in_split id="sp" form={@form} on_submit="go" aside_side="end">
         <:aside>
           <p>Side</p>
         </:aside>
       </.sign_in_split>
       """}
    ]
  end
end
