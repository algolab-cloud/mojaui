defmodule MojaUIDocs.Components.SignUpCardTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignUpCard

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, extra)

    rendered_to_string(~H"""
    <SignUpCard.sign_up_card id="s" form={@form} on_submit="make" confirm={assigns[:confirm] == true}>
      <:aside>A picture</:aside>
    </SignUpCard.sign_up_card>
    """)
  end

  test "the picture is at the start, beside the form" do
    html = page()
    assert attr_of(html, "[data-slot=auth-aside]", "class") =~ "order-first"
    assert attr_of(html, "[data-slot=auth-card] #s-form", "phx-submit") == "make"
  end

  test "asks for the password twice when told to" do
    refute page() =~ "user[password_confirmation]"
    assert page(%{confirm: true}) =~ "user[password_confirmation]"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Create an account" end)
    with_locale("sw", fn -> assert page() =~ "Fungua akaunti" end)
  end
end
