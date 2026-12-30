defmodule MojaUIDocs.Static.AddressTest do
  use ExUnit.Case, async: true

  alias MojaUIDocs.Static.Address

  test "a file that the site serves is the same one in every language" do
    for locale <- Address.locales(),
        name <- File.ls!(Application.app_dir(:moja_ui_docs, "priv/static")),
        not String.starts_with?(name, ".") do
      where = %{base: "/mojaui", locale: locale}
      assert Address.site("/" <> name, where) == "/mojaui/" <> name
    end

    assert Address.site("/docs/theming", %{base: "/mojaui", locale: "sw"}) ==
             "/mojaui/sw/docs/theming/"
  end
end
