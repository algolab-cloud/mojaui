defmodule MojaUIDocs.Components.DataTableTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  @rows [
    %{id: 1, name: "Baraka", n: 3},
    %{id: 2, name: "Amina", n: 20},
    %{id: 3, name: "Chausiku", n: 1}
  ]

  defp table(opts) do
    assigns =
      Map.merge(
        %{
          rows: @rows,
          query: TableQuery.new(),
          extra: %{on_sort: "sort", on_page: "page", on_select: "select", target: "#host"}
        },
        Map.new(opts)
      )

    rendered_to_string(~H"""
    <.data_table id="t" label="People" rows={@rows} query={@query} class="mt-2" {@extra}>
      <:col :let={r} label="Name" sort_key="name">{r.name}</:col>
      <:col :let={r} label="Count" sort_key="count" field={:n} align="end">{r.n}</:col>
      <:col :let={r} label="Note" mobile="hidden">note {r.id}</:col>
      <:bulk :let={ids}><b id="ids">{Enum.join(ids, "+")}</b></:bulk>
      <:empty title="Nobody yet"><a id="add">Add</a></:empty>
    </.data_table>
    """)
  end

  defp doc(html), do: LazyHTML.from_fragment(html)

  defp all(html, selector, name),
    do: html |> doc() |> LazyHTML.query(selector) |> LazyHTML.attribute(name)

  defp text(html, selector), do: html |> doc() |> LazyHTML.query(selector) |> LazyHTML.text()
  defp row_ids(html), do: all(html, "tbody tr[id]", "id")

  test "the table has its name, and the sorted header says its direction" do
    html = table(query: TableQuery.new(sort_by: "count", sort_dir: "desc"))
    assert "mt-2" in classes(html, "#t")
    assert attr_of(html, "table", "aria-label") == "People"
    assert all(html, "th", "aria-sort") == ["none", "descending"]
    # `field` names what to sort by when the key is not the row's
    assert row_ids(html) == ["t-row-2", "t-row-1", "t-row-3"]
  end

  test "the headers, the boxes and the pager send their events to the target" do
    html = table(query: TableQuery.new(page_size: 2))
    assert attr_of(html, "#t-sort-name", "phx-click") == "sort"
    assert attr_of(html, "#t-sort-name", "phx-value-key") == "name"
    assert attr_of(html, "#t-select-all", "phx-value-ids") == ~s(["1","2"])
    assert attr_of(html, "#t-row-1-select", "phx-value-id") == "1"
    assert attr_of(html, "#t-next", "phx-click") == "page"
    assert attr_of(html, "#t-next", "phx-value-page") == "2"
    assert attr_of(html, "#t-previous", "aria-disabled") == "true"
    refute attr_of(html, "#t-previous", "phx-click")

    for id <- ~w(t-sort-name t-select-all t-row-1-select t-next),
        do: assert(attr_of(html, "##{id}", "phx-target") == "#host")
  end

  test "a selected row has data-state and a checked box, never aria-selected" do
    html = table(query: TableQuery.new(selected: [1]))
    assert attr_of(html, "#t-row-1", "data-state") == "selected"
    assert attr_of(html, "#t-row-1-select", "checked")
    refute attr_of(html, "#t-row-2", "data-state")
    assert attr_of(html, "#t-select-all", "data-indeterminate") == "true"
    refute html =~ "aria-selected"
    assert attr_of(html, "#t-row-1-select", "aria-labelledby") == "t-row-1-select t-row-1-title"
    assert text(html, "#t-row-1-title") =~ "Baraka"

    html = table(query: TableQuery.new(selected: [1, 2, 3]))
    assert attr_of(html, "#t-select-all", "checked")
  end

  test "the bulk bar shows with a selection and gives the keys to its actions" do
    refute table([]) =~ "t-bulk"
    html = table(query: TableQuery.new(selected: [1, 2]))
    assert text(html, "#ids") == "1+2"
    assert attr_of(html, "#t-clear", "phx-value-none") == "true"
    assert attr_of(html, "#t-clear", "phx-click") =~ "select"
  end

  test "without on_select there is no checkbox" do
    html = table(extra: %{on_sort: "sort"}, query: TableQuery.new(selected: [1]))
    refute attr_of(html, "input", "type")
    refute html =~ "t-bulk"
  end

  test "with total the rows are one page already, left in their order" do
    html =
      table(
        query: TableQuery.new(sort_by: "name", page: 2, page_size: 3),
        extra: %{total: 7, on_page: "page"}
      )

    assert row_ids(html) == ["t-row-1", "t-row-2", "t-row-3"]

    assert with_locale("en", fn ->
             table(query: TableQuery.new(page: 2, page_size: 3), extra: %{total: 7})
           end)
           |> text("#t-range") =~ "Showing 4–6 of 7"
  end

  test "with patch the headers and the pager are links" do
    html =
      table(
        query: TableQuery.new(page_size: 2, sort_by: "name"),
        extra: %{patch: &("?" <> URI.encode_query(TableQuery.to_params(&1)))}
      )

    assert attr_of(html, "a#t-sort-name", "href") == "?dir=desc&sort=name"
    assert attr_of(html, "a#t-next", "href") == "?dir=asc&page=2&sort=name"
    refute attr_of(html, "a#t-previous", "href")
    refute attr_of(html, "#t-next", "phx-click")
  end

  test "loading, error and empty take the place of the rows and the pager" do
    paged = TableQuery.new(page_size: 2, selected: [1])

    for {extra, slot} <- [
          {%{loading: true}, "list-skeleton"},
          {%{error: true, on_retry: "again"}, "list-error"}
        ] do
      html = table(query: paged, extra: Map.put(extra, :on_select, "select"))
      assert attr_of(html, "[data-slot=#{slot}]", "data-slot")
      assert row_ids(html) == []
      refute html =~ "data-table-pager"
      refute html =~ "t-bulk"
      # the checkbox column and three columns
      assert attr_of(html, "tbody td", "colspan") == "4"
    end

    assert table(query: paged, extra: %{error: "Gone"}) |> text("[role=alert]") =~ "Gone"
    html = table(rows: [], query: paged)
    assert text(html, "[data-slot=empty]") =~ "Nobody yet"
    assert attr_of(html, "[data-slot=empty-content] a", "id") == "add"
  end

  test "below 640 px the first column is the title and a hidden column goes" do
    # `display` changes there, so the roles are written out
    html = table([])
    assert attr_of(html, "table", "role") == "table"
    assert attr_of(html, "tbody", "role") == "rowgroup"
    assert attr_of(html, "#t-row-1", "role") == "row"
    assert attr_of(html, "#t-row-1-title", "role") == "cell"
    assert "max-sm:order-2" in classes(html, "#t-row-1-title")
    labels = text(html, "#t-row-1 td > span.text-muted-foreground")
    assert labels =~ "Count"
    refute labels =~ "Note"
  end

  test "a row click is on the cells, not on the checkbox" do
    html =
      table(extra: %{on_select: "select", row_click: &Phoenix.LiveView.JS.patch("/p/#{&1.id}")})

    assert attr_of(html, "#t-row-1-title", "phx-click") =~ "/p/1"
    refute attr_of(html, "#t-row-1 td:first-child", "phx-click")
  end

  test "a key that cannot be an id still gives one" do
    html = table(extra: %{row_key: &"#{&1.name} x", on_select: "select"})
    assert Enum.all?(row_ids(html), &(&1 =~ ~r/^t-row-\d+$/))
    assert attr_of(html, "tbody input", "phx-value-id") == "Baraka x"
  end

  test "a row without an id or a row_key raises" do
    assert_raise ArgumentError, ~r/row_key/, fn -> table(rows: [%{name: "x", n: 1}]) end
  end

  test "the texts in English and in Kiswahili" do
    query = TableQuery.new(page_size: 2, selected: [1, 2])
    en = with_locale("en", fn -> table(query: query) end)
    assert text(en, "#t-range") =~ "Showing 1–2 of 3"
    assert text(en, "#t-bulk") =~ "2 rows selected"
    assert attr_of(en, "#t-clear", "aria-label") == "Clear selection"
    assert attr_of(en, "#t-select-all", "aria-label") == "Select all on this page"

    sw = with_locale("sw", fn -> table(query: query) end)
    assert text(sw, "#t-range") =~ "Inaonyesha 1–2 kati ya 3"
    assert text(sw, "#t-bulk") =~ "Safu 2 zimechaguliwa"
    assert attr_of(sw, "#t-clear", "aria-label") == "Ondoa uchaguzi"
    assert attr_of(sw, "#t-select-all", "aria-label") == "Chagua zote kwenye ukurasa huu"
    assert text(sw, "#t-next") =~ "Inayofuata"
  end
end
