defmodule MojaUIDocs.Components.SignUpMutedTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignUpMuted

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, extra)

    rendered_to_string(~H"""
    <SignUpMuted.sign_up_muted
      id="s"
      form={@form}
      on_submit="make"
      providers_first={assigns[:first] == true}
    >
      <:logo>My mark</:logo>
      <:providers>Other way</:providers>
    </SignUpMuted.sign_up_muted>
    """)
  end

  test "the other ways stand under the form, or over it" do
    place = fn html, text -> html |> :binary.match(text) |> elem(0) end
    under = page()
    over = page(%{first: true})
    assert place.(under, "Other way") > place.(under, ~s(id="s-form"))
    assert place.(over, "Other way") < place.(over, ~s(id="s-form"))
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Create account" end)
    with_locale("sw", fn -> assert page() =~ "Fungua akaunti" end)
  end
end
