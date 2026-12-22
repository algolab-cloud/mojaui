defmodule MojaUIDocs.Components.SignInSimpleTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInSimple

  defp the_form(params \\ %{}, errors \\ []), do: to_form(params, as: "s", errors: errors)

  defp block(assigns) do
    assigns =
      Map.merge(
        %{form: the_form(), step: "credentials", error: nil, disabled: false, on_back: nil},
        assigns
      )

    rendered_to_string(~H"""
    <SignInSimple.sign_in_simple
      id="in"
      form={@form}
      step={@step}
      error={@error}
      disabled={@disabled}
      on_submit="go"
      on_back={@on_back}
      forgot_href="/forgot"
    />
    """)
  end

  test "wires the form, the fields and their events" do
    html = block(%{})

    assert attr_of(html, "#in-form", "phx-submit") == "go"
    assert attr_of(html, "#in-form", "method") == "post"
    assert attr_of(html, "#s_email", "name") == "s[email]"
    assert attr_of(html, "#s_email", "autocomplete") == "username"
    assert attr_of(html, "#s_password", "type") == "password"
    assert attr_of(html, "#s_remember", "name") == "s[remember]"
    assert attr_of(html, ~s(a[href="/forgot"]), "href") == "/forgot"
    assert attr_of(html, "#in-code-form", "id") == nil
    assert attr_of(html, "#in-error", "id") == nil
  end

  test "the second step asks for the code, in its own form, with a way back" do
    html = block(%{step: "code", on_back: "back"})

    assert attr_of(html, "#in-code-form", "phx-submit") == "go"
    assert attr_of(html, "#s_code", "name") == "s[code]"
    assert attr_of(html, "#s_code", "maxlength") == "6"
    assert attr_of(html, ~s([phx-click="back"]), "type") == "button"
    assert attr_of(html, "#in-form", "id") == nil
    assert attr_of(html, "#s_password", "id") == nil
  end

  test "an error of the whole attempt is announced; a field's error sits at the field" do
    html =
      block(%{
        error: "No such account",
        form: the_form(%{"email" => "a"}, email: {"is invalid", []})
      })

    assert attr_of(html, "#in-error", "role") == "alert"
    assert html =~ "No such account"
    assert attr_of(html, "#s_email", "aria-invalid") == "true"
    assert html =~ "is invalid"
  end

  test "disabled turns the whole form off" do
    assert attr_of(block(%{disabled: true}), "#in-form fieldset", "disabled") != nil
    assert attr_of(block(%{}), "#in-form fieldset", "disabled") == nil
  end

  test "with action it posts to the controller, with a token" do
    assigns = %{form: the_form()}

    html =
      rendered_to_string(~H"""
      <SignInSimple.sign_in_simple id="in" form={@form} action="/session" trigger_action />
      """)

    assert attr_of(html, "#in-form", "action") == "/session"
    assert attr_of(html, "#in-form", "phx-trigger-action") != nil
    assert attr_of(html, ~s(input[name="_csrf_token"]), "value")
  end

  test "it refuses a form that would go nowhere" do
    assigns = %{form: the_form()}

    assert_raise ArgumentError, ~r/on_submit.*action/, fn ->
      rendered_to_string(~H|<SignInSimple.sign_in_simple id="in" form={@form} />|)
    end
  end

  test "speaks English" do
    with_locale("en", fn ->
      assert block(%{}) =~ "Keep me signed in"
      assert block(%{step: "code"}) =~ "Enter the 6-digit code."
    end)
  end

  test "speaks Kiswahili" do
    with_locale("sw", fn ->
      assert block(%{}) =~ "Nikumbuke"
      assert block(%{step: "code"}) =~ "Weka msimbo wa tarakimu 6."
    end)
  end
end
