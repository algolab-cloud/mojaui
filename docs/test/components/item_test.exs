defmodule MojaUIDocs.Components.ItemTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Item

  test "the default item has the shadcn classes, data attributes and no role" do
    assigns = %{}
    html = rendered_to_string(~H|<Item.item id="i">x</Item.item>|)
    classes = classes(html, "#i")

    assert attr_of(html, "#i", "data-slot") == "item"
    assert attr_of(html, "#i", "data-variant") == "default"
    assert attr_of(html, "#i", "data-size") == "default"
    refute attr_of(html, "#i", "role")

    for class <- ~w(group/item flex flex-wrap items-center rounded-md border border-transparent
                    text-sm transition-colors duration-100 bg-transparent gap-4 p-4) do
      assert class in classes, "item lacks #{class}"
    end
  end

  test "variants and sizes" do
    assigns = %{}

    for {variant, class} <- [{"outline", "border-border"}, {"muted", "bg-muted/50"}] do
      assigns = %{variant: variant}
      html = rendered_to_string(~H|<Item.item id="i" variant={@variant}>x</Item.item>|)
      assert class in classes(html, "#i")
      assert attr_of(html, "#i", "data-variant") == variant
    end

    html = rendered_to_string(~H|<Item.item id="i" size="sm">x</Item.item>|)
    assert attr_of(html, "#i", "data-size") == "sm"
    assert "gap-2.5" in classes(html, "#i")
    assert "px-4" in classes(html, "#i")
    assert "py-3" in classes(html, "#i")
    refute "p-4" in classes(html, "#i")

    assert_raise ArgumentError, ~r/"loud".*variant/s, fn ->
      rendered_to_string(~H|<Item.item variant="loud">x</Item.item>|)
    end

    assert_raise ArgumentError, ~r/"huge".*size/s, fn ->
      rendered_to_string(~H|<Item.item size="huge">x</Item.item>|)
    end
  end

  test "the parts have their slots and classes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Item.item_group id="g">
        <Item.item>
          <Item.item_header id="hd">h</Item.item_header>
          <Item.item_media id="m" variant="icon"><svg /></Item.item_media>
          <Item.item_content id="c">
            <Item.item_title id="t">Title</Item.item_title>
            <Item.item_description id="d">Text</Item.item_description>
          </Item.item_content>
          <Item.item_actions id="a"><button>Go</button></Item.item_actions>
          <Item.item_footer id="ft">f</Item.item_footer>
        </Item.item>
        <Item.item_separator id="s" />
      </Item.item_group>
      """)

    assert attr_of(html, "#g", "data-slot") == "item-group"
    assert "flex-col" in classes(html, "#g")
    # shadcn's role="list" is left to the caller: a list may only hold listitems
    refute attr_of(html, "#g", "role")

    assert attr_of(html, "#hd", "data-slot") == "item-header"
    assert "basis-full" in classes(html, "#hd")
    assert "justify-between" in classes(html, "#hd")
    assert attr_of(html, "#ft", "data-slot") == "item-footer"

    assert attr_of(html, "#c", "data-slot") == "item-content"
    assert "flex-1" in classes(html, "#c")
    assert "flex-col" in classes(html, "#c")

    assert attr_of(html, "#t", "data-slot") == "item-title"
    assert "font-medium" in classes(html, "#t")
    assert "leading-snug" in classes(html, "#t")

    assert attr_of(html, "#d", "data-slot") == "item-description"
    assert html =~ ~r/<p[^>]*id="d"/
    assert "line-clamp-2" in classes(html, "#d")
    assert "text-muted-foreground" in classes(html, "#d")

    assert attr_of(html, "#a", "data-slot") == "item-actions"
    assert "gap-2" in classes(html, "#a")

    assert attr_of(html, "#s", "data-slot") == "item-separator"
    assert attr_of(html, "#s", "role") == "none"
    assert "h-px" in classes(html, "#s")
    assert "w-full" in classes(html, "#s")
    assert "bg-border" in classes(html, "#s")
  end

  test "media variants" do
    assigns = %{}

    html = rendered_to_string(~H|<Item.item_media id="m" variant="icon">x</Item.item_media>|)
    assert attr_of(html, "#m", "data-variant") == "icon"

    for class <- ~w(size-8 rounded-sm border bg-muted) do
      assert class in classes(html, "#m"), "icon media lacks #{class}"
    end

    html = rendered_to_string(~H|<Item.item_media id="m" variant="image">x</Item.item_media>|)

    for class <- ~w(size-10 overflow-hidden rounded-sm [&_img]:size-full [&_img]:object-cover) do
      assert class in classes(html, "#m"), "image media lacks #{class}"
    end

    html = rendered_to_string(~H|<Item.item_media id="m">x</Item.item_media>|)
    assert "bg-transparent" in classes(html, "#m")

    assert_raise ArgumentError, ~r/"big".*variant/s, fn ->
      rendered_to_string(~H|<Item.item_media variant="big">x</Item.item_media>|)
    end
  end

  test "navigate, patch and href render a link with the same classes" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<Item.item id="i" navigate="/billing" variant="outline">x</Item.item>|
      )

    assert attr_of(html, "a", "data-phx-link") == "redirect"
    assert attr_of(html, "a", "href") == "/billing"
    assert attr_of(html, "a", "data-slot") == "item"
    assert attr_of(html, "a", "data-variant") == "outline"
    assert "rounded-md" in classes(html, "a")
    assert "border-border" in classes(html, "a")
    assert "hover:bg-accent/50" in classes(html, "a")
    refute html =~ "<div"

    html = rendered_to_string(~H|<Item.item patch="/list?page=2">x</Item.item>|)
    assert attr_of(html, "a", "data-phx-link") == "patch"
    assert attr_of(html, "a", "href") == "/list?page=2"

    html =
      rendered_to_string(~H|<Item.item href="/docs" target="_blank" rel="noopener">x</Item.item>|)

    assert attr_of(html, "a", "href") == "/docs"
    assert attr_of(html, "a", "target") == "_blank"
    refute attr_of(html, "a", "data-phx-link")
  end

  test "a plain item has no hover class of a link" do
    assigns = %{}
    html = rendered_to_string(~H|<Item.item id="i">x</Item.item>|)
    refute "hover:bg-accent/50" in classes(html, "#i")
    assert html =~ "<div"
  end

  test "the caller's class wins and rest is spread" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Item.item id="i" class="p-6 rounded-xl" phx-click="open" data-testid="row">x</Item.item>
      """)

    classes = classes(html, "#i")
    assert "p-6" in classes
    refute "p-4" in classes
    assert "rounded-xl" in classes
    refute "rounded-md" in classes
    assert attr_of(html, "#i", "phx-click") == "open"
    assert attr_of(html, "#i", "data-testid") == "row"
  end

  test "a list is announced when the caller adds the roles" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Item.item_group id="g" role="list">
        <div role="listitem">
          <Item.item>x</Item.item>
        </div>
      </Item.item_group>
      """)

    assert attr_of(html, "#g", "role") == "list"
  end

  test "no class uses the old focus classes, a physical direction or a bare radius" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Item.item_group>
        <Item.item navigate="/a" variant="muted" size="sm">
          <Item.item_media variant="icon">x</Item.item_media>
          <Item.item_content>
            <Item.item_title>t</Item.item_title><Item.item_description>d</Item.item_description>
          </Item.item_content>
          <Item.item_actions>a</Item.item_actions>
        </Item.item>
        <Item.item_separator />
      </Item.item_group>
      """)

    for class <- Regex.scan(~r/class="([^"]*)"/, html, capture: :all_but_first) |> List.flatten() do
      refute class =~ "ring-ring/50"
      refute class =~ "outline-none"
      refute class =~ "focus-visible:ring"
      refute class =~ "focus-visible:border-ring"
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
      refute class =~ ~r/rounded(?![-\w])/
    end
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("item")
    assert sw

    for {fun, attrs} <- [
          item: ~w(variant size navigate patch href class rest inner_block),
          item_media: ~w(variant class rest inner_block),
          item_content: ~w(class rest inner_block),
          item_title: ~w(class rest inner_block),
          item_description: ~w(class rest inner_block),
          item_actions: ~w(class rest inner_block),
          item_header: ~w(class rest inner_block),
          item_footer: ~w(class rest inner_block),
          item_group: ~w(class rest inner_block),
          item_separator: ~w(class rest)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "item.sw.md lacks #{fun} #{attr}"
    end
  end
end
