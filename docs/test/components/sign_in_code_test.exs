defmodule MojaUIDocs.Components.SignInCodeTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInCode

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"code" => ""}, as: "check")}, extra)

    rendered_to_string(~H"""
    <SignInCode.sign_in_code
      id="s"
      form={@form}
      on_submit="check"
      on_resend="again"
      resend_in={assigns[:wait] || 0}
      destination="••• 345"
      error={assigns[:error]}
    >
    </SignInCode.sign_in_code>
    """)
  end

  test "says where the code went, and submits the field" do
    html = page()
    assert html =~ "••• 345"
    assert attr_of(html, "#s-form", "phx-submit") == "check"
    assert html =~ ~s(name="check[code]")
  end

  test "another code only after the wait" do
    assert attr_of(page(), "#s-resend", "disabled") == nil
    html = with_locale("en", fn -> page(%{wait: 9}) end)
    assert attr_of(html, "#s-resend", "disabled") != nil
    assert html =~ "Send a new code in 9 s"
  end

  test "a wrong code is announced" do
    assert attr_of(page(%{error: "Wrong"}), "#s-error", "role") == "alert"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Enter the code" end)
    with_locale("sw", fn -> assert page() =~ "Weka msimbo" end)
  end
end
