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

  describe "opening a row" do
    defp open(extra) do
      extra = Map.merge(%{on_select: "select"}, Map.new(extra))

      assigns = %{
        rows: Map.fetch!(extra, :rows),
        extra: Map.delete(extra, :rows),
        query: TableQuery.new()
      }

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} query={@query} {@extra}>
        <:col :let={r} label="Name">{r.name}</:col>
        <:col :let={r} label="Count">{r.n}</:col>
      </.data_table>
      """)
    end

    test "row_link puts a link in the title cell, and the other cells navigate once" do
      html = open(rows: @rows, row_link: &"/p/#{&1.id}")
      assert attr_of(html, "#t-row-1-title a", "href") == "/p/1"
      assert attr_of(html, "#t-row-1-title a", "data-phx-link") == "redirect"
      assert text(html, "#t-row-1-title a") =~ "Baraka"
      # the link covers the cell, so the cell has no click of its own
      refute attr_of(html, "#t-row-1-title", "phx-click")
      assert "relative" in classes(html, "#t-row-1-title")
      assert attr_of(html, "#t-row-1 td:last-child", "phx-click") =~ "/p/1"
      refute attr_of(html, "#t-row-1 td:first-child", "phx-click")
      # the row is not a tab stop, the link is
      refute attr_of(html, "#t-row-1", "tabindex")
    end

    test "row_click puts a button in the title cell, and the other cells run the same JS" do
      html = open(rows: @rows, row_click: &Phoenix.LiveView.JS.push("open", value: %{id: &1.id}))
      assert attr_of(html, "#t-row-1-title button", "type") == "button"
      assert attr_of(html, "#t-row-1-title button", "phx-click") =~ "open"
      assert text(html, "#t-row-1-title button") =~ "Baraka"
      refute attr_of(html, "#t-row-1-title", "phx-click")
      assert attr_of(html, "#t-row-1 td:last-child", "phx-click") =~ "open"
      refute attr_of(html, "#t-row-1 td:first-child", "phx-click")
      refute attr_of(html, "#t-row-1", "tabindex")
    end

    test "a row whose function gives nil does not open" do
      for attr <- [:row_click, :row_link] do
        fun = fn r ->
          if r.id == 1,
            do: if(attr == :row_link, do: "/p", else: Phoenix.LiveView.JS.push("open"))
        end

        html = open([{:rows, @rows}, {attr, fun}])
        assert attr_of(html, "#t-row-1 td:last-child", "phx-click")
        refute attr_of(html, "#t-row-2 td:last-child", "phx-click")
        assert html |> doc() |> LazyHTML.query("td a, td button") |> Enum.count() == 1
        refute "cursor-pointer" in classes(html, "#t-row-2-title")
      end
    end

    test "the button and the cells send their event to the target" do
      html = open(rows: @rows, row_click: fn _ -> "open" end, target: "#host")
      assert attr_of(html, "#t-row-1-title button", "phx-target") == "#host"
      assert attr_of(html, "#t-row-1 td:last-child", "phx-target") == "#host"
    end

    test "without either there is no control, and both together raise" do
      html = open(rows: @rows)
      refute attr_of(html, "#t-row-1-title a", "href")
      refute attr_of(html, "#t-row-1-title button", "type")

      assert_raise ArgumentError, ~r/row_link.*row_click/, fn ->
        open(rows: @rows, row_link: &"/p/#{&1.id}", row_click: &Phoenix.LiveView.JS.push(&1.name))
      end
    end
  end

  test "selected keys of rows that are gone are not counted or given to the bulk action" do
    html = table(rows: [hd(@rows)], query: TableQuery.new(selected: [1, 2, 99]))
    assert text(html, "#t-bulk") =~ "1 row selected"
    assert text(html, "#ids") == "1"
    assert text(html, "#t-status") =~ "1 row selected"

    # a filtered-out row is gone from the list too, on every page
    html = table(query: TableQuery.new(selected: [2, 3, 99], page_size: 2))
    assert text(html, "#ids") == "2+3"

    # one page of a database list cannot tell, so it keeps what it is given
    html =
      table(
        rows: [hd(@rows)],
        extra: %{total: 3, on_select: "select"},
        query: TableQuery.new(selected: [1, 99])
      )

    assert text(html, "#ids") == "1+99"
  end

  test "without a query it is a plain table" do
    assigns = %{rows: @rows}

    html =
      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows}>
        <:col :let={r} label="Name" sort_key="name">{r.name}</:col>
        <:empty title="Nobody yet" />
      </.data_table>
      """)

    assert row_ids(html) == ["t-row-1", "t-row-2", "t-row-3"]
    refute html =~ "button"
    refute html =~ "data-table-pager"
    refute html =~ "input"
    refute attr_of(html, "th", "aria-sort")
    assert text(html, "th") =~ "Name"

    assert_raise ArgumentError, ~r/query/, fn ->
      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} on_select="select">
        <:col :let={r} label="Name">{r.name}</:col>
      </.data_table>
      """)
    end
  end

  test "row_attrs gives a row its own attributes, and a class is merged" do
    html =
      table(
        extra: %{
          row_attrs: fn r ->
            %{
              "data-status": if(r.n > 2, do: "open", else: "closed"),
              class: "opacity-50",
              id: "x"
            }
          end
        }
      )

    assert attr_of(html, "#t-row-1", "data-status") == "open"
    assert attr_of(html, "#t-row-3", "data-status") == "closed"
    assert "opacity-50" in classes(html, "#t-row-1")
    assert "border-b" in classes(html, "#t-row-1")
    # the table keeps the id of its rows
    assert row_ids(html) == ["t-row-1", "t-row-2", "t-row-3"]

    # `data-state` is the selection's where there is one
    states = fn extra ->
      extra = Map.put(extra, :row_attrs, fn _ -> ["data-state": "done"] end)

      all(
        table(extra: extra, query: TableQuery.new(selected: [1])),
        "tbody tr[id]",
        "data-state"
      )
    end

    assert states.(%{}) == ["done", "done", "done"]
    assert states.(%{on_select: "select"}) == ["selected"]
  end

  test "row_id names the rows" do
    html = table(extra: %{row_id: &"person-#{&1.id}", on_select: "select"})
    assert row_ids(html) == ["person-1", "person-2", "person-3"]
    assert attr_of(html, "#person-2-select", "phx-value-id") == "2"

    assert attr_of(html, "#person-2-select", "aria-labelledby") ==
             "person-2-select person-2-title"
  end

  describe "a stream" do
    defp stream(rows), do: Phoenix.LiveView.LiveStream.new(:rows, 0, rows, [])

    defp streamed(extra, rows \\ @rows) do
      assigns = %{rows: stream(rows), extra: Map.new(extra)}

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} {@extra}>
        <:col :let={r} label="Name" sort_key="name">{r.name}</:col>
        <:empty title="Nobody yet" />
      </.data_table>
      """)
    end

    test "gives its rows to a body that updates as a stream" do
      html = streamed(row_link: &"/p/#{&1.id}")
      assert attr_of(html, "tbody", "phx-update") == "stream"
      assert attr_of(html, "tbody", "id") == "t-body"
      assert row_ids(html) == ["t-empty", "rows-1", "rows-2", "rows-3"]
      assert attr_of(html, "#rows-1-title a", "href") == "/p/1"
      refute attr_of(html, "th", "aria-sort")
    end

    test "keeps the empty state in the body, shown while it is the only row" do
      html = streamed([], [])
      assert text(html, "tbody") =~ "Nobody yet"
      # LiveView removes a child of a stream container that has no id
      assert attr_of(html, "tbody tr", "id") == "t-empty"
      assert "only:table-row" in classes(html, "tbody tr")
      assert "hidden" in classes(html, "tbody tr")
    end

    test "loading hides the rows of the stream and shows the placeholder" do
      html = streamed(loading: true)
      assert attr_of(html, "[data-slot=list-skeleton]", "data-slot")
      assert "hidden" in classes(html, "tbody[phx-update=stream]")
    end

    test "with total the host sorts and pages it, the table only sends the events" do
      html =
        streamed(
          query: TableQuery.new(page_size: 2),
          total: 3,
          on_sort: "sort",
          on_page: "page"
        )

      assert attr_of(html, "#t-sort-name", "phx-click") == "sort"
      assert text(html, "#t-range") =~ "1–2 of 3"
      assert row_ids(html) == ["t-empty", "rows-1", "rows-2", "rows-3"]
    end

    test "raises for what needs the rows" do
      assert_raise ArgumentError, ~r/no selection/, fn ->
        streamed(on_select: "select", query: TableQuery.new(), total: 3)
      end

      assert_raise ArgumentError, ~r/row_id/, fn -> streamed(row_id: &"x-#{&1.id}") end
      assert_raise ArgumentError, ~r/total/, fn -> streamed(query: TableQuery.new()) end
    end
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
