defmodule MojaUIDocs.Components.SignInResetTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInReset

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        Map.put(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, :step, "ask"),
        extra
      )

    rendered_to_string(~H"""
    <SignInReset.sign_in_reset
      id="s"
      form={@form}
      step={@step}
      on_submit="next"
      on_resend="again"
      on_restart="restart"
      sign_in_href="/in"
    >
    </SignInReset.sign_in_reset>
    """)
  end

  test "each step shows its own page" do
    assert attr_of(page(), "#s-ask-form", "phx-submit") == "next"
    assert attr_of(page(%{step: "sent"}), "#s-sent-resend", "phx-click") == "again"
    assert attr_of(page(%{step: "expired"}), "#s-restart", "phx-click") == "restart"

    new = page(%{step: "new"})
    assert attr_of(new, "#s-new-form", "phx-submit") == "next"
    assert new =~ ~s(name="user[password]") and new =~ ~s(name="user[password_confirmation]")

    done = page(%{step: "done"})
    refute done =~ "<form"
    assert done =~ ~s(href="/in")
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Forgot your password?" end)
    with_locale("sw", fn -> assert page() =~ "Umesahau nenosiri lako?" end)
  end
end
