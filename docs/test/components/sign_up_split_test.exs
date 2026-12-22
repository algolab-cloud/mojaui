defmodule MojaUIDocs.Components.SignUpSplitTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignUpSplit

  defp block(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{}, as: "u"), side: "start"}, extra)

    rendered_to_string(~H"""
    <SignUpSplit.sign_up_split id="up" form={@form} on_submit="create" aside_side={@side} terms="Yes">
      <:aside>Beside</:aside>
    </SignUpSplit.sign_up_split>
    """)
  end

  test "the sign-up form with the aside first, or last" do
    html = block()

    assert attr_of(html, "#up-form", "phx-submit") == "create"
    assert attr_of(html, "#u_terms", "type") == "checkbox"
    assert "@3xl:order-first" in classes(html, "[data-slot=auth-aside]")
    refute "@3xl:order-first" in classes(block(%{side: "end"}), "[data-slot=auth-aside]")
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert block() =~ "Create account" end)
    with_locale("sw", fn -> assert block() =~ "Fungua akaunti" end)
  end
end
