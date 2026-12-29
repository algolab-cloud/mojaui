defmodule MojaUIDocs.Components.FilterBuilderTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.FilterBuilder

  defp fields do
    [
      %{id: "name", label: "Name", type: "text"},
      %{
        id: "status",
        label: "Status",
        type: "select",
        options: [{"Paid", "paid"}, {"Late", "late"}, :new]
      },
      %{id: "amount", label: "Amount", type: :number, unit: "TZS", format: &"#{&1}.00"},
      %{id: "due", label: "Due", type: "date", operators: ~w(before between)},
      %{id: "open", label: "Open", type: "boolean"}
    ]
  end

  defp filter(field, operator, value, id \\ "a"),
    do: %{"id" => id, "field" => field, "operator" => operator, "value" => value}

  defp kept(filters), do: FilterBuilder.cast(%{"filters" => filters}, fields())["filters"]

  defp builder(filters, attrs \\ []) do
    attrs =
      Keyword.merge(
        [id: "f", fields: fields(), on_change: "filter", value: %{"filters" => filters}],
        attrs
      )

    render_component(&FilterBuilder.filter_builder/1, attrs)
  end

  defp texts(html, selector) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query(selector)
    |> Enum.map(&(&1 |> LazyHTML.text() |> String.replace(~r/\s+/, " ") |> String.trim()))
  end

  test "cast keeps what fits the fields" do
    good = [
      filter("name", "contains", "Ami", "a"),
      filter("status", "any_of", ["paid", "new"], "b"),
      filter("amount", "between", ["10", "200"], "c"),
      filter("due", "before", "2026-10-01", "d"),
      filter("name", "empty", nil, "e"),
      filter("open", "is", "true", "g")
    ]

    assert kept(good) == good
  end

  test "cast drops everything else" do
    for bad <- [
          filter("password", "is", "x"),
          filter("name", "matches", "x"),
          filter("due", "after", "2026-10-01"),
          filter("status", "is", "secret"),
          filter("status", "any_of", ["secret"]),
          filter("status", "any_of", "paid"),
          filter("amount", "more", "12abc"),
          filter("amount", "between", ["1"]),
          filter("due", "before", "2026-13-01"),
          filter("name", "is", "  "),
          filter("name", "is", %{"a" => 1}),
          filter("name", "is", String.duplicate("x", 501)),
          %{"field" => "name"},
          "name"
        ] do
      assert kept([bad]) == [], inspect(bad)
    end

    assert FilterBuilder.cast(nil, fields()) == %{"match" => "all", "filters" => []}
    assert FilterBuilder.cast(%{"match" => "x", "filters" => %{}}, fields())["match"] == "all"
    assert FilterBuilder.cast(%{"match" => "any"}, fields())["match"] == "any"
    many = for i <- 1..60, do: filter("name", "is", "x", "i#{i}")
    assert length(kept(many)) == 50
  end

  test "cast puts a range the right way round, as numbers, and cleans the ids" do
    assert [%{"value" => ["9", "100"]}] = kept([filter("amount", "between", ["100", "9"])])

    assert [%{"id" => "f1"}, %{"id" => "f2"}] =
             kept([filter("name", "is", "x", "\"><b>"), filter("name", "is", "y", nil)])

    assert [%{"value" => ["paid"]}] = kept([filter("status", "any_of", ["paid", "x", "paid"])])
    assert [_only] = kept([filter("name", "is", "x"), filter("name", "is", "y")])
  end

  test "a chip says the field, the operator and the value" do
    with_locale("en", fn ->
      html =
        builder([
          filter("status", "is", "paid", "a"),
          filter("status", "any_of", ["paid", "late"], "b"),
          filter("status", "none_of", ["paid", "late", "new"], "c"),
          filter("amount", "between", ["1", "2"], "d"),
          filter("name", "empty", nil, "e")
        ])

      assert texts(html, "[data-chip] ui-popover-trigger") == [
               "Status is Paid",
               "Status is any of Paid, Late",
               "Status is none of 3 chosen",
               "Amount is between 1.00 TZS and 2.00 TZS",
               "Name is empty"
             ]

      assert attr_of(html, "[data-chip=a] [data-remove]", "aria-label") ==
               "Remove filter Status: Paid"

      assert attr_of(html, "[data-chip=e] [data-remove]", "aria-label") ==
               "Remove filter Name: is empty"
    end)
  end

  test "all or any is asked with two filters, and can be left out" do
    one = [filter("name", "is", "x", "a")]
    two = one ++ [filter("name", "is", "y", "b")]
    refute attr_of(builder(one), "[data-match]", "id")
    assert attr_of(builder(two), "[data-match]", "id") == "f-match"
    refute attr_of(builder(two, match: false), "[data-match]", "id")
    assert attr_of(builder(one), "[data-clear]", "id") == "f-clear"
    refute attr_of(builder([]), "[data-clear]", "id")
    refute attr_of(builder(one, clearable: false), "[data-clear]", "id")
  end

  test "the hook gets the clean filters and the event" do
    html = builder([filter("name", "is", "x"), filter("nope", "is", "x")], target: "#t")

    assert html |> attr_of("#f", "data-state") |> JSON.decode!() ==
             %{"match" => "all", "filters" => [filter("name", "is", "x")]}

    assert html |> attr_of("#f", "data-on-change") |> JSON.decode!() ==
             [["push", %{"event" => "filter", "target" => "#t"}]]
  end

  test "a changed filter gets new steps; the same one keeps them" do
    id = &attr_of(builder([filter("name", "is", &1)]), "[data-chip] [data-steps]", "id")
    assert id.("x") == id.("x")
    assert id.("x") != id.("y")
  end

  test "a wrong field is told to the developer" do
    assert_raise ArgumentError, ~r/type "colour"/, fn ->
      builder([], fields: [%{id: "a", label: "A", type: "colour"}])
    end

    assert_raise ArgumentError, ~r/"more" is no operator for text/, fn ->
      builder([], fields: [%{id: "a", label: "A", type: "text", operators: ["more"]}])
    end
  end

  test "the words, in English and in Kiswahili" do
    with_locale("en", fn ->
      html = builder([filter("open", "is", "true")])
      assert attr_of(html, "#f", "aria-label") == "Filters"
      assert html =~ "Add filter"
      assert html =~ "Filters in force: 1"
      assert texts(html, "[data-chip] ui-popover-trigger") == ["Open is Yes"]
    end)

    with_locale("sw", fn ->
      html = builder([filter("open", "is", "true")])
      assert attr_of(html, "#f", "aria-label") == "Vichujio"
      assert html =~ "Ongeza kichujio"
      assert texts(html, "[data-chip] ui-popover-trigger") == ["Open ni Ndiyo"]
    end)
  end
end
