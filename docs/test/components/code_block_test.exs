defmodule MojaUIDocs.Components.CodeBlockTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.CodeBlock

  test "the root wires the hook and carries the classes" do
    assigns = %{}

    html =
      rendered_to_string(~H|<CodeBlock.code_block id="c" code="mix test" class="mt-2" />|)

    assert attr_of(html, "#c", "phx-hook") == "MojaUI.Components.CodeBlock.CodeBlock"
    assert attr_of(html, "#c", "data-slot") == "code-block"

    for class <- ~w(group/code-block relative overflow-hidden rounded-lg bg-muted/60 mt-2) do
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

  test "lines that are ready are drawn as they come, escaped" do
    assigns = %{lines: [[{"text-info", "<def>"}, {nil, " run"}], []]}

    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code="plain" lines={@lines} />|)
    assert html =~ ~r/<span class="text-info">&lt;def&gt;<\/span>/
    assert length(Regex.scan(~r/data-slot="code-block-line"/, html)) == 2
    refute html =~ ">plain<"
    assert attr_of(html, "[data-code-block-copy]", "data-code") == "plain"
  end

  test "start_line numbers and marks by the number shown; the gutter grows" do
    assigns = %{code: Enum.map_join(1..5, "\n", &"l#{&1}")}

    html =
      rendered_to_string(~H"""
      <CodeBlock.code_block
        id="c"
        code={@code}
        line_numbers
        start_line={998}
        highlight_lines={[998, 1001..1002]}
      />
      """)

    assert attr_of(html, "code", "style") == "--gutter: 4ch; counter-reset: line 997"

    assert Enum.map(1..5, &attr_of(html, "code > span:nth-child(#{&1})", "data-variant")) ==
             ["highlighted", nil, nil, "highlighted", "highlighted"]
  end

  test "a diff marks lines, drops their first character, and copies the new version" do
    assigns = %{code: " a\n-b\n+c\n\n d", hl: [[{nil, ""}, {"x", "+c"}], [{"x", "-b"}]]}
    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code={@code} diff />|)

    assert Enum.map(1..5, &attr_of(html, "code > span:nth-child(#{&1})", "data-variant")) ==
             [nil, "removed", "added", nil, nil]

    refute html =~ "+c"
    refute html =~ "-b<"
    assert attr_of(html, "[data-code-block-copy]", "data-code") == "a\nc\n\nd"

    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code="x" lines={@hl} diff />|)
    assert attr_of(html, "code > span:nth-child(1)", "data-variant") == "added"
    assert html =~ ~s(<span class="x">c</span>)
  end

  test "wrap, size, variant, icon, actions and footer" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <CodeBlock.code_block id="c" code="x" wrap size="sm" variant="destructive" icon="terminal">
        <:actions><button id="mine">A</button></:actions>
        <:footer>End</:footer>
      </CodeBlock.code_block>
      """)

    assert "whitespace-pre-wrap" in classes(html, "code")
    assert "text-xs" in classes(html, "pre")
    assert "text-destructive" in classes(html, "#c")
    refute "bg-muted/60" in classes(html, "#c")
    assert attr_of(html, "figcaption > svg", "aria-hidden") == "true"
    assert attr_of(html, "figcaption #mine", "id") == "mine"
    assert html =~ ~r/code-block-footer.*End/s
    assert attr_of(html, "pre", "dir") == "ltr"
  end

  test "max_lines caps the height; Show more only when there is more, in both languages" do
    assigns = %{}

    for {locale, more, less} <- [
          {"en", "Show more", "Show less"},
          {"sw", "Onyesha zaidi", "Onyesha kidogo"}
        ] do
      with_locale(locale, fn ->
        html =
          rendered_to_string(
            ~H|<CodeBlock.code_block id="c" code={"a\nb\nc"} max_lines={2} expandable />|
          )

        assert attr_of(html, "pre", "style") == "--max-lines: 2"
        assert attr_of(html, "#c-more", "aria-controls") == "c-code"
        assert attr_of(html, "#c-more", "aria-expanded") == "false"
        assert html =~ more
        assert html =~ less
      end)
    end

    html =
      rendered_to_string(
        ~H|<CodeBlock.code_block id="c" code={"a\nb"} max_lines={2} expandable />|
      )

    refute html =~ "data-code-block-more"
    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code={"a\nb\nc"} max_lines={2} />|)
    refute html =~ "data-code-block-more"
    assert "overflow-y-auto" in classes(html, "pre")
  end

  test "while streaming: busy, a caret on the last line, no second copy of the text" do
    assigns = %{}
    html = rendered_to_string(~H|<CodeBlock.code_block id="c" code={"a\nb"} streaming />|)
    assert attr_of(html, "#c", "aria-busy") == "true"
    assert length(Regex.scan(~r/code-block-caret/, html)) == 1

    assert attr_of(html, "span:last-child > [data-slot=code-block-caret]", "aria-hidden") ==
             "true"

    assert attr_of(html, "[data-code-block-copy]", "data-code") == nil
  end

  test "the new examples in both languages" do
    for {example, en, sw} <- [
          {"show_more", "Show more", "Onyesha zaidi"},
          {"actions", "Wrap long lines", "Kunja mistari mirefu"},
          {"streaming", "Play again", "Cheza tena"},
          {"destructive", "The server did not start", "Seva haikuwaka"}
        ],
        {locale, text} <- [{"en", en}, {"sw", sw}] do
      html =
        Phoenix.ConnTest.build_conn()
        |> Phoenix.ConnTest.dispatch(
          MojaUIDocsWeb.Endpoint,
          :get,
          "/examples/code_block/#{example}?locale=#{locale}"
        )
        |> Phoenix.ConnTest.html_response(200)

      assert html =~ text
    end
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
