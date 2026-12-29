defmodule MojaUI.TableQueryTest do
  use ExUnit.Case, async: true

  alias MojaUI.TableQuery

  defp ids(query, rows, value \\ nil) do
    {rows, _info} = TableQuery.page(query, rows, value)
    Enum.map(rows, & &1.id)
  end

  test "sort/2 starts ascending, flips, and goes back to page 1" do
    query = TableQuery.new(page: 3) |> TableQuery.sort(%{"key" => "name"})
    assert %{sort_by: "name", sort_dir: "asc", page: 1} = query
    query = query |> TableQuery.paginate(2) |> TableQuery.sort("name")
    assert %{sort_dir: "desc", page: 1} = query
    assert %{sort_dir: "asc"} = TableQuery.sort(query, "name")
    assert %{sort_by: "age", sort_dir: "asc"} = TableQuery.sort(query, "age")
  end

  test "a key outside sort_keys is ignored, from an event and from the URL" do
    query = TableQuery.new(sort_keys: ["name"])
    assert TableQuery.sort(query, "password") == query
    assert TableQuery.put_params(query, %{"sort" => "password"}) == query
    assert TableQuery.sort(query, %{"key" => ["name"]}) == query
  end

  test "paginate/2 ignores what is not a positive number" do
    query = TableQuery.new(page: 2)
    assert TableQuery.paginate(query, %{"page" => "4"}).page == 4

    for bad <- ["0", "-1", "x", "2x", nil, %{}],
        do: assert(TableQuery.paginate(query, bad).page == 2)
  end

  test "select/2 switches a row, a page of rows and clears" do
    query = TableQuery.new(selected: [9]) |> TableQuery.select(%{"id" => "1"})
    assert TableQuery.selected(query) == ["1", "9"]
    assert TableQuery.selected?(query, 1)

    all = TableQuery.select(query, %{"ids" => ~s(["1","2"])})
    assert TableQuery.selected(all) == ["1", "2", "9"]
    assert all |> TableQuery.select(%{"ids" => ["1", "2"]}) |> TableQuery.selected() == ["9"]
    assert all |> TableQuery.select(%{"none" => "true"}) |> TableQuery.selected() == []

    for bad <- ["{", "3", ~s([{"a":1}])],
        do: assert(TableQuery.select(query, %{"ids" => bad}) == query)
  end

  test "expand/2 opens and closes the detail of a row, apart from the selection" do
    query = TableQuery.new(expanded: [1], selected: [2])
    assert TableQuery.expanded?(query, "1")
    refute TableQuery.expanded?(query, 2)

    both = TableQuery.expand(query, %{"id" => "2"})
    assert TableQuery.expanded?(both, 1) and TableQuery.expanded?(both, 2)
    refute both |> TableQuery.expand(%{"id" => 1}) |> TableQuery.expanded?(1)
    assert TableQuery.selected(both) == ["2"]
    assert TableQuery.expand(query, %{"id" => %{}}) == query
    assert TableQuery.expand(query, %{}) == query
  end

  test "keep/2 drops the keys of rows that are gone" do
    query = TableQuery.new(selected: [1, 2, 99])
    kept = TableQuery.keep(query, [1, "2", 3])
    assert TableQuery.selected(kept) == ["1", "2"]
    assert TableQuery.selected(TableQuery.keep(query, [])) == []
    assert TableQuery.selected(query) == ["1", "2", "99"]
  end

  test "the sort and the page go through the URL and keep the selection" do
    query = TableQuery.new(selected: [1])
    assert TableQuery.to_params(query) == %{}

    changed = query |> TableQuery.sort("n") |> TableQuery.sort("n") |> TableQuery.paginate(3)
    params = TableQuery.to_params(changed)
    assert params == %{"sort" => "n", "dir" => "desc", "page" => "3"}
    assert TableQuery.put_params(query, params) == changed
    assert TableQuery.put_params(changed, %{}).page == 1
  end

  test "without a sort in the URL, put_params/2 goes back to the sort of new/1" do
    # Back, from ?sort=n to the first URL
    query = TableQuery.new(sort_by: "name", sort_dir: "desc", selected: [1])
    assert query |> TableQuery.sort("n") |> TableQuery.put_params(%{}) == query
  end

  test "page_info/2 clamps the page and counts the rows" do
    query = TableQuery.new(page: 9, page_size: 10)

    assert TableQuery.page_info(query, 42) ==
             %{page: 5, page_count: 5, page_size: 10, offset: 40, first: 41, last: 42, total: 42}

    assert %{page: 1, page_count: 1, first: 0, last: 0} = TableQuery.page_info(query, 0)
    assert %{page_count: 1, last: 42} = TableQuery.page_info(TableQuery.new(), 42)
  end

  test "page/3 sorts text without case, numbers, dates and blanks, and keeps ties in order" do
    rows = [
      %{id: 1, name: "bob", on: ~D[2026-02-01], n: 10},
      %{id: 2, name: "Amy", on: ~D[2025-12-31], n: 9},
      %{id: 3, name: nil, on: ~D[2026-01-15], n: 10}
    ]

    by = &TableQuery.new(sort_by: &1, sort_dir: &2)
    assert ids(by.("name", "asc"), rows) == [2, 1, 3]
    assert ids(by.("name", "desc"), rows) == [1, 2, 3]
    # plain term order compares the day before the year
    assert ids(by.("on", "asc"), rows) == [2, 3, 1]
    assert ids(by.("n", "asc"), rows) == [2, 1, 3]
    assert ids(by.("n", "desc"), rows) == [1, 3, 2]
    assert ids(by.("n", "asc"), rows, &(-&1.id)) == [3, 2, 1]
    assert ids(TableQuery.new(page: 2, page_size: 2), rows) == [3]

    assert [%{"n" => 1}, %{"n" => 2}] =
             elem(TableQuery.page(by.("n", "asc"), [%{"n" => 2}, %{"n" => 1}]), 0)
  end

  test "a group and a branch open and close, each from its own start" do
    query = TableQuery.new()
    assert TableQuery.group_open?(query, "north")
    refute TableQuery.branch_open?(query, 1)

    query = TableQuery.toggle_group(query, %{"group" => "north"})
    refute TableQuery.group_open?(query, "north")
    assert TableQuery.group_open?(query, "south")
    assert query.entered == nil

    query = TableQuery.toggle_group(query, %{"group" => "north"})
    assert TableQuery.group_open?(query, "north")
    assert query.entered == {:group, "north"}
    # the rows come in once: another page or sort is no opening
    assert TableQuery.paginate(query, 2).entered == nil
    assert TableQuery.sort(query, "name").entered == nil

    query = TableQuery.toggle_group(query, %{"all" => "closed"})
    refute TableQuery.group_open?(query, "south")

    query = TableQuery.new(branches: [1])
    assert TableQuery.branch_open?(query, "1")
    refute query |> TableQuery.toggle_branch(%{"id" => "1"}) |> TableQuery.branch_open?(1)
    assert query |> TableQuery.toggle_branch(%{"all" => "open"}) |> TableQuery.branch_open?(9)
    assert TableQuery.toggle_branch(query, %{"all" => "x"}) == query
    assert TableQuery.toggle_group(query, %{"group" => %{}}) == query
  end

  test "pin/2 keeps a row at the top or the bottom, or lets it go" do
    query = TableQuery.new(pins: %{1 => "top"})
    assert TableQuery.pinned(query, "1") == "top"
    query = TableQuery.pin(query, %{"id" => "2", "to" => "bottom"})
    assert TableQuery.pinned(query, 2) == "bottom"
    assert query |> TableQuery.pin(%{"id" => "2", "to" => "none"}) |> TableQuery.pinned(2) == nil
    assert TableQuery.pin(query, %{"id" => "2", "to" => "side"}) == query
  end

  test "filter/2 goes back to page 1, and matching/3 reads the rows" do
    rows = [
      %{name: "Amina", paid: true},
      %{name: "Baraka", paid: false},
      %{name: nil, paid: true}
    ]

    query = TableQuery.new(page: 3, filter_keys: ~w(name paid))

    query = TableQuery.filter(query, %{"filter" => %{"name" => %{"has" => " AM"}}})
    assert query.page == 1
    assert [%{name: "Amina"}] = TableQuery.matching(query, rows)

    query = TableQuery.filter(query, %{"filter" => %{"paid" => %{"is" => "false"}}})
    assert TableQuery.matching(query, rows) == []
    query = TableQuery.filter(query, %{"filter" => %{"name" => %{"has" => " "}}})
    assert [%{name: "Baraka"}] = TableQuery.matching(query, rows)
    assert [%{name: "Amina"}, _] = TableQuery.matching(query, rows, %{"paid" => &(!&1.paid)})

    # not a column to filter by, not a rule, not a text
    for bad <- [
          %{"x" => %{"has" => "a"}},
          %{"name" => %{"like" => "a"}},
          %{"name" => %{"is" => []}},
          "a"
        ] do
      assert TableQuery.filter(query, %{"filter" => bad}) == query
    end

    assert TableQuery.filter(query, %{"clear" => ""}).filters == %{}
  end

  test "view/2 takes columns, looks and widths, and ignores the rest" do
    query = TableQuery.new(size: "sm")
    assert TableQuery.arrange(query, ~w(a b)) == [{"a", true}, {"b", true}]

    query =
      TableQuery.view(query, %{"columns" => "c,-a,gone", "lines" => "cells", "striped" => "true"})

    assert TableQuery.arrange(query, ~w(a b c)) == [{"c", true}, {"a", false}, {"b", true}]
    assert {query.size, query.striped, query.lines} == {"sm", true, "cells"}

    assert TableQuery.view(query, %{"size" => "xl", "lines" => "x", "striped" => "x", "y" => "z"}) ==
             query

    assert TableQuery.view(query, %{"widths" => %{"a" => 9, "b" => 120.4, "c" => "x"}}).widths ==
             %{"a" => 40, "b" => 120}

    assert %{columns: nil, size: "sm", striped: nil} = TableQuery.view(query, %{"reset" => ""})

    # a key with a comma, or that starts with a dash, comes back whole
    odd = [{"-a", true}, {"b,c", false}]
    assert TableQuery.view(query, %{"columns" => TableQuery.columns_text(odd)}).columns == odd
  end

  test "the filters and the look go through the URL, and leave it with their defaults" do
    query = TableQuery.new(size: "sm", striped: true)
    assert TableQuery.to_params(query) == %{}

    changed =
      query
      |> TableQuery.view(%{"columns" => "b,-a", "size" => "default", "striped" => "false"})
      |> TableQuery.filter(%{"filter" => %{"a.b" => %{"has" => "x"}}})

    params = TableQuery.to_params(changed)

    assert params == %{
             "columns" => "b,-a",
             "size" => "default",
             "striped" => "false",
             "filter.has.a.b" => "x"
           }

    assert TableQuery.put_params(query, params) == changed
    assert TableQuery.put_params(changed, %{}) == query
    assert TableQuery.put_params(query, Map.put(params, "page", "2")).page == 2
  end

  describe "edit/3" do
    defp check(_id, "n", text) do
      case Integer.parse(text) do
        {n, ""} -> {:ok, n}
        _ -> {:error, "a number"}
      end
    end

    defp check(_id, "on", text), do: {:ok, text == "true"}
    defp check(_id, _column, _text), do: {:error, "no"}

    test "keeps a draft, a refused text with its message, and drops both" do
      edit = &TableQuery.edit(&1, &2, fn id, column, text -> check(id, column, text) end)
      query = edit.(TableQuery.new(), %{"id" => 1, "column" => "n", "value" => "5", "was" => "3"})
      assert TableQuery.changes(query) == %{"1" => %{"n" => 5}}
      assert TableQuery.valid?(query)

      bad = edit.(query, %{"id" => "1", "column" => "n", "value" => "five"})
      assert TableQuery.changes(bad) == %{}
      assert bad.refused == %{{"1", "n"} => {"five", "a number"}}
      refute TableQuery.valid?(bad)

      # typing the saved value again is no change
      assert edit.(bad, %{"id" => "1", "column" => "n", "value" => "3", "was" => "3"}) ==
               TableQuery.new()

      both =
        edit.(bad, %{
          "cells" => [
            %{"id" => "2", "column" => "n", "value" => "7"},
            %{"id" => "2", "column" => "on"}
          ]
        })

      assert TableQuery.changes(both) == %{"2" => %{"n" => 7, "on" => false}}
      assert TableQuery.discard(both, 1).refused == %{}
      assert TableQuery.discard(both, 2).drafts == %{}
      assert TableQuery.discard(both) == TableQuery.new()
      assert edit.(query, %{"id" => "1", "column" => "n", "value" => %{}}) == query
      assert edit.(query, %{"id" => %{}}) == query
    end

    test "refuse/4 turns a draft into a refused value" do
      query =
        TableQuery.edit(
          TableQuery.new(),
          %{"id" => "1", "column" => "n", "value" => "5"},
          &check/3
        )

      refused = TableQuery.refuse(query, 1, "n", "taken")
      assert refused.refused == %{{"1", "n"} => {"5", "taken"}}
      assert refused.drafts == %{}
      assert TableQuery.refuse(query, 2, "n", "taken") == query
    end
  end

  test "undo/3 takes back a whole step, and forward again, and asks the check" do
    check = fn _id, _column, text -> if text == "bad", do: {:error, "no"}, else: {:ok, text} end

    cell = fn id, before, value ->
      %{"id" => id, "column" => "n", "was" => "0", "before" => before, "value" => value}
    end

    one =
      TableQuery.edit(
        TableQuery.new(),
        %{"cells" => [cell.("1", "0", "5"), cell.("2", "0", "6")]},
        check
      )

    two = TableQuery.edit(one, %{"cells" => [cell.("1", "5", "bad")]}, check)
    assert two.refused == %{{"1", "n"} => {"bad", "no"}}

    back = TableQuery.undo(two, %{"way" => "undo"}, check)
    assert back.drafts == one.drafts
    assert back.refused == %{}
    start = TableQuery.undo(back, %{"way" => "undo"}, check)
    assert start.drafts == %{}
    assert TableQuery.undo(start, %{"way" => "undo"}, check) == start

    again =
      start
      |> TableQuery.undo(%{"way" => "redo"}, check)
      |> TableQuery.undo(%{"way" => "redo"}, check)

    assert again == two

    # a new change ends the way forward; a cell without `before` is no step
    assert TableQuery.edit(back, %{"cells" => [cell.("3", "0", "1")]}, check).undone == []

    assert TableQuery.edit(
             back,
             %{"cells" => [%{"id" => "3", "column" => "n", "value" => "1"}]},
             check
           ).done == back.done
  end

  describe "a window on a long list" do
    test "holds what the browser asks for, from an even row and within limits" do
      query = TableQuery.new(window: 40)
      assert query.window == {0, 40}
      asked = TableQuery.window(query, %{"first" => 121, "count" => 5000})
      assert asked.window == {120, 300}
      assert TableQuery.window(query, %{"first" => 0, "count" => 1}).window == {0, 10}
      # the table does not scroll for what it asked itself
      assert asked.window_moves == query.window_moves

      for bad <- [%{"first" => -2, "count" => 40}, %{"first" => "9", "count" => 40}, %{}] do
        assert TableQuery.window(query, bad) == query
      end

      assert TableQuery.window(query, %{"first" => 2, "count" => "x"}) == query
      paged = TableQuery.new(page_size: 5)
      assert TableQuery.window(paged, %{"first" => 2, "count" => 40}) == paged
    end

    test "a move of your own, a sort and a filter scroll the table" do
      query = TableQuery.new(window: 40)
      gone = TableQuery.window(query, %{"first" => 500})
      assert {gone.window, gone.window_moves} == {{500, 40}, 1}

      for other <- [
            TableQuery.sort(gone, "name"),
            TableQuery.filter(gone, %{"filter" => %{"name" => %{"has" => "a"}}}),
            TableQuery.put_params(gone, %{"sort" => "name"})
          ] do
        assert {other.window, other.window_moves} == {{0, 40}, 2}
      end

      # another look at the same rows does not
      same = TableQuery.put_params(gone, %{"size" => "sm"})
      assert {same.size, same.window, same.window_moves} == {"sm", {500, 40}, 1}
    end

    test "page_info/2 and page/3 cut the rows of the window" do
      query = TableQuery.new(window: 10) |> TableQuery.window(%{"first" => 20, "count" => 10})
      {rows, info} = TableQuery.page(query, Enum.to_list(0..99))
      assert rows == Enum.to_list(20..29)

      assert %{offset: 20, page_size: 10, first: 21, last: 30, total: 100, page_count: 1} = info
      # the list became shorter than where the window stands
      assert %{offset: 4, last: 14, total: 14} = TableQuery.page_info(query, 14)
      assert %{offset: 0, first: 0, last: 0} = TableQuery.page_info(query, 0)
    end

    test "select/3 chooses the whole list and clears it, and select/2 says what to do" do
      query = TableQuery.new(window: 10)
      all = TableQuery.select(query, %{"all" => "true"}, fn -> 1..50 end)
      assert MapSet.size(all.selected) == 50
      assert TableQuery.selected(TableQuery.select(all, %{"all" => "true"}, 1..50)) == []
      one = TableQuery.select(query, %{"id" => "3"}, fn -> flunk("not needed") end)
      assert TableQuery.selected(one) == ["3"]

      assert_raise ArgumentError, ~r/select\(query, params, keys\)/, fn ->
        TableQuery.select(query, %{"all" => "true"})
      end
    end
  end

  test "with unsort a third press takes the sort off" do
    query = TableQuery.new(unsort: true)
    query = Enum.reduce(1..2, query, fn _, q -> TableQuery.sort(q, "name") end)
    assert {query.sort_by, query.sort_dir} == {"name", "desc"}
    assert TableQuery.sort(query, "name").sort_by == nil
  end

  describe "reorder/3" do
    @list for id <- 1..5, do: %{id: id}
    defp ids(rows), do: Enum.map(rows, & &1.id)
    defp put(item, rest), do: Map.merge(%{"item" => item, "parent" => nil}, rest)

    test "puts a row beside its neighbour, whatever the index says" do
      move = put("2", %{"before" => "5", "after" => "4", "index" => 0})
      assert ids(TableQuery.reorder(@list, move)) == [1, 3, 4, 2, 5]
      # the last of a page: no row after it is known
      assert ids(TableQuery.reorder(@list, put("5", %{"after" => "1"}))) == [1, 5, 2, 3, 4]
      assert ids(TableQuery.reorder(@list, put("5", %{"index" => 0}))) == [5, 1, 2, 3, 4]
      assert ids(TableQuery.reorder(@list, put("1", %{"index" => 99}))) == [2, 3, 4, 5, 1]
    end

    test "changes nothing for keys that are not there" do
      for params <- [
            put("9", %{"before" => "1"}),
            put("1", %{"before" => "9", "index" => 3}),
            put("1", %{"before" => "1"}),
            put("1", %{"index" => "2"}),
            put("1", %{"parent" => "3", "index" => 2}),
            %{}
          ] do
        assert TableQuery.reorder(@list, params) == @list
      end
    end

    test "a key of another name, and rows under a row" do
      assert TableQuery.reorder(~w(a b c), put("c", %{"before" => "a"}), key: & &1) == ~w(c a b)

      tree = [%{id: 1, kids: []}, %{id: 2, kids: [%{id: 21, kids: @list}, %{id: 22, kids: []}]}]
      move = %{"item" => "5", "parent" => "21", "before" => "1", "after" => nil}
      [_, %{kids: [%{kids: kids}, _]}] = TableQuery.reorder(tree, move, children: :kids)
      assert ids(kids) == [5, 1, 2, 3, 4]
      # not out of its own parent
      assert TableQuery.reorder(tree, %{move | "parent" => "2"}, children: :kids) == tree
    end
  end
end
