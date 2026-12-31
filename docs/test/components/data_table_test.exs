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

  describe "a detail under a row" do
    defp detailed(opts) do
      assigns =
        Map.merge(
          %{rows: @rows, query: TableQuery.new(expanded: [2]), on_expand: "expand"},
          Map.new(opts)
        )

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} query={@query} on_expand={@on_expand} target="#h">
        <:col :let={r} label="Name">{r.name}</:col>
        <:col :let={r} label="Count">{r.n}</:col>
        <:detail :let={r}>about {r.name}</:detail>
      </.data_table>
      """)
    end

    test "only an open one is rendered, and its button says so" do
      html = detailed([])
      assert text(html, "#t-row-2-detail") =~ "about Amina"
      assert attr_of(html, "#t-row-2-detail td", "colspan") == "3"
      refute html =~ "about Baraka"

      assert attr_of(html, "#t-row-2-expand", "aria-expanded") == "true"
      assert attr_of(html, "#t-row-2-expand", "aria-controls") == "t-row-2-detail"
      assert attr_of(html, "#t-row-1-expand", "aria-expanded") == "false"
      refute attr_of(html, "#t-row-1-expand", "aria-controls")
      assert attr_of(html, "#t-row-1-expand", "aria-labelledby") == "t-row-1-expand t-row-1-title"
      assert attr_of(html, "#t-row-1-expand", "phx-click") == "expand"
      assert attr_of(html, "#t-row-1-expand", "phx-value-id") == "1"
      assert attr_of(html, "#t-row-1-expand", "phx-target") == "#h"
    end

    test "raises without on_expand or a query, and for a stream" do
      assert_raise ArgumentError, ~r/on_expand/, fn -> detailed(on_expand: nil) end
      assert_raise ArgumentError, ~r/on_expand/, fn -> detailed(query: nil) end
      stream = Phoenix.LiveView.LiveStream.new(:rows, make_ref(), @rows, [])
      assert_raise ArgumentError, ~r/stream/, fn -> detailed(rows: stream) end
    end

    test "its button in English and in Kiswahili" do
      for {locale, text} <- [{"en", "Details"}, {"sw", "Maelezo"}] do
        html = with_locale(locale, fn -> detailed([]) end)
        assert attr_of(html, "#t-row-1-expand", "aria-label") == text
      end
    end
  end

  describe "looks" do
    test "a foot on a column makes a last row, only while the rows show" do
      render = fn assigns ->
        rendered_to_string(~H"""
        <.data_table id="t" label="People" rows={@rows}>
          <:col :let={r} label="Name" foot="Total">{r.name}</:col>
          <:col :let={r} label="Note">{r.id}</:col>
          <:col :let={r} label="Count" align="end" foot={24}>{r.n}</:col>
        </.data_table>
        """)
      end

      html = render.(%{rows: @rows})
      assert html |> doc() |> LazyHTML.query("tfoot td") |> Enum.count() == 3
      assert text(html, "tfoot") =~ "Total"
      assert text(html, "tfoot") =~ "24"
      refute render.(%{rows: []}) =~ "<tfoot"
      refute table([]) =~ "<tfoot"
    end

    test "frame, small, striped, cell lines and a heading that stays" do
      html =
        table(
          extra: %{
            variant: "frame",
            size: "sm",
            striped: true,
            lines: "cells",
            scroll_class: "max-h-40"
          }
        )

      assert "sm:bg-muted/50" in classes(html, "#t")
      assert "max-h-40" in classes(html, "[data-slot=table-container]")
      assert "max-sm:max-h-none" in classes(html, "[data-slot=table-container]")
      for c <- ~w(sm:h-8 sm:sticky sm:top-0 sm:bg-card), do: assert(c in classes(html, "th"))
      for c <- ~w(sm:py-1 sm:not-last:border-e), do: assert(c in classes(html, "tbody td"))
      assert attr_of(html, "tbody", "class") =~ "nth-child(even_of"

      plain = table([])
      refute "sm:sticky" in classes(plain, "th")
      refute "sm:py-1" in classes(plain, "tbody td")
      refute attr_of(plain, "tbody", "class") =~ "nth-child"
      assert "sm:border-0" in classes(table(extra: %{lines: "none"}), "tbody tr")
    end

    test "a pinned column stays with a fill of its own; the toolbar stands above" do
      assigns = %{rows: @rows}

      html =
        rendered_to_string(~H"""
        <.data_table id="t" label="People" rows={@rows}>
          <:toolbar><b id="tools">Tools</b></:toolbar>
          <:col :let={r} label="Name" pinned>{r.name}</:col>
          <:col :let={r} label="Count">{r.n}</:col>
        </.data_table>
        """)

      for c <- ~w(sm:sticky sm:start-0 sm:bg-background) do
        assert c in classes(html, "#t-row-1-title")
        assert c in classes(html, "th")
      end

      assert text(html, "[data-slot=data-table-toolbar]") =~ "Tools"
      refute table([]) =~ "data-table-toolbar"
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

  describe "groups" do
    @shops [
      %{id: 1, name: "Baraka", area: "south", n: 3},
      %{id: 2, name: "Amina", area: "north", n: 20},
      %{id: 3, name: "Chausiku", area: "south", n: 1},
      %{id: 4, name: "Daudi", area: nil, n: 5}
    ]

    defp grouped(opts \\ []) do
      assigns =
        Map.merge(
          %{rows: @shops, query: TableQuery.new(), extra: %{on_group: "group"}},
          Map.new(opts)
        )

      rendered_to_string(~H"""
      <.data_table id="t" label="Shops" rows={@rows} query={@query} group_by={:area} {@extra}>
        <:group :let={g}>Area {g.key || "none"}</:group>
        <:col :let={r} label="Name" sort_key="name">{r.name}</:col>
        <:col :let={r} label="Count" sort_key="n" subtotal={&Enum.sum(Enum.map(&1, fn r -> r.n end))}>
          {r.n}
        </:col>
      </.data_table>
      """)
    end

    test "each group is a body with a row heading, a count and a subtotal" do
      html = with_locale("en", fn -> grouped() end)

      assert all(html, "tbody", "id") == [
               "t-group-south",
               "t-group-north",
               "t-group-#{:erlang.phash2("")}"
             ]

      assert all(html, "#t-group-south > tr", "id") == [
               "t-group-south-head",
               "t-row-1",
               "t-row-3"
             ]

      assert attr_of(html, "#t-group-south th", "scope") == "rowgroup"
      assert attr_of(html, "#t-group-south th", "role") == "rowheader"
      assert text(html, "#t-group-south-title") =~ "Area south"
      assert text(html, "#t-group-south th") =~ "2 rows"
      assert text(html, "#t-group-south-head td") =~ "4"
      assert with_locale("sw", fn -> grouped() end) |> text("#t-group-south th") =~ "Safu 2"
    end

    test "a row stands under the name of its group, past the button" do
      html = grouped()
      assert "sm:first:ps-10" in classes(html, "#t-row-1 td")
      # without the button the name starts where the row does
      refute "sm:first:ps-10" in classes(grouped(extra: %{}), "#t-row-1 td")
    end

    test "the rows sort inside their group, and the groups keep their order" do
      html = grouped(query: TableQuery.new(sort_by: "name"))
      assert row_ids(html) |> Enum.filter(&(&1 =~ "row")) == ~w(t-row-1 t-row-3 t-row-2 t-row-4)
      html = grouped(query: TableQuery.new(sort_by: "n"))
      assert row_ids(html) |> Enum.filter(&(&1 =~ "row")) == ~w(t-row-3 t-row-1 t-row-2 t-row-4)
    end

    test "a closed group keeps its row and its sum, and its button says so" do
      closed = TableQuery.toggle_group(TableQuery.new(), %{"group" => "south"})
      html = grouped(query: closed)
      assert attr_of(html, "#t-group-south-toggle", "aria-expanded") == "false"
      assert attr_of(html, "#t-group-north-toggle", "aria-expanded") == "true"
      assert attr_of(html, "#t-group-south-toggle", "phx-value-group") == "south"
      assert all(html, "#t-group-south > tr", "id") == ["t-group-south-head"]
      assert text(html, "#t-group-south-head td") =~ "4"
      assert attr_of(html, "#t-open-all", "phx-value-all") == "open"
      assert attr_of(grouped(), "#t-open-all", "phx-value-all") == "closed"

      # only the rows that were just opened come in
      open = TableQuery.toggle_group(closed, %{"group" => "south"})
      html = grouped(query: open)
      assert "animate-enter" in classes(html, "#t-row-1")
      refute "animate-enter" in classes(html, "#t-row-2")
    end

    test "a page counts rows, and a group that goes on has its row on the next page too" do
      html = grouped(query: TableQuery.new(page_size: 1, page: 2))
      assert all(html, "tbody > tr", "id") == ["t-group-south-head", "t-row-3"]
      assert text(html, "#t-group-south-head td") =~ "4"
    end

    test "the box of a group chooses its rows, also when it is closed" do
      query = TableQuery.new(selected: [1])
      html = grouped(query: query, extra: %{on_group: "g", on_select: "s"})
      assert attr_of(html, "#t-group-south-select", "phx-value-ids") == ~s(["1","3"])
      assert attr_of(html, "#t-group-south-select", "data-indeterminate") == "true"
      assert attr_of(html, "#t-group-north-select", "data-indeterminate") == nil
    end

    test "a page of a database list has no false count or sum" do
      assert_raise ArgumentError, ~r/subtotal/, fn -> grouped(extra: %{total: 90}) end
      assigns = %{rows: @shops, query: TableQuery.new()}

      html =
        rendered_to_string(~H"""
        <.data_table id="t" label="Shops" rows={@rows} query={@query} total={90} group_by={:area}>
          <:col :let={r} label="Name">{r.name}</:col>
          <:col :let={r} label="Count" subtotal={fn _rows, area -> "sum of #{area}" end}>{r.n}</:col>
        </.data_table>
        """)

      assert text(html, "#t-group-south-head td") =~ "sum of south"
      refute text(html, "#t-group-south-head") =~ ~r/\d/
      # without `on_group` there is nothing to press
      refute html =~ ~s(aria-expanded=)
    end
  end

  describe "rows under rows" do
    @tasks [
      %{
        id: "a",
        name: "Build",
        sub: [
          %{id: "b", name: "Walls", sub: [%{id: "c", name: "Bricks", sub: []}]},
          %{id: "d", name: "Roof", sub: []}
        ]
      },
      %{id: "e", name: "Open", sub: []}
    ]

    defp tree(query, extra \\ %{on_branch: "branch", on_select: "select"}) do
      assigns = %{rows: @tasks, query: query, extra: extra}

      rendered_to_string(~H"""
      <.data_table id="t" label="Plan" rows={@rows} query={@query} children={:sub} {@extra}>
        <:col :let={r} label="Task" sort_key="name">{r.name}</:col>
      </.data_table>
      """)
    end

    test "a branch shows its rows when it is open, with their level" do
      assert row_ids(tree(TableQuery.new())) == ~w(t-row-a t-row-e)
      html = with_locale("en", fn -> tree(TableQuery.new(branches: ["a", "b"])) end)
      assert row_ids(html) == ~w(t-row-a t-row-b t-row-c t-row-d t-row-e)
      assert attr_of(html, "#t-row-a-branch", "aria-expanded") == "true"
      assert attr_of(html, "#t-row-c-branch", "aria-expanded") == nil
      assert attr_of(html, "#t-row-c", "style") == "--depth:2"
      assert text(html, "#t-row-c td:last-child") =~ "Level 3"
      # the name of the row is only its name
      assert text(html, "#t-row-c-title") |> String.trim() == "Bricks"
      assert length(all(html, "#t-row-c [data-slot=data-table-guide]", "style")) == 2
      assert html =~ "Level 2"
      assert with_locale("sw", fn -> tree(TableQuery.new(branches: ["a"])) end) =~ "Ngazi ya 2"
    end

    test "sorting orders each level by itself" do
      query = TableQuery.new(branches: ["a"], sort_by: "name", sort_dir: "desc")
      assert row_ids(tree(query)) == ~w(t-row-e t-row-a t-row-b t-row-d)
    end

    test "a parent chooses the ends of its branch, and is mixed with some of them" do
      html = tree(TableQuery.new(selected: ["c"], branches: ["a"]))
      assert attr_of(html, "#t-row-a-select", "phx-value-ids") == ~s(["c","d"])
      assert attr_of(html, "#t-row-a-select", "data-indeterminate") == "true"
      assert attr_of(html, "#t-row-b", "data-state") == "selected"
      assert attr_of(html, "#t-row-d-select", "phx-value-id") == "d"
      assert attr_of(html, "#t-select-all", "phx-value-ids") == ~s(["c","d","e"])

      all = tree(TableQuery.select(TableQuery.new(), %{"ids" => ["c", "d"]}))
      assert attr_of(all, "#t-row-a", "data-state") == "selected"
      assert with_locale("en", fn -> text(all, "#t-status") end) =~ "2"
    end

    test "without on_branch every row shows and there is no button" do
      html = tree(nil, %{})
      assert row_ids(html) == ~w(t-row-a t-row-b t-row-c t-row-d t-row-e)
      refute html =~ ~s(aria-expanded=)
    end
  end

  test "a pinned row is on every page, above or below, and says so" do
    query = TableQuery.new(page_size: 1, page: 2, pins: %{3 => "bottom"})
    assigns = %{rows: @rows ++ [%{id: 4, name: "Daudi", n: 9}], query: query}

    html =
      with_locale("en", fn ->
        rendered_to_string(~H"""
        <.data_table
          id="t"
          label="People"
          rows={@rows}
          query={@query}
          row_pinned={&if(&1.id == 1, do: :top)}
          scroll_class="max-h-96"
        >
          <:col :let={r} label="Name">{r.name}</:col>
        </.data_table>
        """)
      end)

    assert all(html, "tbody", "id") == ["t-pinned-top", "t-rows", "t-pinned-bottom"]
    assert row_ids(html) == ~w(t-row-1 t-row-4 t-row-3)
    assert text(html, "#t-pinned-top") =~ "Pinned"
    assert "sm:sticky" in classes(html, "#t-pinned-top")
    assert text(html, "#t-range") =~ "2–2 of 2"
    assert text(html, "#t-range") =~ "· 2 pinned"
    assert html |> doc() |> LazyHTML.query("[data-slot=data-table-pin]") |> Enum.count() == 2
    assert text(html, "#t-rows") =~ "Daudi"
  end

  describe "the view" do
    defp viewed(query, extra \\ %{on_view: "view"}) do
      assigns = %{rows: @rows, query: query, extra: extra}

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} query={@query} {@extra}>
        <:col :let={r} label="Name" key="name" always>{r.name}</:col>
        <:col :let={r} label="Count" sort_key="n">{r.n}</:col>
        <:col :let={r} label="Note">note {r.id}</:col>
      </.data_table>
      """)
    end

    test "columns hide and change place, and each button sends the whole order" do
      html = with_locale("en", fn -> viewed(TableQuery.new(columns: "n,name,-3")) end)
      heads = html |> doc() |> LazyHTML.query("th") |> LazyHTML.text()
      assert heads =~ ~r/Count.*Name/s
      refute heads =~ "Note"
      assert attr_of(html, "#t-view-show-3", "phx-value-columns") == "n,name,3"
      assert attr_of(html, "#t-view-chevron-down-n", "phx-value-columns") == "name,n,-3"
      assert attr_of(html, "#t-view-chevron-up-n", "phx-click") == nil
      assert attr_of(html, "#t-view-chevron-up-n", "aria-disabled") == "true"
      assert attr_of(html, "#t-view-show-name", "disabled") == ""
      assert attr_of(html, "#t-view-chevron-down-n", "aria-label") == "Move Count later"
      assert with_locale("sw", fn -> viewed(TableQuery.new()) end) =~ "Sogeza Count nyuma"
    end

    test "a hidden column that is always there shows, and never all go" do
      html = viewed(TableQuery.new(columns: "-name,-n,-3"))
      assert length(all(html, "th", "scope")) == 1
      html = viewed(TableQuery.new(columns: "-name,n,-3"))
      assert length(all(html, "th", "scope")) == 2
    end

    test "the person's look comes before the table's" do
      query = TableQuery.new(size: "sm", lines: "none", striped: false)
      html = viewed(query, %{on_view: "view", striped: true})
      assert attr_of(html, "#t-view-size-sm", "aria-pressed") == "true"
      assert "sm:h-8" in classes(html, "th")
      assert "sm:border-0" in classes(html, "#t-row-1")
      refute html =~ "nth-child(even"
      assert attr_of(html, "#t-view-striped", "phx-value-striped") == "true"
    end
  end

  test "the filter row filters what it was given, stays when nothing matches, and has names" do
    render = fn query ->
      assigns = %{rows: @rows, query: query}

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} query={@query} on_filter="filter" on_select="s">
        <:col :let={r} label="Name" key="name" filter="text">{r.name}</:col>
        <:col :let={r} label="Count" key="count" field={:n} filter={[{"Three", 3}, {"One", 1}]}>
          {r.n}
        </:col>
        <:filters>
          <p id="mine">Mine</p>
        </:filters>
      </.data_table>
      """)
    end

    html = with_locale("en", fn -> render.(TableQuery.new()) end)
    assert attr_of(html, "form#t-filter", "phx-change") == "filter"
    assert attr_of(html, "#t-filter-name", "form") == "t-filter"
    assert attr_of(html, "#t-filter-name", "name") == "filter[name][has]"
    assert attr_of(html, "#t-filter-count", "name") == "filter[count][is]"
    assert attr_of(html, "#t-filter-name", "aria-label") == "Filter Name"
    assert text(html, "[data-slot=data-table-filters]") =~ "Mine"
    assert with_locale("sw", fn -> render.(TableQuery.new()) end) =~ "Chuja Name"

    query =
      TableQuery.new(selected: [1, 2])
      |> TableQuery.filter(%{"filter" => %{"count" => %{"is" => "3"}}})

    html = render.(query)
    assert row_ids(html) == ["t-row-1"]
    assert attr_of(html, "#t-filter-count option[selected]", "value") == "3"
    # a chosen row that the filter hides is not counted
    assert with_locale("en", fn -> text(html, "#t-status") end) =~ "1"

    none = render.(TableQuery.filter(query, %{"filter" => %{"name" => %{"has" => "zz"}}}))
    assert attr_of(none, "#t-filter-name", "value") == "zz"
    refute "max-sm:hidden" in classes(none, "thead")
  end

  describe "editing" do
    defp edited(query, extra \\ %{}) do
      assigns = %{
        rows: [%{id: 7, name: "Rice", stock: 3, open: true, kind: "a"}],
        query: query,
        extra:
          Map.merge(
            %{on_edit: "edit", on_save: "save", on_discard: "discard", target: "#host"},
            extra
          )
      }

      rendered_to_string(~H"""
      <.data_table id="t" label="Stock" rows={@rows} query={@query} {@extra}>
        <:col :let={r} label="Item" key="name">{r.name}</:col>
        <:col :let={r} label="Stock" key="stock" editable="number">{r.stock} kg</:col>
        <:col :let={r} label="Kind" key="kind" editable="select" options={~w(a b)}>{r.kind}</:col>
        <:col label="Open" key="open" editable="switch"></:col>
      </.data_table>
      """)
    end

    defp draft(query, column, answer),
      do:
        TableQuery.edit(query, %{"id" => "7", "column" => column, "value" => "9"}, fn _, _, _ ->
          answer
        end)

    test "an editable cell is a button with its field, named by the column and the row" do
      html = edited(TableQuery.new())
      assert attr_of(html, "#t", "phx-hook") =~ "DataTable"

      assert [["push", %{"event" => "edit", "target" => "#host"}]] =
               html |> attr_of("#t", "data-edit") |> Jason.decode!()

      assert attr_of(html, "#t-row-7-stock-open", "aria-labelledby") ==
               "t-col-stock t-row-7-title t-row-7-stock-open"

      assert text(html, "#t-col-stock") =~ "Stock"
      assert attr_of(html, "#t-row-7-stock-input", "value") == "3"
      assert attr_of(html, "#t-row-7-stock-input", "tabindex") == "-1"
      assert attr_of(html, "#t-row-7-stock", "data-was") == "3"
      assert attr_of(html, "#t-row-7-kind-input option[selected]", "value") == "a"
      assert attr_of(html, "#t-row-7-open-input", "phx-value-column") == "open"
      assert attr_of(html, "#t-row-7-open-input", "checked") == ""
      refute html =~ "t-unsaved"
    end

    test "a draft shows in the cell, marks its row and opens the bar" do
      html = with_locale("en", fn -> edited(draft(TableQuery.new(), "stock", {:ok, 9})) end)
      assert text(html, "#t-row-7-stock-open") =~ "9 kg"
      assert text(html, "#t-row-7-stock-open") =~ "Not saved"
      assert attr_of(html, "#t-row-7-stock", "data-was") == "3"
      assert attr_of(html, "#t-row-7", "data-unsaved") == ""
      assert text(html, "#t-unsaved") =~ "1 row not saved"
      assert attr_of(html, "#t-save", "phx-click") == "save"
      assert attr_of(html, "#t-discard", "phx-click") == "discard"
      sw = with_locale("sw", fn -> edited(draft(TableQuery.new(), "stock", {:ok, 9})) end)
      assert text(sw, "#t-unsaved") =~ "Safu 1 haijahifadhiwa"
    end

    test "a refused value stays in the field with its message, and Save waits" do
      query = draft(TableQuery.new(), "stock", {:error, "Too many"})
      html = edited(query)
      assert attr_of(html, "#t-row-7-stock-input", "value") == "9"
      assert attr_of(html, "#t-row-7-stock-input", "aria-invalid") == "true"
      assert attr_of(html, "#t-row-7-stock-message", "role") == "alert"
      assert attr_of(html, "#t-row-7-stock-input", "tabindex") == "0"
      assert attr_of(html, "#t-row-7-stock-input", "aria-describedby") == "t-row-7-stock-message"
      assert text(html, "#t-row-7-stock-message") =~ "Too many"
      assert attr_of(html, "#t-save", "phx-click") == nil
      assert attr_of(html, "#t-save", "aria-disabled") == "true"
    end

    test "raises without on_edit or a key" do
      assigns = %{query: TableQuery.new()}

      assert_raise ArgumentError, ~r/needs `on_edit`/, fn ->
        rendered_to_string(~H"""
        <.data_table id="t" label="x" rows={[]} query={@query}>
          <:col label="a" key="a" editable="text"></:col>
        </.data_table>
        """)
      end

      assert_raise ArgumentError, ~r/needs a `key`/, fn ->
        rendered_to_string(~H"""
        <.data_table id="t" label="x" rows={[]} query={@query} on_edit="e">
          <:col label="a" editable="text"></:col>
        </.data_table>
        """)
      end

      assert_raise ArgumentError, ~r/need a `query`/, fn -> edited(nil) end
    end
  end

  test "the row for more: ready, loading, the end and an error, in both languages" do
    render = fn more ->
      assigns = %{more: more, rows: @rows}

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} more={@more} on_more="more">
        <:col :let={r} label="Name">{r.name}</:col>
      </.data_table>
      """)
    end

    ready = with_locale("en", fn -> render.("ready") end)
    assert attr_of(ready, "#t-more", "phx-click") == "more"
    assert attr_of(ready, "#t-more", "data-more") == "ready"
    assert text(ready, "#t-more-status") |> String.trim() == ""

    loading = with_locale("en", fn -> render.("loading") end)
    assert text(loading, "#t-more-status") =~ "Loading more rows"
    refute loading =~ "data-more"

    assert text(with_locale("sw", fn -> render.("end") end), "#t-more-status") =~
             "Hakuna safu zaidi"

    assert attr_of(with_locale("en", fn -> render.("error") end), "#t-more", "data-more") ==
             "error"

    refute render.(nil) =~ "t-more"
  end

  test "a column takes a width, and its edge is a separator with keys" do
    assigns = %{rows: @rows, query: TableQuery.new(widths: %{"n" => 90})}

    html =
      with_locale("en", fn ->
        rendered_to_string(~H"""
        <.data_table id="t" label="People" rows={@rows} query={@query} resizable on_view="view">
          <:col :let={r} label="Name" key="name" width={200}>{r.name}</:col>
          <:col :let={r} label="Count" key="n">{r.n}</:col>
          <:col :let={r} label="Id" key="id">{r.id}</:col>
        </.data_table>
        """)
      end)

    assert html |> attr_of("#t", "data-widths") |> Jason.decode!() == %{"n" => 90, "name" => 200}
    assert attr_of(html, "th[data-col=n]", "style") == "--w:90px"
    assert attr_of(html, "#t-width-name", "role") == "separator"
    assert attr_of(html, "#t-width-name", "aria-label") == "Width of Name"
    assert attr_of(html, "#t-width-name", "aria-valuenow") == "200"
    # the last column takes what is left
    assert attr_of(html, "#t-width-id", "role") == nil
  end

  test "without the new options there is no hook, and a stream raises for them" do
    refute table([]) =~ "phx-hook"
    assigns = %{rows: stream(@rows), query: TableQuery.new()}

    for extra <- [%{group_by: :id}, %{children: :id}, %{on_view: "v"}] do
      assigns = Map.put(assigns, :extra, extra)

      assert_raise ArgumentError, ~r/stream/, fn ->
        rendered_to_string(~H"""
        <.data_table id="t" label="x" rows={@rows} query={@query} total={1} {@extra}>
          <:col label="a"></:col>
        </.data_table>
        """)
      end
    end
  end

  describe "a long list" do
    defp long(opts \\ []) do
      assigns =
        Map.merge(
          %{
            rows: for(n <- 1..10_000, do: %{id: n, name: "Row #{n}"}),
            query: TableQuery.new(window: 20),
            extra: %{}
          },
          Map.new(opts)
        )
        |> Map.update!(:extra, &Map.merge(%{scroll_class: "h-96", on_window: "window"}, &1))

      rendered_to_string(~H"""
      <.data_table
        id="t"
        label="Rows"
        rows={@rows}
        query={@query}
        on_select="select"
        {@extra}
      >
        <:col :let={r} label="Name" sort_key="name">{r.name}</:col>
      </.data_table>
      """)
    end

    test "has only the rows of the window, between the room of the others" do
      query = TableQuery.window(TableQuery.new(window: 20), %{"first" => 500, "count" => 20})
      html = long(query: query)
      rows = all(html, "#t-rows > tr", "data-key")
      assert {length(rows), hd(rows), List.last(rows)} == {20, "501", "520"}

      assert attr_of(html, "[data-space=before] div", "style") ==
               "height:calc(500 * var(--row-h))"

      assert attr_of(html, "[data-space=after] div", "style") ==
               "height:calc(9480 * var(--row-h))"

      assert attr_of(html, "[data-space=before]", "aria-hidden") == "true"
      assert attr_of(html, "#t-rows", "data-base") == "500"
      assert all(html, "#t-next", "id") == []
    end

    test "says the number of each row and of them all" do
      query = TableQuery.window(TableQuery.new(window: 20), %{"first" => 500, "count" => 20})
      html = long(query: query)
      assert attr_of(html, "table", "aria-rowcount") == "10001"
      assert attr_of(html, "thead tr", "aria-rowindex") == "1"
      assert hd(all(html, "#t-rows > tr", "aria-rowindex")) == "502"

      # the fields of the filters are a row, and a pinned row stands before the others
      query = TableQuery.pin(query, %{"id" => "7", "to" => "top"})
      html = long(query: query, extra: %{on_filter: "filter"})
      assert attr_of(html, "table", "aria-rowcount") == "10002"
      assert attr_of(html, "#t-row-7", "aria-rowindex") == "3"
      assert hd(all(html, "#t-rows > tr", "aria-rowindex")) == "504"
      assert hd(all(html, "#t-rows > tr", "data-key")) == "502"
    end

    test "sorts all the rows before it cuts them" do
      query = TableQuery.new(window: 10, sort_by: "name", sort_dir: "desc")
      assert hd(all(long(query: query), "#t-rows > tr", "data-key")) == "9999"
    end

    test "the box in the header is for the whole list, in both languages" do
      html = long(query: TableQuery.new(window: 20, selected: [3]))
      assert attr_of(html, "#t-select-all", "phx-value-all") == "true"
      assert all(html, "#t-select-all", "phx-value-ids") == []
      assert attr_of(html, "#t-select-all", "data-indeterminate") == "true"
      assert attr_of(html, "#t-select-all", "aria-label") == "Select all rows"
      sw = with_locale("sw", fn -> long() end)
      assert attr_of(sw, "#t-select-all", "aria-label") == "Chagua safu zote"
      assert text(sw, "#t-seen") =~ "Inaonyesha 1–20 kati ya 10000"
    end

    test "raises for what it cannot do, and for half of its options" do
      for {opts, message} <- [
            {[extra: %{scroll_class: nil}], ~r/scroll_class/},
            {[query: TableQuery.new()], ~r/:window/},
            {[extra: %{on_window: nil}], ~r/needs `on_window`/},
            {[extra: %{group_by: :name}], ~r/one height/},
            {[extra: %{children: :kids}], ~r/one height/}
          ] do
        assert_raise ArgumentError, message, fn -> long(opts) end
      end
    end
  end

  describe "another order" do
    defp order(opts \\ []) do
      assigns =
        Map.merge(
          %{rows: @rows, query: TableQuery.new(), extra: %{on_order: "order"}},
          Map.new(opts)
        )
        |> Map.update!(:extra, &Map.put_new(&1, :on_view, "view"))

      rendered_to_string(~H"""
      <.data_table id="t" label="People" rows={@rows} query={@query} {@extra}>
        <:col :let={r} label="Name" sort_key="name" pinned>{r.name}</:col>
        <:col :let={r} label="Count" key="n">{r.n}</:col>
        <:col label="Note" key="-note">x</:col>
      </.data_table>
      """)
    end

    test "each row has a grip with its name, and none while a column is sorted" do
      html = order()
      assert all(html, "[data-move=row]", "id") == for(n <- 1..3, do: "t-row-#{n}-move")
      assert attr_of(html, "#t-row-1-move", "aria-labelledby") == "t-row-1-move t-row-1-title"
      assert attr_of(html, "#t-row-1-move", "aria-label") == "Move"
      assert attr_of(html, "#t-row-1-move", "aria-describedby") == "t-move-help"
      assert all(html, "[data-move=row][disabled]", "id") == []
      assert length(all(html, "thead th", "role")) == length(all(html, "#t-row-1 td", "role"))

      sorted = order(query: TableQuery.new(sort_by: "name"))
      assert length(all(sorted, "[data-move=row][disabled]", "id")) == 3
      sw = with_locale("sw", fn -> order() end)
      assert attr_of(sw, "#t-row-1-move", "aria-label") == "Hamisha"
    end

    test "a page knows where its rows stand in the whole list" do
      html = order(query: TableQuery.new(page_size: 2, page: 2))
      assert attr_of(html, "#t-rows", "data-base") == "2"
      assert attr_of(html, "#t-rows", "data-total") == "3"
    end

    test "a heading has a grip, but not a pinned one, and all columns are in one text" do
      query = TableQuery.view(TableQuery.new(), %{"columns" => "name,%2Dnote,-n"})
      html = order(query: query, extra: %{columns_movable: true})
      assert all(html, "[data-move=column]", "aria-label") == ["Move Note"]
      assert all(html, "th", "data-move-key") == ["%2Dnote"]
      # as the "Table view" button writes it
      assert attr_of(html, "#t", "data-columns") == "name,%2Dnote,-n"
      assert attr_of(html, "#t", "data-view") =~ ~s("event":"view")
    end

    test "raises without on_view, and for a stream" do
      assert_raise ArgumentError, ~r/needs `on_view`/, fn ->
        order(extra: %{columns_movable: true, on_view: nil})
      end

      assert_raise ArgumentError, ~r/no `on_order`/, fn ->
        order(rows: stream(@rows), query: nil, extra: %{on_order: "o", on_view: nil})
      end
    end

    test "without the new options nothing of them is in the page" do
      html = order(extra: %{})

      for part <- ~w(data-move data-key data-parent aria-row data-base t-rows t-move data-columns),
          do: refute(html =~ part, part)
    end
  end

  describe "on_export" do
    defp exported(opts \\ []) do
      extra =
        Map.merge(%{on_export: "export", on_select: "select", target: "#host"}, Map.new(opts))

      table(
        query: TableQuery.new(page_size: 2, selected: opts[:chosen] || []),
        extra: Map.delete(extra, :chosen)
      )
    end

    test "offers both files for every row, and says how many there are" do
      html = exported()
      assert text(html, "#t-export-all") =~ ~r/All rows\s+3/
      assert attr_of(html, "#t-export-all-xlsx", "phx-click") == "export"
      assert attr_of(html, "#t-export-all-xlsx", "phx-target") == "#host"
      assert attr_of(html, "#t-export-all-xlsx", "phx-value-table") == "t"
      assert attr_of(html, "#t-export-all-csv", "phx-value-format") == "csv"
      assert attr_of(html, "#t-export-all-csv", "phx-value-rows") == "all"
      refute html =~ "t-export-selected"
    end

    test "offers the chosen rows while there are some" do
      html = exported(chosen: [1, 3])
      assert text(html, "#t-export-selected") =~ ~r/Selected rows\s+2/
      assert attr_of(html, "#t-export-selected-csv", "phx-value-rows") == "selected"
    end

    test "offers only the kinds that are named, and nothing without the event" do
      html = exported(export_formats: ["csv"])
      assert html =~ "t-export-all-csv"
      refute html =~ "t-export-all-xlsx"
      refute table([]) =~ "t-export"
    end

    test "speaks Kiswahili" do
      html = Gettext.with_locale(MojaUI.Host.Gettext, "sw", fn -> exported() end)
      assert text(html, "#t-export-button") =~ "Hamisha nje"
    end
  end
end
