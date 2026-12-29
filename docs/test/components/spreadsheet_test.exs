defmodule MojaUIDocs.Components.SpreadsheetTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Spreadsheet

  alias MojaUI.TableQuery

  @rows [
    %{id: "a", name: "Rice", stock: 3, sold: true},
    %{id: "b", name: "Tea", stock: nil, sold: false}
  ]

  defp sheet(
         query \\ TableQuery.new(),
         extra \\ %{on_undo: "undo", on_save: "save", on_discard: "discard"}
       ) do
    assigns = %{rows: @rows, query: query, extra: extra}

    rendered_to_string(~H"""
    <.spreadsheet
      id="s"
      label="Stock"
      rows={@rows}
      query={@query}
      on_edit="edit"
      target="#host"
      class="mt-2"
      {@extra}
    >
      <:col label="Item" key="name" kind="text" width={200} />
      <:col :let={r} label="Stock" key="stock" kind="number">{r.stock} kg</:col>
      <:col label="On sale" key="sold" kind="switch" />
      <:col :let={r} label="Note">note {r.id}</:col>
    </.spreadsheet>
    """)
  end

  defp text(html, selector),
    do:
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(selector)
      |> LazyHTML.text()
      |> String.split()
      |> Enum.join(" ")

  defp check(_id, "stock", text) do
    case Integer.parse(text) do
      {n, ""} -> {:ok, n}
      _ -> {:error, "a number"}
    end
  end

  test "it is a grid with one stop, and each cell knows its row, column and text" do
    html = sheet()
    assert "mt-2" in classes(html, "#s")
    assert attr_of(html, "table", "role") == "grid"
    assert attr_of(html, "table", "aria-label") == "Stock"
    assert attr_of(html, "#s-0-0", "tabindex") == "0"
    assert attr_of(html, "#s-0-1", "tabindex") == "-1"
    assert attr_of(html, "#s-0-1", "data-id") == "a"
    assert attr_of(html, "#s-0-1", "data-column") == "stock"
    assert attr_of(html, "#s-0-1", "data-text") == "3"
    assert attr_of(html, "#s-1-1", "data-text") == ""
    assert text(html, "#s-0-1") == "3 kg"
    assert text(html, "#s-0-0") == "Rice"
    # a column without a kind is only read
    assert attr_of(html, "#s-0-3", "aria-readonly") == "true"
    assert attr_of(html, "#s-0-3", "data-kind") == nil

    assert [["push", %{"event" => "edit", "target" => "#host"}]] =
             html |> attr_of("#s", "data-edit") |> Jason.decode!()
  end

  test "a switch says its state in both languages" do
    assert with_locale("en", fn -> sheet() end) |> text("#s-0-2") == "Yes"
    assert with_locale("sw", fn -> sheet() end) |> text("#s-0-2") == "Ndiyo"
  end

  test "drafts, refused cells and the ways back" do
    cells = [
      %{"id" => "a", "column" => "stock", "value" => "9", "was" => "3", "before" => "3"},
      %{"id" => "b", "column" => "stock", "value" => "x", "was" => "", "before" => ""}
    ]

    query = TableQuery.edit(TableQuery.new(), %{"cells" => cells}, &check/3)
    html = with_locale("en", fn -> sheet(query) end)
    assert text(html, "#s-0-1") == "Not saved 9 kg"
    assert text(html, "#s-1-1") == "x"
    assert attr_of(html, "#s-1-1", "aria-invalid") == "true"
    assert text(html, "[role=alert]") == "Stock, row 2: a number"
    assert text(html, "#s") =~ "2 rows not saved"
    assert attr_of(html, "#s-save", "aria-disabled") == "true"
    assert attr_of(html, "#s-undo", "phx-click") == "undo"
    assert attr_of(html, "#s-undo", "phx-value-way") == "undo"
    assert attr_of(html, "#s-redo", "phx-click") == nil
    assert attr_of(html, "#s-redo", "aria-disabled") == "true"

    assert with_locale("sw", fn -> sheet(query) end) |> text("[role=alert]") ==
             "Stock, safu ya 2: a number"
  end

  test "a kind without a key raises" do
    assigns = %{query: TableQuery.new()}

    assert_raise ArgumentError, ~r/needs a `key`/, fn ->
      rendered_to_string(~H"""
      <.spreadsheet id="s" label="x" rows={[]} query={@query} on_edit="e">
        <:col label="a" kind="text" />
      </.spreadsheet>
      """)
    end
  end
end
