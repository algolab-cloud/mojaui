defmodule Parity.Cases.SignUpSimple do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.SignUpSimple

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"name" => "Asha", "email" => "a@example.com"}, as: "u")
    }

    [
      {"default",
       ~H|<.sign_up_simple id="su" form={@form} on_submit="create" on_change="check" />|},
      {"confirm terms providers first error",
       ~H"""
       <.sign_up_simple
         id="su"
         form={@form}
         action="/users"
         trigger_action
         error="Taken"
         loading
         disabled
         title="Join"
         description="Start free"
         submit_label="Join now"
         show_name={false}
         password_hint="12 chars"
         confirm
         providers_first
         terms="Accept terms"
         terms_href="/terms"
         class="mt-4"
       >
         <:logo><span>L</span></:logo>
         <:providers><.button variant="outline">SSO</.button></:providers>
         <:footer>Sign in</:footer>
       </.sign_up_simple>
       """}
    ]
  end
end
