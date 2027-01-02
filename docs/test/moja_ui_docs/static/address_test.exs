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

  # Otherwise a chart, a text editor or an emoji picker stays empty on the static site only.
  test "the static site has each script that a page fetches later, and says where" do
    built = Application.fetch_env!(:esbuild, :moja_ui_docs)[:args]
    later = for "js/" <> file <- built, file != "app.js", do: Path.basename(file, ".js")
    assert Enum.sort(MojaUIDocs.Static.Export.loaded()) == Enum.sort(later)

    source = File.read!("lib/moja_ui_docs_web/components/layouts/root.html.heex")
    example = File.read!("lib/moja_ui_docs_web/components/layouts/example_root.html.heex")

    for name <- later, layout <- [source, example] do
      assert layout =~ "data-#{String.replace(name, "_", "-")}={~p\"/assets/js/#{name}.js\"}"
    end
  end
end
