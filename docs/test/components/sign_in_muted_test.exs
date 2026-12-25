defmodule MojaUIDocs.Components.SignInMutedTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SignInMuted

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{form: to_form(%{"email" => "a@example.com"}, as: "user")}, extra)

    rendered_to_string(~H"""
    <SignInMuted.sign_in_muted id="s" form={@form} on_submit="in">
      <:logo>My mark</:logo>
      <:providers>Other way</:providers>
      <:note>Small print</:note>
    </SignInMuted.sign_in_muted>
    """)
  end

  test "the other ways in come before the form" do
    html = page()
    {other, _} = :binary.match(html, "Other way")
    {form, _} = :binary.match(html, ~s(id="s-form"))
    assert other < form
  end

  test "the mark and the small print stand outside the card" do
    html = page()

    card =
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("[data-slot=auth-card]")
      |> LazyHTML.text()

    assert html =~ "My mark" and html =~ "Small print"
    refute card =~ "My mark" or card =~ "Small print"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Password" end)
    with_locale("sw", fn -> assert page() =~ "Nenosiri" end)
  end
end
