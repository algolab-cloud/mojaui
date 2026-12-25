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
end
