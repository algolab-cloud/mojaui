defmodule MojaUIDocs.Components.DataListTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.DataList

  defp list(assigns) do
    ~H"""
    <.data_list id="dl" framed={@framed} class="md:hidden">
      <.data_list_item title="INV-1" value="TZS 5" sub="2 Dec" patch="?id=1" current>
        <:meta label="Customer">Asha</:meta>
        <:footer_start>Paid</:footer_start>
        <:footer_end>10:42</:footer_end>
        <:body><b id="inline">form</b></:body>
      </.data_list_item>
      <.data_list_item title="INV-2" />
    </.data_list>
    """
  end

  test "a framed list is a ul with rounded-xl and the caller's class" do
    html = rendered_to_string(list(%{framed: true}))
    assert attr_of(html, "ul", "id") == "dl"
    classes = classes(html, "ul")
    for c <- ~w(rounded-xl border divide-y md:hidden), do: assert(c in classes)
    assert attr_of(html, "li", "aria-current") == "true"
    assert attr_of(html, "li a", "data-phx-link") == "patch"
    assert attr_of(html, "li a", "href") == "?id=1"
    assert html =~ "TZS 5"
    assert html =~ ~r/<dt[^>]*>Customer<\/dt>/
    assert html =~ ~s(id="inline")
  end

  test "an open list keeps only the rules between items" do
    classes = classes(rendered_to_string(list(%{framed: false})), "ul")
    assert "divide-y" in classes
    refute "border" in classes
    refute "rounded-xl" in classes
  end

  test "an item with no link has a plain title" do
    html = rendered_to_string(list(%{framed: true}))
    assert [_] = Regex.scan(~r/<a /, html)
    assert html =~ "INV-2"
  end
end
