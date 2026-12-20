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
end
