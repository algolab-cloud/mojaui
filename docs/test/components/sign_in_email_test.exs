defmodule MojaUIDocs.Components.SignInEmailTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInEmail

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, extra)

    rendered_to_string(~H"""
    <SignInEmail.sign_in_email
      id="s"
      form={@form}
      step={assigns[:step] || "email"}
      on_submit="send"
      on_resend="again"
      resend_in={assigns[:wait] || 0}
      on_back="back"
      error={assigns[:error]}
    >
    </SignInEmail.sign_in_email>
    """)
  end

  test "asks for the email alone" do
    html = page()
    assert attr_of(html, "#s-form", "phx-submit") == "send"
    assert attr_of(html, "#s-form input[type=email]", "value") == "a@example.com"
    refute html =~ ~s(type="password")
  end

  test "sent: names the address and gives two ways on" do
    html = page(%{step: "sent"})
    refute html =~ "s-form"
    assert html =~ "a@example.com"
    assert attr_of(html, "#s-sent-resend", "phx-click") == "again"
    assert attr_of(html, "#s-sent-back", "phx-click") == "back"
    assert attr_of(html, "#s-sent-resend", "disabled") == nil
  end

  test "the wait before another one shows, and the button is off" do
    html = with_locale("en", fn -> page(%{step: "sent", wait: 12}) end)
    assert html =~ "Send it again in 12 s"
    assert attr_of(html, "#s-sent-resend", "disabled") != nil
  end

  test "an error is announced" do
    assert attr_of(page(%{error: "No"}), "#s-error", "role") == "alert"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Continue with email" end)
    with_locale("sw", fn -> assert page() =~ "Endelea kwa barua pepe" end)
  end
end
