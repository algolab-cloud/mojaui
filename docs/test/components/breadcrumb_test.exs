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
end
