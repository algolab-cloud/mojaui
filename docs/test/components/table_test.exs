defmodule MojaUIDocs.Components.TableTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Table

  defp invoices(assigns) do
    ~H"""
    <.table id="invoices" class="max-w-xl">
      <.table_caption>Recent invoices</.table_caption>
      <.table_header>
        <.table_row>
          <.table_head>Invoice</.table_head>
          <.table_head class="text-end">Amount</.table_head>
        </.table_row>
      </.table_header>
      <.table_body>
        <.table_row data-state="selected">
          <.table_cell class="font-medium">INV001</.table_cell>
          <.table_cell class="text-end tabular-nums" colspan="1">250.00</.table_cell>
        </.table_row>
      </.table_body>
      <.table_footer>
        <.table_row>
          <.table_cell>Total</.table_cell>
          <.table_cell class="text-end tabular-nums">250.00</.table_cell>
        </.table_row>
      </.table_footer>
    </.table>
    """
  end

  test "the table sits in a scrolling container, and the class goes on the table" do
    html = rendered_to_string(invoices(%{}))

    container = classes(html, "[data-slot=table-container]")
    assert "relative" in container
    assert "w-full" in container
    assert "overflow-x-auto" in container

    table = classes(html, "table")
    assert "w-full" in table
    assert "caption-bottom" in table
    assert "text-sm" in table
    assert "max-w-xl" in table
    assert attr_of(html, "table", "id") == "invoices"
    assert html =~ ~r/<div[^>]*table-container[^>]*>\s*<table/
  end

  test "each part has its shadcn slot and classes" do
    html = rendered_to_string(invoices(%{}))

    assert "[&_tr]:border-b" in classes(html, "thead[data-slot=table-header]")
    assert "[&_tr:last-child]:border-0" in classes(html, "tbody[data-slot=table-body]")

    footer = classes(html, "tfoot[data-slot=table-footer]")
    assert "border-t" in footer
    assert "bg-muted/50" in footer
    assert "font-medium" in footer

    head = classes(html, "th[data-slot=table-head]")
    assert "h-10" in head
    assert "px-2" in head
    assert "text-start" in head
    assert "text-foreground" in head
    assert "whitespace-nowrap" in head

    cell = classes(html, "td[data-slot=table-cell]")
    assert "p-2" in cell
    assert "align-middle" in cell

    caption = classes(html, "caption[data-slot=table-caption]")
    assert "mt-4" in caption
    assert "text-muted-foreground" in caption
  end

  test "a row hovers and a selected row has data-state, never aria-selected" do
    html = rendered_to_string(invoices(%{}))

    row = classes(html, "tbody tr")
    assert "hover:bg-muted/50" in row
    assert "data-[state=selected]:bg-muted" in row
    assert "border-b" in row
    assert attr_of(html, "tbody tr", "data-state") == "selected"
    refute html =~ "aria-selected"
    refute attr_of(html, "thead tr", "data-state")
  end

  test "heads and cells take their own class and the table helper classes" do
    html = rendered_to_string(invoices(%{}))

    assert "text-end" in classes(html, "td.tabular-nums")
    assert "tabular-nums" in classes(html, "td.tabular-nums")
    assert attr_of(html, "td.tabular-nums", "colspan") == "1"
    assert "font-medium" in classes(html, "td.font-medium")
  end

  test "no physical direction utilities" do
    html = rendered_to_string(invoices(%{}))
    refute html =~ "text-left"
    refute html =~ "pr-0"
    assert "[&:has([role=checkbox])]:pe-0" in classes(html, "th")
    assert "[&:has([role=checkbox])]:pe-0" in classes(html, "td")
  end

  test "the text passes through untouched in both languages" do
    for locale <- ["en", "sw"] do
      with_locale(locale, fn ->
        html = rendered_to_string(invoices(%{}))
        assert html =~ "Recent invoices"
      end)
    end
  end

  test "a label makes the scrolling container a named stop; without one it is not" do
    assigns = %{}
    box = "[data-slot=table-container]"

    html = rendered_to_string(~H|<.table label="Invoices">
  <tr></tr>
</.table>|)
    assert attr_of(html, box, "role") == "region"
    assert attr_of(html, box, "aria-label") == "Invoices"
    assert attr_of(html, box, "tabindex") == "0"

    html = rendered_to_string(~H|<.table>
  <tr></tr>
</.table>|)
    assert attr_of(html, box, "tabindex") == nil
    assert attr_of(html, box, "role") == nil
  end

  test "size, stripes, lines and a heading that stays are off until they are asked for" do
    assigns = %{}
    plain = rendered_to_string(~H|<.table id="t">x</.table>|)
    assert classes(plain, "#t") == ~w(w-full caption-bottom text-sm)

    html =
      rendered_to_string(~H|<.table id="t" size="sm" striped lines="cells" sticky>x</.table>|)

    classes = classes(html, "#t")
    assert "[&_td]:py-1" in classes
    assert "[&_thead_th]:sticky" in classes
    assert "[&_:is(th,td):not(:last-child)]:border-e" in classes
    # a selected or hovered row keeps its own fill
    assert Enum.any?(classes, &(&1 =~ "nth-child(even):not(:hover,[data-state=selected])"))
  end

  test "only a row that asks for it comes in" do
    assigns = %{}
    html = rendered_to_string(~H|<table>
  <tbody>
    <.table_row id="r" enter>
      <td>x</td>
    </.table_row>
  </tbody>
</table>|)
    assert "animate-enter" in classes(html, "#r")
    html = rendered_to_string(~H|<table>
  <tbody>
    <.table_row id="r">
      <td>x</td>
    </.table_row>
  </tbody>
</table>|)
    refute "animate-enter" in classes(html, "#r")
  end

  test "an unknown size raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/size "huge"/, fn ->
      rendered_to_string(~H|<.table size="huge">x</.table>|)
    end
  end
end
