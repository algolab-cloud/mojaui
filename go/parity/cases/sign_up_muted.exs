defmodule Parity.Cases.SignUpMuted do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.SignUpMuted

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    [
      {"default",
       ~H|<.sign_up_muted id="sum" form={@form} on_submit="create" on_change="check" />|},
      {"confirm providers first slots",
       ~H"""
       <.sign_up_muted
         id="sum"
         form={@form}
         on_submit="create"
         confirm
         providers_first
         show_name={false}
         terms="Accept"
         terms_href="/terms"
         class="mt-2"
       >
         <:logo><span>L</span></:logo>
         <:providers><.button variant="outline">SSO</.button></:providers>
         <:footer>Sign in</:footer>
         <:note>Terms</:note>
       </.sign_up_muted>
       """}
    ]
  end
end
