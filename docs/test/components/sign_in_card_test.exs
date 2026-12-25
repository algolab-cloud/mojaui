defmodule MojaUIDocs.Components.SignInCardTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInCard

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, extra)

    rendered_to_string(~H"""
    <SignInCard.sign_in_card
      id="s"
      form={@form}
      on_submit="in"
      step={assigns[:step] || "credentials"}
      aside_side={assigns[:side] || "end"}
    >
      <:aside>A picture</:aside>
    </SignInCard.sign_in_card>
    """)
  end

  test "the form and the picture share one card" do
    card = page() |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=auth-card]")
    refute Enum.empty?(LazyHTML.query(card, "#s-form"))
    assert LazyHTML.text(LazyHTML.query(card, "[data-slot=auth-aside]")) =~ "A picture"
  end

  test "the picture's side, and the second step" do
    refute attr_of(page(), "[data-slot=auth-aside]", "class") =~ "order-first"
    assert attr_of(page(%{side: "start"}), "[data-slot=auth-aside]", "class") =~ "order-first"
    assert attr_of(page(%{step: "code"}), "#s-code-form", "phx-submit") == "in"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Sign in" end)
    with_locale("sw", fn -> assert page() =~ "Ingia" end)
  end
end
