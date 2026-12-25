defmodule MojaUIDocs.Components.CardTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Card

  defp render_card do
    assigns = %{}

    rendered_to_string(~H"""
    <Card.card id="c1" class="w-96">
      <Card.card_header>
        <Card.card_title>Balance</Card.card_title>
        <Card.card_description>Outstanding on the account</Card.card_description>
        <Card.card_action>Details</Card.card_action>
      </Card.card_header>
      <Card.card_content>TZS 1,240,000</Card.card_content>
      <Card.card_footer>Pay</Card.card_footer>
    </Card.card>
    """)
  end

  test "size sm: one smaller spacing and a smaller title" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Card.card id="s" size="sm">
        <Card.card_title id="t">T</Card.card_title>
      </Card.card>
      """)

    assert attr_of(html, "#s", "data-size") == "sm"
    assert "[--card-spacing:1rem]" in classes(html, "#s")
    refute "[--card-spacing:1.5rem]" in classes(html, "#s")
    assert "group-data-[size=sm]/card:text-sm" in classes(html, "#t")

    for {locale, text} <- [{"en", "Small card"}, {"sw", "Kadi ndogo"}] do
      with_locale(locale, fn ->
        assert render_component(MojaUI.Examples.Card.Size, id: "e") =~ text
      end)
    end
  end

  test "the card has the shadcn shape: rounded-xl, border, shadow-sm, one spacing" do
    html = render_card()
    classes = classes(html, "#c1")

    assert attr_of(html, "#c1", "data-slot") == "card"

    for c <-
          ~w|flex flex-col gap-[var(--card-spacing)] [--card-spacing:1.5rem] rounded-xl border bg-card
               py-[var(--card-spacing)] text-card-foreground shadow-sm| do
      assert c in classes, "card lacks #{c}"
    end

    assert "w-96" in classes
  end

  test "every part has its data-slot and its classes" do
    html = render_card()

    expect = %{
      "card-header" =>
        ~w|grid px-[var(--card-spacing)] gap-2 has-data-[slot=card-action]:grid-cols-[1fr_auto]|,
      "card-title" => ~w(leading-none font-semibold),
      "card-description" => ~w(text-sm text-muted-foreground),
      "card-action" => ~w(col-start-2 row-span-2 row-start-1 self-start justify-self-end),
      "card-content" => ~w|px-[var(--card-spacing)]|,
      "card-footer" =>
        ~w|flex items-center px-[var(--card-spacing)] [.border-t]:pt-[var(--card-spacing)]|
    }

    for {slot, wanted} <- expect, c <- wanted do
      assert c in classes(html, ~s([data-slot="#{slot}"])), "#{slot} lacks #{c}"
    end

    assert html =~ "Balance"
    assert html =~ "TZS 1,240,000"
  end

  test "the parts nest in order inside the card" do
    html = render_card()
    tree = LazyHTML.from_fragment(html)

    slots =
      tree
      |> LazyHTML.query("[data-slot]")
      |> Enum.map(fn node -> node |> LazyHTML.attribute("data-slot") |> List.first() end)

    assert slots ==
             ~w(card card-header card-title card-description card-action card-content card-footer)
  end

  test "each part merges the caller's class and spreads the rest" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Card.card_content id="x" class="px-2 pt-4" data-test="y">Hi</Card.card_content>
      """)

    assert "px-2" in classes(html, "#x")
    assert "pt-4" in classes(html, "#x")
    refute "px-[var(--card-spacing)]" in classes(html, "#x")
    assert attr_of(html, "#x", "data-test") == "y"

    html =
      rendered_to_string(~H"""
      <Card.card_header id="h" class="mt-9">x</Card.card_header>
      <Card.card_title id="t" class="mt-9">x</Card.card_title>
      <Card.card_description id="d" class="mt-9">x</Card.card_description>
      <Card.card_action id="a" class="mt-9">x</Card.card_action>
      <Card.card_footer id="f" class="mt-9 px-2">x</Card.card_footer>
      """)

    for id <- ~w(h t d a f), do: assert("mt-9" in classes(html, "#" <> id))
    refute "px-[var(--card-spacing)]" in classes(html, "#f")
  end

  test "text in English and in Kiswahili is the caller's own" do
    for {locale, title} <- [{"en", "Balance"}, {"sw", "Salio"}] do
      with_locale(locale, fn ->
        assigns = %{title: title}
        html = rendered_to_string(~H|<Card.card>
  <Card.card_title>{@title}</Card.card_title>
</Card.card>|)
        assert html =~ title
      end)
    end
  end

  test "no class uses a physical direction, a bare radius or a ring" do
    classes =
      render_card()
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("[class]")
      |> Enum.map(fn node -> node |> LazyHTML.attribute("class") |> List.first() end)

    assert classes != []

    for class <- classes do
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
      refute class =~ ~r/rounded(?![-\w])/
      refute class =~ "ring-ring/50"
    end
  end

  test "the Kiswahili body file lists the attributes of the parts" do
    sw = MojaUIDocs.SwDoc.load("card")
    assert sw

    for fun <-
          ~w(card card_header card_title card_description card_action card_content card_footer)a,
        attr <- ~w(class rest inner_block) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "card.sw.md lacks #{fun} #{attr}"
    end
  end
end
