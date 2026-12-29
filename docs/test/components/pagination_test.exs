defmodule MojaUIDocs.Components.PaginationTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Pagination

  defp pages(assigns) do
    ~H"""
    <.pagination id="pages" class="mt-2">
      <.pagination_content>
        <.pagination_item><.pagination_previous patch="?page=1" /></.pagination_item>
        <.pagination_item><.pagination_link patch="?page=1">1</.pagination_link></.pagination_item>
        <.pagination_item>
          <.pagination_link patch="?page=2" current>2</.pagination_link>
        </.pagination_item>
        <.pagination_item><.pagination_ellipsis /></.pagination_item>
        <.pagination_item><.pagination_next patch="?page=3" /></.pagination_item>
      </.pagination_content>
    </.pagination>
    """
  end

  test "a link with only an icon keeps the name its caller gave it" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.pagination_link href="#previous" aria-label="Earlier">&lt;</.pagination_link>
      <.pagination_link href="#off" aria-label="Off" disabled>&gt;</.pagination_link>
      """)

    assert attr_of(html, "a[href]", "aria-label") == "Earlier"
    assert attr_of(html, "a[aria-disabled]", "aria-label") == "Off"
  end

  test "the nav is named Pagination in English and Kurasa in Kiswahili" do
    with_locale("en", fn ->
      html = rendered_to_string(pages(%{}))
      assert attr_of(html, "nav", "aria-label") == "Pagination"
      assert attr_of(html, "nav", "data-slot") == "pagination"
      assert attr_of(html, "nav", "id") == "pages"
      assert "mx-auto" in classes(html, "nav")
      assert "justify-center" in classes(html, "nav")
      assert "mt-2" in classes(html, "nav")
      assert "gap-1" in classes(html, "ul")
    end)

    with_locale("sw", fn ->
      html = rendered_to_string(pages(%{}))
      assert attr_of(html, "nav", "aria-label") == "Kurasa"
    end)
  end

  test "the current page has aria-current and the outline look; the others are ghost" do
    html = rendered_to_string(pages(%{}))

    assert attr_of(html, "a[aria-current=page]", "data-slot") == "pagination-link"
    assert attr_of(html, "a[aria-current=page]", "href") == "?page=2"
    current = classes(html, "a[aria-current=page]")
    assert "border" in current
    assert "bg-background" in current
    assert "size-9" in current
    assert "rounded-md" in current

    other = classes(html, ~s|a[data-slot=pagination-link]:not([aria-current])|)
    assert "hover:bg-accent" in other
    refute "border" in other
    assert "size-9" in other
    refute attr_of(html, ~s|a[data-slot=pagination-link]:not([aria-current])|, "aria-current")
  end

  test "a page link patches, navigates or follows a plain href" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.pagination_link patch="?page=4">4</.pagination_link>
      """)

    assert attr_of(html, "a", "data-phx-link") == "patch"

    html = rendered_to_string(~H|<.pagination_link navigate="/p/4">4</.pagination_link>|)
    assert attr_of(html, "a", "data-phx-link") == "redirect"

    html = rendered_to_string(~H|<.pagination_link href="/p/4">4</.pagination_link>|)
    assert attr_of(html, "a", "href") == "/p/4"
  end

  test "previous and next have Lucide chevrons, a name and a word, in English" do
    with_locale("en", fn ->
      html = rendered_to_string(pages(%{}))

      assert attr_of(html, "[data-slot=pagination-previous]", "aria-label") ==
               "Go to previous page"

      assert attr_of(html, "[data-slot=pagination-next]", "aria-label") == "Go to next page"
      assert html =~ ~r/<span[^>]*class="hidden sm:block"[^>]*>\s*Previous\s*<\/span>/
      assert html =~ ~r/<span[^>]*class="hidden sm:block"[^>]*>\s*Next\s*<\/span>/
      # chevron-left, then chevron-right
      assert html =~ "m15 18-6-6 6-6"
      assert html =~ "m9 18 6-6-6-6"
      assert "h-9" in classes(html, "[data-slot=pagination-previous]")
      assert "sm:ps-2.5" in classes(html, "[data-slot=pagination-previous]")
      assert "sm:pe-2.5" in classes(html, "[data-slot=pagination-next]")
    end)
  end

  test "previous and next in Kiswahili" do
    with_locale("sw", fn ->
      html = rendered_to_string(pages(%{}))
      assert html =~ ~r/<span[^>]*class="hidden sm:block"[^>]*>\s*Iliyotangulia\s*<\/span>/
      assert html =~ ~r/<span[^>]*class="hidden sm:block"[^>]*>\s*Inayofuata\s*<\/span>/

      assert attr_of(html, "[data-slot=pagination-previous]", "aria-label") ==
               "Nenda kwenye ukurasa uliotangulia"

      assert attr_of(html, "[data-slot=pagination-next]", "aria-label") ==
               "Nenda kwenye ukurasa unaofuata"

      refute html =~ ">Previous<"
    end)
  end

  test "a disabled previous or next has no href and says it is disabled" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.pagination_previous disabled patch="?page=0" />
      <.pagination_next disabled href="/x" />
      """)

    for slot <- ["pagination-previous", "pagination-next"] do
      sel = "a[data-slot=#{slot}]"
      assert attr_of(html, sel, "aria-disabled") == "true"
      assert attr_of(html, sel, "role") == "link"
      refute attr_of(html, sel, "href")
      refute attr_of(html, sel, "data-phx-link")
      assert "aria-disabled:pointer-events-none" in classes(html, sel)
      assert "aria-disabled:opacity-50" in classes(html, sel)
    end
  end

  test "a disabled page link has no href either" do
    assigns = %{}
    html = rendered_to_string(~H|<.pagination_link disabled href="/x">9</.pagination_link>|)
    assert attr_of(html, "a", "aria-disabled") == "true"
    refute attr_of(html, "a", "href")
  end

  test "the ellipsis says More pages and Kurasa zaidi" do
    with_locale("en", fn ->
      html = rendered_to_string(pages(%{}))
      assert html =~ ~s(<span class="sr-only">More pages</span>)
      assert "size-9" in classes(html, "[data-slot=pagination-ellipsis]")
    end)

    with_locale("sw", fn ->
      html = rendered_to_string(pages(%{}))
      assert html =~ ~s(<span class="sr-only">Kurasa zaidi</span>)
    end)
  end

  test "label, size and an unknown size" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.pagination label="Results">
        <.pagination_content></.pagination_content>
      </.pagination>
      """)

    assert attr_of(html, "nav", "aria-label") == "Results"

    html = rendered_to_string(~H|<.pagination_link href="#" size="sm">1</.pagination_link>|)
    assert "h-8" in classes(html, "a")

    assert_raise ArgumentError, ~r/invalid value "huge" for attribute size/, fn ->
      rendered_to_string(~H|<.pagination_link href="#" size="huge">1</.pagination_link>|)
    end
  end

  defp listed(attrs) do
    assigns = %{attrs: Map.merge(%{page: 1, count: 12, path: &"/p/#{&1}"}, Map.new(attrs))}
    rendered_to_string(~H|<.pagination_pages {@attrs} />|)
  end

  # What stands between the two arrows: page numbers, and "…" for a gap.
  defp places(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("li")
    |> Enum.map(fn li ->
      if Enum.any?(LazyHTML.query(li, "[data-slot=pagination-ellipsis]")),
        do: "…",
        else: li |> LazyHTML.text() |> String.trim()
    end)
    |> Enum.slice(1..-2//1)
    |> Enum.join(" ")
  end

  # Many pages in one test: a busy machine needs longer.
  @tag timeout: 180_000
  test "the pages around the current one, always in the same number of places" do
    assert places(listed(page: 1)) == "1 2 3 4 5 … 12"
    assert places(listed(page: 4)) == "1 2 3 4 5 … 12"
    assert places(listed(page: 5)) == "1 … 4 5 6 … 12"
    assert places(listed(page: 8)) == "1 … 7 8 9 … 12"
    assert places(listed(page: 9)) == "1 … 8 9 10 11 12"
    assert places(listed(page: 12)) == "1 … 8 9 10 11 12"
    assert places(listed(page: 2, count: 7)) == "1 2 3 4 5 6 7"
    assert places(listed(page: 10, count: 20, siblings: 2)) == "1 … 8 9 10 11 12 … 20"

    for count <- 1..15, siblings <- 0..2, page <- 1..count do
      shown = places(listed(page: page, count: count, siblings: siblings)) |> String.split(" ")
      assert length(shown) == min(count, 2 * siblings + 5)
      assert to_string(page) in shown
    end
  end

  test "links patch to the path, and the ends lead nowhere" do
    html = listed(page: 1)
    assert attr_of(html, "[aria-current=page]", "href") == "/p/1"
    assert attr_of(html, "[aria-current=page]", "data-phx-link") == "patch"
    assert attr_of(html, "li:first-child a", "aria-disabled") == "true"
    refute attr_of(html, "li:first-child a", "href")
    assert attr_of(html, "li:last-child a", "href") == "/p/2"

    # a page past the end is the last one
    assert attr_of(listed(page: 40), "[aria-current=page]", "href") == "/p/12"
  end

  test "with an event the places are buttons that send the page" do
    html = listed(page: 3, path: nil, on_page: "go", target: "#x")
    assert attr_of(html, "button[aria-current=page]", "phx-value-page") == "3"
    assert attr_of(html, "li:last-child button", "phx-value-page") == "4"
    assert attr_of(html, "li:last-child button", "phx-click") == "go"
    assert attr_of(html, "li:last-child button", "phx-target") == "#x"
    refute html =~ "<a"
  end

  test "the looks: a tray that slides, a sentence, dots with names" do
    assert attr_of(listed(variant: "segmented"), "ul", "data-slide")
    refute attr_of(listed([]), "ul", "data-slide")

    with_locale("en", fn ->
      assert listed(page: 2, variant: "compact") =~ "Page 2 of 12"

      assert attr_of(listed(page: 2, count: 4, variant: "dots"), "[aria-current]", "aria-label") ==
               "Page 2"
    end)

    with_locale("sw", fn ->
      assert listed(page: 2, variant: "compact") =~ "Ukurasa wa 2 kati ya 12"

      assert attr_of(listed(page: 2, count: 4, variant: "dots"), "[aria-current]", "aria-label") ==
               "Ukurasa 2"
    end)
  end

  test "a path or an event, and a known look" do
    assert_raise ArgumentError, ~r/either/, fn -> listed(path: nil) end
    assert_raise ArgumentError, ~r/either/, fn -> listed(on_page: "go") end
    assert_raise ArgumentError, ~r/"roman"/, fn -> listed(variant: "roman") end
  end
end
