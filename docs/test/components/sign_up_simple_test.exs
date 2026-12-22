defmodule MojaUIDocs.Components.SignUpSimpleTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignUpSimple

  defp block(assigns) do
    assigns =
      Map.merge(
        %{form: to_form(%{}, as: "u"), show_name: true, terms: nil, error: nil},
        assigns
      )

    rendered_to_string(~H"""
    <SignUpSimple.sign_up_simple
      id="up"
      form={@form}
      show_name={@show_name}
      terms={@terms}
      terms_href="/terms"
      error={@error}
      on_change="check"
      on_submit="create"
      password_hint="Twelve characters."
    />
    """)
  end

  test "wires the form and describes the password with its rules" do
    html = block(%{})

    assert attr_of(html, "#up-form", "phx-submit") == "create"
    assert attr_of(html, "#up-form", "phx-change") == "check"
    assert attr_of(html, "#u_name", "autocomplete") == "name"
    assert attr_of(html, "#u_password", "autocomplete") == "new-password"
    assert attr_of(html, "#u_password", "aria-describedby") == "u_password-description"
    assert attr_of(html, "#u_terms", "id") == nil
  end

  test "the name can be left out; the terms add a checkbox the person must tick" do
    html = block(%{show_name: false, terms: "I agree"})

    assert attr_of(html, "#u_name", "id") == nil
    assert attr_of(html, "#u_terms", "type") == "checkbox"
    assert attr_of(html, "#u_terms", "required") != nil
    assert attr_of(html, ~s(a[href="/terms"]), "target") == "_blank"
  end

  test "errors: of the attempt, and of the terms box" do
    form =
      to_form(%{"terms" => "false"}, as: "u", errors: [terms: {"must be accepted", []}])

    html = block(%{form: form, terms: "I agree", error: "Taken"})

    assert attr_of(html, "#up-error", "role") == "alert"
    assert attr_of(html, "#u_terms", "aria-invalid") == "true"
    assert attr_of(html, "#u_terms", "aria-describedby") == "u_terms-error"
    assert html =~ "must be accepted"
  end

  test "speaks English" do
    with_locale("en", fn -> assert block(%{}) =~ "Create an account" end)
  end

  test "speaks Kiswahili" do
    with_locale("sw", fn -> assert block(%{}) =~ "Fungua akaunti" end)
  end
end
