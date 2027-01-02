defmodule Parity.Cases.SignInMuted do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.SignInMuted

  def cases do
    assigns = %{
      form: Phoenix.Component.to_form(%{"email" => "a@example.com"}, as: "u")
    }

    assigns =
      Map.merge(assigns, %{logo: list_of(~H"<span>L</span>"), note: list_of(~H"Fine print")})

    [
      {"default", ~H|<.sign_in_muted id="sm" form={@form} on_submit="go" on_change="keep" />|},
      {"providers after and slots",
       ~H"""
       <.sign_in_muted
         id="sm"
         form={@form}
         on_submit="go"
         providers_first={false}
         error="Bad"
         title="Hello"
         class="mt-2"
       >
         <:logo><span>L</span></:logo>
         <:providers><.button variant="outline">SSO</.button></:providers>
         <:footer>Help</:footer>
         <:note>Terms</:note>
       </.sign_in_muted>
       """},
      {"auth page lg",
       ~H"""
       <.auth_page
         id="ap"
         size="lg"
         card_class="p-2"
         class="bg-background"
         logo={@logo}
         note={@note}
       >
         <p>Body</p>
       </.auth_page>
       """}
    ]
  end

  # auth_page takes the slots of the block around it, as lists.
  defp list_of(drawn), do: [%{__slot__: :slot, inner_block: fn _, _ -> drawn end}]
end
