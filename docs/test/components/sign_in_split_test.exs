defmodule MojaUIDocs.Components.SignInSplitTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInSplit

  test "puts the form in one half and the aside in the other" do
    assigns = %{form: to_form(%{}, as: "s")}

    html =
      rendered_to_string(~H"""
      <SignInSplit.sign_in_split id="in" form={@form} on_submit="go" class="min-h-96" data-x="1">
        <:aside>Beside</:aside>
        <:footer>Foot</:footer>
      </SignInSplit.sign_in_split>
      """)

    assert attr_of(html, "#in-split", "data-x") == "1"
    assert "min-h-96" in classes(html, "#in-split")
    refute "min-h-svh" in classes(html, "#in-split")
    assert attr_of(html, "#in-form", "phx-submit") == "go"
    assert html =~ "Beside"
    assert html =~ "Foot"
    refute "@3xl:order-first" in classes(html, "[data-slot=auth-aside]")
  end

  test "the aside can come first; without one there is one column" do
    assigns = %{form: to_form(%{}, as: "s")}

    html =
      rendered_to_string(~H"""
      <SignInSplit.sign_in_split id="in" form={@form} on_submit="go" aside_side="start" step="code">
        <:aside>Beside</:aside>
      </SignInSplit.sign_in_split>
      """)

    assert "@3xl:order-first" in classes(html, "[data-slot=auth-aside]")
    assert attr_of(html, "#in-code-form", "id") == "in-code-form"

    bare =
      rendered_to_string(~H"""
      <SignInSplit.sign_in_split id="in" form={@form} on_submit="go" />
      """)

    assert attr_of(bare, "[data-slot=auth-aside]", "data-slot") == nil
    refute bare =~ "@3xl:grid-cols-2"
  end

  test "speaks English and Kiswahili" do
    render = fn ->
      assigns = %{form: to_form(%{}, as: "s")}

      rendered_to_string(~H"""
      <SignInSplit.sign_in_split id="in" form={@form} on_submit="go" />
      """)
    end

    with_locale("en", fn -> assert render.() =~ "Password" end)
    with_locale("sw", fn -> assert render.() =~ "Nenosiri" end)
  end
end
