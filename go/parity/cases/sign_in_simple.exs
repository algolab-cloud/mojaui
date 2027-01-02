defmodule Parity.Cases.SignInSimple do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.SignInSimple

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u"),
      code_form: Phoenix.Component.to_form(%{"code" => "12"}, as: "u")
    }

    [
      {"credentials default",
       ~H|<.sign_in_simple id="si" form={@form} on_submit="go" on_change="keep" />|},
      {"credentials error loading providers first",
       ~H"""
       <.sign_in_simple
         id="si"
         form={@form}
         action="/session"
         trigger_action
         error="Bad password"
         loading
         disabled
         title="Welcome"
         description="Use your work email"
         submit_label="Continue"
         remember={false}
         forgot_href="/forgot"
         providers_first
         class="mt-4"
       >
         <:logo><span>M</span></:logo>
         <:providers><.button variant="outline">SSO</.button></:providers>
         <:footer>Need help?</:footer>
       </.sign_in_simple>
       """},
      {"code step", ~H|<.sign_in_simple
  id="si"
  form={@code_form}
  step="code"
  code_length={4}
  on_submit="verify"
  on_back="back"
  error="Wrong code"
/>|}
    ]
  end
end
