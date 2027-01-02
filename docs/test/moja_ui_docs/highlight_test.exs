defmodule MojaUIDocs.HighlightTest do
  use ExUnit.Case, async: true

  alias MojaUIDocs.Highlight

  defp tokens(code, lang), do: code |> Highlight.lines(lang) |> List.flatten()
  defp text(code, lang), do: code |> Highlight.lines(lang) |> Enum.map_join("\n", &join/1)
  defp join(line), do: Enum.map_join(line, &elem(&1, 1))

  test "Elixir, with HEEx inside ~H and Elixir inside its braces" do
    code = """
    def card(assigns) do
      # A note
      ~H\"\"\"
      <.card class={cn(["p-4", @class])} :if={@open}>{gettext("Hi")}</.card>
      \"\"\"
    end
    """

    tokens = tokens(code, "elixir")
    assert {"hl-k", "def"} in tokens
    assert {"hl-f", "card"} in tokens
    assert {"hl-c", "# A note"} in tokens
    assert {"hl-t", "<.card"} in tokens
    assert {"hl-f", "class"} in tokens
    assert {"hl-f", ":if"} in tokens
    assert {"hl-s", ~s("p-4")} in tokens
    assert {"hl-n", "@class"} in tokens
    assert {"hl-t", "</.card>"} in tokens
    assert {"hl-k", "end"} in tokens
    assert text(code, "elixir") == code
  end

  test "Go and templ" do
    code = """
    // A note
    templ sliderBasic(max int) {
    \t<div class="grid" aria-label={ name }>
    \t\t@ui.Slider(ui.SliderProps{Min: new(0.5), Suffix: `%`, Mark: 'x'})
    \t</div>
    }
    """

    tokens = tokens(code, "templ")
    assert {"hl-c", "// A note"} in tokens
    assert {"hl-k", "templ"} in tokens
    assert {"hl-f", "sliderBasic"} in tokens
    assert {"hl-t", "<div"} in tokens
    assert {"hl-f", "class"} in tokens
    assert {"hl-s", ~s("grid")} in tokens
    assert {"hl-t", "@ui.Slider"} in tokens
    assert {"hl-n", "0.5"} in tokens
    assert {"hl-s", "`%`"} in tokens
    assert text(code, "templ") == code
    assert tokens("templ.Attributes", "go") == [{nil, "templ."}, {"hl-n", "Attributes"}]
  end

  test "a quote inside an interpolation does not end the string" do
    code = ~S|x = "a #{f("b")} c" <> y|
    assert {"hl-s", ~S|"a #{f("b")} c"|} in tokens(code, "elixir")
  end

  test "shell, CSS, JavaScript and diffs" do
    assert {"hl-f", "mix"} in tokens("mix moja_ui.add button --dry-run # try", "bash")
    assert {"hl-n", " --dry-run"} in tokens("mix moja_ui.add button --dry-run # try", "bash")
    assert {"hl-c", " # try"} in tokens("mix moja_ui.add button --dry-run # try", "bash")
    assert {"hl-f", "--radius"} in tokens(":root { --radius: 0.5rem; }", "css")
    assert {"hl-k", "import"} in tokens(~s(import "moja_ui/dialog"), "js")
    assert {"hl-t", "+ new"} in tokens("- old\n+ new", "diff")
  end

  test "no language loses a character, not even in broken code" do
    broken = "def f(\"x\n~H\"\"\"\n<.a b={%{c: \"}\"}\n é ✓ </\n\n'"

    for lang <- ["elixir", "heex", "bash", "css", "js", "json", "diff", "text", nil],
        do: assert(text(broken, lang) == broken, inspect(lang))
  end
end
