defmodule MojaUIDocs.Components.SignUpEmailTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignUpEmail

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, extra)

    rendered_to_string(~H"""
    <SignUpEmail.sign_up_email
      id="s"
      form={@form}
      step={assigns[:step] || "email"}
      on_submit="send"
      on_back="back"
      data-test="here"
    >
    </SignUpEmail.sign_up_email>
    """)
  end

  test "it is the email form of a new account, with its attributes passed on" do
    html = page()
    assert attr_of(html, "#s-form", "phx-submit") == "send"
    assert attr_of(html, "#s", "data-test") == "here"
    assert attr_of(page(%{step: "sent"}), "#s-sent-back", "phx-click") == "back"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Create an account" end)
    with_locale("sw", fn -> assert page() =~ "Fungua akaunti" end)
  end
end
