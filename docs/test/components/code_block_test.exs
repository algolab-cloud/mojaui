defmodule MojaUIDocs.Components.CodeBlockTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.CodeBlock

  test "the root wires the hook and carries the classes" do
    assigns = %{}

    html =
      rendered_to_string(~H|<CodeBlock.code_block id="c" code="mix test" class="mt-2" />|)

    assert attr_of(html, "#c", "phx-hook") == "MojaUI.Components.CodeBlock.CodeBlock"
    assert attr_of(html, "#c", "data-slot") == "code-block"

    for class <- ~w(group/code-block relative overflow-hidden rounded-lg border bg-card mt-2) do
      assert class in classes(html, "#c"), "code_block lacks #{class}"
    end

    assert attr_of(html, "pre", "tabindex") == "0"
    assert html =~ "mix test"
    refute html =~ "data-slot=\"code-block-header\""
  end

  test "a title makes a header with the language and the copy button" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<CodeBlock.code_block id="c" code="x" title="mix.exs" language="elixir" />|
      )

    assert html =~ "mix.exs"
    assert attr_of(html, "figcaption", "data-slot") == "code-block-header"
    assert "bg-muted/50" in classes(html, "figcaption")
    assert html =~ "elixir"
    assert attr_of(html, "[data-code-block-copy]", "data-code") == "x"
  end

  test "the copy button copies the code and can be left out" do
    assigns = %{}

    html =
      rendered_to_string(~H|<CodeBlock.code_block id="c" code={"a\n  <b>"} line_numbers />|)

    assert attr_of(html, "[data-code-block-copy]", "data-code") == "a\n  <b>"
    assert attr_of(html, "[data-slot=code-block-status]", "role") == "status"

    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code="x" copy={false} />|)
    refute html =~ "data-code-block-copy"
  end

  test "line numbers are a counter on each line" do
    assigns = %{}

    html =
      rendered_to_string(~H|<CodeBlock.code_block id="c" code={"a\nb\nc"} line_numbers />|)

    assert attr_of(html, "code", "data-line-numbers") == "true"
    assert length(Regex.scan(~r/data-slot="code-block-line"/, html)) == 3
    assert "before:content-[counter(line)]" in classes(html, "[data-slot=code-block-line]")

    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code={"a\nb"} />|)
    refute "before:content-[counter(line)]" in classes(html, "[data-slot=code-block-line]")
    assert attr_of(html, "code", "data-line-numbers") == nil
  end

  test "the code is always escaped, with and without a highlighter" do
    assigns = %{code: ~S|<script>alert("x")</script> & more|, hl: nil}

    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code={@code} />|)
    refute html =~ "<script>alert"
    assert html =~ "&lt;script&gt;alert(&quot;x&quot;)&lt;/script&gt; &amp; more"

    hl = fn code, _ -> [[{~S|x" onmouseover="y|, code}]] end
    assigns = %{code: ~S|<img src=x onerror=alert(1)>|, hl: hl}

    html = rendered_to_string(~H|<CodeBlock.code_block id="d" code={@code} highlight={@hl} />|)
    refute html =~ "<img"
    assert html =~ "&lt;img src=x onerror=alert(1)&gt;"
    refute html =~ ~s(onmouseover=")
  end

  test "a highlighter's tokens are wrapped in their classes" do
    hl = fn code, "elixir" -> [[{"kw", "def"}, {nil, " " <> code}]] end
    assigns = %{hl: hl}

    html =
      rendered_to_string(
        ~H|<CodeBlock.code_block id="c" code="x" language="elixir" highlight={@hl} />|
      )

    assert html =~ ~r/<span[^>]*class="kw"[^>]*>def<\/span>/
    assert html =~ " x"
  end

  test "the copy button and its announcement read in English" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<CodeBlock.code_block id="c" code="x" />|)
      assert attr_of(html, "[data-code-block-copy]", "aria-label") == "Copy code"
      assert attr_of(html, "#c", "data-copied-text") == "Code copied"
      assert attr_of(html, "#c", "data-failed-text") == "Could not copy"
    end)
  end

  test "the copy button and its announcement read in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<CodeBlock.code_block id="c" code="x" />|)
      assert attr_of(html, "[data-code-block-copy]", "aria-label") == "Nakili msimbo"
      assert attr_of(html, "#c", "data-copied-text") == "Msimbo umenakiliwa"
      assert attr_of(html, "#c", "data-failed-text") == "Haikuweza kunakili"
    end)
  end
end
