defmodule MojaUIDocsWeb.PagesTextTest do
  # Every text of the full-width pages (domain `pages`) is in both languages,
  # and the files hold nothing that no page uses.
  use ExUnit.Case, async: true

  @lib Path.expand("../../lib", __DIR__)
  @gettext Path.expand("../../priv/gettext", __DIR__)

  defp used do
    for file <- Path.wildcard(Path.join(@lib, "**/*.ex")),
        [_, text] <-
          Regex.scan(~r/dgettext\(\s*"pages",\s*"((?:[^"\\]|\\.)*)"/, File.read!(file)),
        into: MapSet.new(),
        do: Macro.unescape_string(text)
  end

  defp entries(locale) do
    [@gettext, locale, "LC_MESSAGES/pages.po"]
    |> Path.join()
    |> Expo.PO.parse_file!()
    |> Map.fetch!(:messages)
    |> Map.new(&{IO.iodata_to_binary(&1.msgid), IO.iodata_to_binary(&1.msgstr)})
  end

  test "each text is in the English and the Kiswahili file, and nothing else is" do
    used = used()
    assert MapSet.size(used) > 100

    for locale <- ~w(en sw) do
      known = MapSet.new(Map.keys(entries(locale)))
      assert MapSet.to_list(MapSet.difference(used, known)) == [], "missing in #{locale}"
      assert MapSet.to_list(MapSet.difference(known, used)) == [], "unused in #{locale}"
    end
  end

  test "each Kiswahili text is filled and keeps its bindings" do
    for {en, sw} <- entries("sw") do
      assert sw != "", "no Kiswahili for #{inspect(en)}"
      bindings = &Enum.sort(Regex.scan(~r/%\{\w+\}/, &1))
      assert bindings.(en) == bindings.(sw), "other bindings in #{inspect(sw)}"
    end
  end
end
