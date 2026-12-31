defmodule MojaUI.RichTextTest do
  use ExUnit.Case, async: true

  alias MojaUI.RichText

  defp doc(nodes), do: %{"type" => "doc", "content" => List.wrap(nodes)}
  defp p(content), do: %{"type" => "paragraph", "content" => List.wrap(content)}
  defp t(text, marks \\ []), do: %{"type" => "text", "text" => text, "marks" => marks}
  defp link(href), do: %{"type" => "link", "attrs" => %{"href" => href}}
  defp html(nodes), do: nodes |> doc() |> RichText.to_html() |> Phoenix.HTML.safe_to_string()

  test "writes each part as its tag" do
    assert html(p(t("Hello"))) == "<p>Hello</p>"

    assert html(%{"type" => "heading", "attrs" => %{"level" => 2}, "content" => [t("A")]}) ==
             "<h2>A</h2>"

    item = %{"type" => "listItem", "content" => [p(t("one"))]}

    assert html(%{"type" => "bulletList", "content" => [item]}) ==
             "<ul><li><p>one</p></li></ul>"

    assert html(%{"type" => "orderedList", "attrs" => %{"start" => 3}, "content" => [item]}) ==
             ~s(<ol start="3"><li><p>one</p></li></ol>)

    task = %{"type" => "taskItem", "attrs" => %{"checked" => true}, "content" => [p(t("x"))]}

    assert html(%{"type" => "taskList", "content" => [task]}) =~
             ~s(<li data-checked="true"><label><input type="checkbox" disabled checked>)

    assert html(%{"type" => "codeBlock", "content" => [t("a < b")]}) ==
             "<pre><code>a &lt; b</code></pre>"

    cell = %{"type" => "tableCell", "attrs" => %{"colspan" => 2}, "content" => [p(t("c"))]}

    assert html(%{"type" => "table", "content" => [%{"type" => "tableRow", "content" => [cell]}]}) ==
             ~s(<table><tbody><tr><td colspan="2"><p>c</p></td></tr></tbody></table>)

    centred = put_in(p(t("m")), ["attrs"], %{"textAlign" => "center"})
    assert html(centred) == ~s(<p style="text-align:center">m</p>)
  end

  test "the marks stand in one order, whatever the order in which they came" do
    marks = [%{"type" => "code"}, %{"type" => "bold"}, link("/a")]
    assert html(p(t("x", marks))) == ~s(<p><a href="/a"><strong><code>x</code></strong></a></p>)
    assert html(p(t("x", Enum.reverse(marks)))) == html(p(t("x", marks)))
  end

  test "every text is escaped" do
    evil = ~s(<script>alert("1"\)</script>)
    refute html(p(t(evil))) =~ "<script"

    mention = %{"type" => "mention", "attrs" => %{"id" => ~s("><b>), "label" => evil}}
    refute html(p(mention)) =~ "<script"
    refute html(p(mention)) =~ "<b>"

    image = %{"type" => "image", "attrs" => %{"src" => "/a.png", "alt" => ~s(" onerror="x)}}
    assert html(image) =~ ~s(alt="&quot; onerror=&quot;x")
  end

  describe "an address" do
    test "is kept when it is a good one" do
      for href <- ~w(https://a.example/b?c=1&d=2 http://a.example mailto:a@b.example tel:+255700
                     /orders/1 #top HTTPS://A.example) do
        assert %{
                 "content" => [%{"content" => [%{"marks" => [%{"attrs" => %{"href" => ^href}}]}]}]
               } =
                 RichText.cast(doc(p(t("x", [link(href)]))))
      end
    end

    test "that runs a script or leaves this site in disguise is taken away, and its text stays" do
      for href <- [
            "javascript:alert(1)",
            "JaVaScRiPt:alert(1)",
            " javascript:alert(1)",
            "java\nscript:alert(1)",
            "java\tscript:alert(1)",
            "\x01javascript:alert(1)",
            "data:text/html,<script>",
            "vbscript:x",
            "//evil.example",
            "/\\evil.example",
            "\\\\evil.example",
            "javascript&colon;alert(1)",
            ~s(https://a"onclick="x),
            nil,
            %{},
            ""
          ] do
        assert html(p(t("x", [link(href)]))) == "<p>x</p>", inspect(href)
      end
    end

    test "of a picture is no data and no script" do
      for src <- ["data:image/svg+xml,<svg onload=x>", "javascript:x", "mailto:a@b.example", nil] do
        assert html([p(t("a")), %{"type" => "image", "attrs" => %{"src" => src}}]) == "<p>a</p>"
      end
    end

    test "to another site opens beside this one" do
      assert html(p(t("x", [link("https://a.example")]))) =~
               ~s(rel="noopener noreferrer nofollow")

      refute html(p(t("x", [link("/a")]))) =~ "target"
    end
  end

  describe "cast/1" do
    test "reads the JSON that the form sends" do
      json = Jason.encode!(doc(p(t("Hello"))))
      assert RichText.to_text(json) == "Hello"
      assert RichText.cast("no json") == nil
      assert RichText.cast("[1]") == nil
      assert RichText.cast("") == nil
      assert RichText.cast(nil) == nil
      assert RichText.cast(%{"type" => "script"}) == nil
    end

    test "leaves out what is not on the list, and what stands in the wrong place" do
      strange = %{"type" => "iframe", "attrs" => %{"src" => "https://a.example"}}
      row = %{"type" => "tableRow", "content" => []}
      extra = p(t("a")) |> Map.put("onclick", "x") |> Map.put("attrs", %{"class" => "x"})

      assert RichText.cast(doc([strange, extra, row, t("loose"), nil, 3])) ==
               doc(%{p(t("a")) | "content" => [%{"type" => "text", "text" => "a"}]})
    end

    test "gives what it gave before when it reads it again" do
      once =
        RichText.cast(
          doc([p(t("x", [link("/a"), %{"type" => "bold"}])), %{"type" => "bulletList"}])
        )

      assert RichText.cast(once) == once
    end

    test "a document of a thousand levels does not hold the server up" do
      deep =
        Enum.reduce(1..1000, p(t("x")), fn _, inner ->
          %{"type" => "blockquote", "content" => [inner]}
        end)

      assert RichText.empty?(doc(deep))
    end
  end

  test "empty?/1 looks for something that was written" do
    assert RichText.empty?(nil)
    assert RichText.empty?("")
    assert RichText.empty?(doc([]))
    assert RichText.empty?(doc([p([]), p(t("  "))]))
    refute RichText.empty?(doc(p(t("a"))))
    refute RichText.empty?(doc(%{"type" => "horizontalRule"}))
  end

  test "to_text/1 gives the words, line by line" do
    mention = %{"type" => "mention", "attrs" => %{"id" => 7, "label" => "Neema"}}

    row = %{
      "type" => "tableRow",
      "content" => [
        %{"type" => "tableCell", "content" => [p(t("a"))]},
        %{"type" => "tableCell", "content" => [p(t("b"))]}
      ]
    }

    nodes = [
      p([t("Hello "), mention, %{"type" => "hardBreak"}, t("there")]),
      %{"type" => "table", "content" => [row]}
    ]

    assert RichText.to_text(doc(nodes)) == "Hello @Neema\nthere\na\tb"
    assert RichText.mentions(doc(nodes ++ nodes)) == ["7"]
  end

  test "from_text/1 makes paragraphs and lines" do
    assert "One\ntwo\n\n\nThree"
           |> RichText.from_text()
           |> RichText.to_html()
           |> Phoenix.HTML.safe_to_string() ==
             "<p>One<br>two</p><p>Three</p>"

    assert RichText.empty?(RichText.from_text(nil))
  end
end
