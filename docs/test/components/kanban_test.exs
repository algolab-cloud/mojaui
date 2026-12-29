defmodule MojaUIDocs.Components.KanbanTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Kanban

  @columns [
    %{
      value: "todo",
      label: "To do",
      limit: 2,
      tone: "info",
      cards: [%{value: 1, label: "One"}, %{value: 2, label: "Two", disabled: true}]
    },
    %{"value" => "done", "label" => "Done", "cards" => []},
    %{value: "old", label: "Old", collapsed: true, cards: [%{value: 3, label: "Three"}]}
  ]

  defp board(assigns \\ %{}) do
    assigns =
      Map.merge(
        %{columns: @columns, when_full: "refuse", on_column_change: nil, on_open_change: nil},
        assigns
      )

    rendered_to_string(~H"""
    <Kanban.kanban
      id="b"
      label="Work"
      columns={@columns}
      when_full={@when_full}
      on_change="move"
      on_column_change={@on_column_change}
      on_open_change={@on_open_change}
      target="#box"
      card_class="p-8"
    >
      <:card :let={card}>{card.label}</:card>
    </Kanban.kanban>
    """)
  end

  test "columns and cards carry what the script needs" do
    html = board()
    assert attr_of(html, "#b-columns", "aria-label") == "Work"
    assert attr_of(html, "#b-column-item-todo-cards", "data-move-list") == "todo"
    assert attr_of(html, "#b-item-1", "data-move-item") == "1"
    assert attr_of(html, "#b-item-1", "data-move-locked") == nil
    assert attr_of(html, "#b-item-2", "data-move-locked") == ""
    assert attr_of(html, "#b-item-2 button", "type") == nil
    assert "p-8" in classes(html, "#b-item-1")

    assert html |> attr_of("#b-column-item-done-cards", "data-on-move") |> JSON.decode!() ==
             [["push", %{"event" => "move", "target" => "#box"}]]
  end

  test "a full column takes nothing, unless it is allowed" do
    assert attr_of(board(), "#b-column-item-todo-cards", "data-move-full") == ""
    assert attr_of(board(), "#b-column-item-done-cards", "data-move-full") == nil
    html = board(%{when_full: "allow"})
    assert attr_of(html, "#b-column-item-todo-cards", "data-move-full") == nil
  end

  test "a folded column shows no cards and still counts them" do
    html = board(%{on_open_change: "fold"})
    assert attr_of(html, "#b-column-item-old-cards", "data-move-folded") == ""
    assert attr_of(html, "#b-column-item-old-cards", "data-move-count") == "1"
    refute html =~ "Three"
    assert attr_of(html, "#b-column-item-old-toggle", "aria-expanded") == "false"

    assert [["push", %{"value" => %{"value" => "old", "open" => true}}]] =
             html |> attr_of("#b-column-item-old-toggle", "phx-click") |> JSON.decode!()
  end

  test "the grips of the columns come with their event" do
    refute board() =~ "Move To do"
    with_locale("en", fn -> assert board(%{on_column_change: "x"}) =~ "Move To do" end)
  end

  test "counts and the empty column, in both languages" do
    with_locale("en", fn ->
      html = board()
      assert html =~ "2/2"
      assert html =~ "2 cards of at most 2"
      assert html =~ "Nothing here."
    end)

    with_locale("sw", fn ->
      html = board()
      assert html =~ "Kadi 2 kati ya 2 zisizozidi"
      assert html =~ "Hakuna kitu hapa."
    end)
  end

  test "an unknown tone raises" do
    assert_raise ArgumentError, ~r/pink/, fn ->
      board(%{columns: [%{value: "a", label: "A", tone: "pink"}]})
    end
  end

  describe "move/2" do
    defp values(columns),
      do: for(c <- columns, do: Enum.map(Map.get(c, :cards) || Map.get(c, "cards"), & &1.value))

    test "to another column, and within one" do
      moved = Kanban.move(@columns, %{"item" => "1", "to" => "done", "index" => 0})
      assert values(moved) == [[2], [1], [3]]
      # The place is counted without the card itself.
      moved = Kanban.move(@columns, %{"item" => "1", "to" => "todo", "index" => 1})
      assert values(moved) == [[2, 1], [], [3]]
    end

    test "leaves the board alone for a card or a column that is not on it" do
      assert Kanban.move(@columns, %{"item" => "9", "to" => "done", "index" => 0}) == @columns
      assert Kanban.move(@columns, %{"item" => "1", "to" => "gone", "index" => 0}) == @columns
    end
  end
end
