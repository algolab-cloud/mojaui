defmodule MojaUIDocs.Components.TypographyTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Typography, as: T

  # {function name, element, a class that tells it apart}, from the shadcn/ui
  # typography page.
  @parts [
    {:typography_h1, "h1", ~w(text-4xl font-extrabold tracking-tight scroll-m-20)},
    {:typography_h2, "h2", ~w(text-3xl font-semibold border-b pb-2 first:mt-0)},
    {:typography_h3, "h3", ~w(text-2xl font-semibold tracking-tight)},
    {:typography_h4, "h4", ~w(text-xl font-semibold tracking-tight)},
    {:typography_p, "p", ["leading-7", "[&:not(:first-child)]:mt-6"]},
    {:typography_blockquote, "blockquote", ~w(mt-6 border-s-2 ps-6 italic)},
    {:typography_list, "ul", ~w(my-6 ms-6 list-disc [&>li]:mt-2)},
    {:typography_code, "code", ~w(bg-muted rounded-xs font-mono text-sm font-semibold)},
    {:typography_lead, "p", ~w(text-xl text-muted-foreground)},
    {:typography_large, "div", ~w(text-lg font-semibold)},
    {:typography_small, "small", ~w(text-sm leading-none font-medium)},
    {:typography_muted, "p", ~w(text-sm text-muted-foreground)}
  ]

  test "every function renders its own element with the shadcn classes" do
    for {fun, element, expected} <- @parts do
      html =
        Phoenix.LiveViewTest.render_component(Function.capture(T, fun, 1),
          id: "t",
          inner_block: [%{__slot__: :inner_block, inner_block: fn _, _ -> "Hello" end}]
        )

      assert attr_of(html, "##{"t"}", "data-slot") == String.replace(to_string(fun), "_", "-"),
             "#{fun} lacks its data-slot"

      assert html =~ ~r/^<#{element}[ >]/, "#{fun} is not a #{element}"
      assert html =~ "Hello"
      classes = classes(html, "#t")

      for class <- expected do
        assert class in classes, "#{fun} lacks #{class}"
      end
    end
  end

  test "the heading classes follow the typography page, with a centred h1" do
    assigns = %{}
    html = rendered_to_string(~H|<T.typography_h1 id="h">Title</T.typography_h1>|)
    assert "text-center" in classes(html, "#h")
    assert "text-balance" in classes(html, "#h")
    assert html =~ "<h1"
  end

  test "the caller's class wins" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<T.typography_h1 id="h" class="text-start text-2xl">T</T.typography_h1>|
      )

    classes = classes(html, "#h")
    assert "text-start" in classes
    refute "text-center" in classes
    assert "text-2xl" in classes
    refute "text-4xl" in classes
  end

  test "rest attributes are spread" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<T.typography_p id="p" data-testid="intro" lang="sw">x</T.typography_p>|
      )

    assert attr_of(html, "#p", "data-testid") == "intro"
    assert attr_of(html, "#p", "lang") == "sw"
  end

  test "a list holds the caller's li items" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <T.typography_list id="l">
        <li>One</li><li>Two</li>
      </T.typography_list>
      """)

    assert length(Regex.scan(~r/<li[ >]/, html)) == 2
  end

  test "no class uses a physical direction, a bare radius or the old focus classes" do
    for {fun, _element, _expected} <- @parts do
      html =
        Phoenix.LiveViewTest.render_component(Function.capture(T, fun, 1),
          inner_block: [%{__slot__: :inner_block, inner_block: fn _, _ -> "x" end}]
        )

      class = html |> LazyHTML.from_fragment() |> LazyHTML.attribute("class") |> Enum.join(" ")
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/, "#{fun}: #{class}"
      refute class =~ ~r/(?<![\w-])border-[lr](?![\w])/, "#{fun}: #{class}"
      refute class =~ ~r/rounded(?![-\w])/, "#{fun}: #{class}"
    end
  end

  test "the Kiswahili body file lists the attributes" do
    sw = MojaUIDocs.SwDoc.load("typography")
    assert sw

    for fun <- ~w(typography_h1 typography_p typography_list),
        attr <- ~w(class rest inner_block) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "typography.sw.md lacks #{fun} #{attr}"
    end
  end
end
