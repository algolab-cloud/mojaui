defmodule Parity.Cases.SignUpSplit do
  use Parity.Cases
  import MojaUI.Components.SignUpSplit

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"no aside",
       ~H|<.sign_up_split id="susp" form={@form} on_submit="create" on_change="check" />|},
      {"aside default start",
       ~H"""
       <.sign_up_split id="susp" form={@form} on_submit="create" class="min-h-96">
         <:aside>
           <p>Side</p>
         </:aside>
       </.sign_up_split>
       """},
      {"aside end",
       ~H"""
       <.sign_up_split id="susp" form={@form} on_submit="create" aside_side="end">
         <:aside>
           <p>Side</p>
         </:aside>
       </.sign_up_split>
       """}
    ]
  end
end
