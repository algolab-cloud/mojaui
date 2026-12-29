defmodule MojaUIDocs.Components.BreadcrumbTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Breadcrumb

  defp path(assigns) do
    ~H"""
    <.breadcrumb id="trail" class="mt-2">
      <.breadcrumb_list>
        <.breadcrumb_item>
          <.breadcrumb_link navigate="/">Home</.breadcrumb_link>
        </.breadcrumb_item>
        <.breadcrumb_separator />
        <.breadcrumb_item>
          <.breadcrumb_ellipsis />
        </.breadcrumb_item>
        <.breadcrumb_separator />
        <.breadcrumb_item>
          <.breadcrumb_page>Now</.breadcrumb_page>
        </.breadcrumb_item>
      </.breadcrumb_list>
    </.breadcrumb>
    """
  end

  test "the nav is named in English and has the shadcn slots" do
    with_locale("en", fn ->
      html = rendered_to_string(path(%{}))

      assert attr_of(html, "nav", "aria-label") == "Breadcrumb"
      assert attr_of(html, "nav", "data-slot") == "breadcrumb"
      assert attr_of(html, "nav", "id") == "trail"
      assert "mt-2" in classes(html, "nav")
      assert attr_of(html, "ol", "data-slot") == "breadcrumb-list"
      assert "text-muted-foreground" in classes(html, "ol")
      assert "gap-1.5" in classes(html, "ol")
      assert "sm:gap-2.5" in classes(html, "ol")
      assert "inline-flex" in classes(html, "li[data-slot=breadcrumb-item]")
    end)
  end

  test "the nav is named in Kiswahili" do
    with_locale("sw", fn ->
      html = rendered_to_string(path(%{}))
      assert attr_of(html, "nav", "aria-label") == "Njia ya ukurasa"
      refute html =~ ~s(aria-label="Breadcrumb")
    end)
  end

  test "label replaces the name" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.breadcrumb label="You are here">
        <.breadcrumb_list></.breadcrumb_list>
      </.breadcrumb>
      """)

    assert attr_of(html, "nav", "aria-label") == "You are here"
  end

  test "the current page has aria-current and is not a link to follow" do
    html = rendered_to_string(path(%{}))

    assert attr_of(html, "[data-slot=breadcrumb-page]", "aria-current") == "page"
    assert attr_of(html, "[data-slot=breadcrumb-page]", "aria-disabled") == "true"
    assert attr_of(html, "[data-slot=breadcrumb-page]", "role") == "link"
    refute attr_of(html, "[data-slot=breadcrumb-page]", "href")
    assert "text-foreground" in classes(html, "[data-slot=breadcrumb-page]")
    assert "font-normal" in classes(html, "[data-slot=breadcrumb-page]")
  end

  test "a link takes navigate, patch or href, and hovers to foreground" do
    assigns = %{}

    nav =
      rendered_to_string(~H|<.breadcrumb_link navigate="/a">A</.breadcrumb_link>|)

    assert attr_of(nav, "a", "data-phx-link") == "redirect"
    assert attr_of(nav, "a", "href") == "/a"
    assert "hover:text-foreground" in classes(nav, "a")
    assert "transition-colors" in classes(nav, "a")

    patch =
      rendered_to_string(
        ~H|<.breadcrumb_link patch="/b?x=1" class="font-bold">B</.breadcrumb_link>|
      )

    assert attr_of(patch, "a", "data-phx-link") == "patch"
    assert "font-bold" in classes(patch, "a")

    plain = rendered_to_string(~H|<.breadcrumb_link href="/c">C</.breadcrumb_link>|)
    assert attr_of(plain, "a", "href") == "/c"
    refute attr_of(plain, "a", "data-phx-link")
  end

  test "the separator is hidden from assistive technology and draws chevron-right" do
    html = rendered_to_string(path(%{}))
    sel = "li[data-slot=breadcrumb-separator]"

    assert attr_of(html, sel, "role") == "presentation"
    assert attr_of(html, sel, "aria-hidden") == "true"
    assert "[&>svg]:size-3.5" in classes(html, sel)
    assert html =~ "m9 18 6-6-6-6"
    # a right-to-left page flips it
    assert "rtl:-scale-x-100" in classes(html, sel <> " svg")
  end

  test "a custom separator replaces the chevron" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.breadcrumb_separator class="mx-1">/</.breadcrumb_separator>
      """)

    assert html =~ "/"
    refute html =~ "<svg"
    assert "mx-1" in classes(html, "li")
  end

  test "the ellipsis says More in English and Zaidi in Kiswahili" do
    with_locale("en", fn ->
      html = rendered_to_string(path(%{}))
      assert html =~ ~s(<span class="sr-only">More</span>)
      assert html =~ "circle"
      assert "size-9" in classes(html, "[data-slot=breadcrumb-ellipsis]")
    end)

    with_locale("sw", fn ->
      html = rendered_to_string(path(%{}))
      assert html =~ ~s(<span class="sr-only">Zaidi</span>)
      refute html =~ ">More<"
    end)
  end

  test "the ellipsis class wins over its size" do
    assigns = %{}
    html = rendered_to_string(~H|<.breadcrumb_ellipsis class="size-4" label="Hidden" />|)
    classes = classes(html, "[data-slot=breadcrumb-ellipsis]")
    assert "size-4" in classes
    refute "size-9" in classes
    assert html =~ ~s(<span class="sr-only">Hidden</span>)
  end

  defp trail(attrs) do
    items = for n <- 1..6, do: %{label: "L#{n}", patch: "/l#{n}"}
    assigns = %{attrs: Map.merge(%{id: "t", items: items}, Map.new(attrs))}
    rendered_to_string(~H|<.breadcrumb_trail {@attrs} />|)
  end

  defp folded(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("[data-slot=breadcrumb-item][data-folded]")
    |> Enum.map(&(&1 |> LazyHTML.text() |> String.trim()))
  end

  test "a long trail folds its middle, and keeps the first level and the last ones" do
    assert folded(trail(max: 3)) == ["L2", "L3", "L4"]
    assert folded(trail(max: 5)) == ["L2"]
    assert folded(trail(max: 6)) == []
    refute trail(max: 6) =~ "t-expand"

    html = trail(max: 3)
    assert attr_of(html, "li[data-folded]", "hidden")
    # the last item is where you are, even with a path of its own
    assert html =~ ~r/aria-current="page"[^>]*>\s*L6/
    refute html =~ "/l6"
    # one mark between any two levels: five, and one for the dots
    marks = html |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=breadcrumb-separator]")
    assert Enum.count(marks) == 6
  end

  test "the dots open the path in place and hand the focus on" do
    html = trail(max: 3)
    click = attr_of(html, "#t-expand", "phx-click")
    # in this order, or the focus is lost with the button
    assert ["remove_attr", "focus", "set_attr"] = click |> Jason.decode!() |> Enum.map(&hd/1)
    assert click =~ ~s("to":"#t-1")
    assert attr_of(html, "#t-1", "href") == "/l2"

    with_locale("en", fn -> assert trail(max: 3) =~ "Show the full path" end)
    with_locale("sw", fn -> assert trail(max: 3) =~ "Onyesha njia nzima" end)
  end

  test "another mark; an unknown one and a max below two raise" do
    assigns = %{}
    slash = rendered_to_string(~H|<.breadcrumb_separator variant="slash" />|)
    chevron = rendered_to_string(~H|<.breadcrumb_separator />|)
    assert slash =~ "<svg"
    refute slash == chevron

    assert_raise ArgumentError, ~r/"tilde"/, fn ->
      rendered_to_string(~H|<.breadcrumb_separator variant="tilde" />|)
    end

    assert_raise ArgumentError, ~r/at least 2/, fn -> trail(max: 1) end
  end
end
