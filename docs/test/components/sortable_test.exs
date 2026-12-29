defmodule MojaUIDocs.Components.SortableTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Sortable

  defp list(assigns \\ %{}) do
    assigns =
      Map.merge(
        %{
          handle: "start",
          layout: "list",
          max_depth: 0,
          disabled: false,
          items: [%{id: 1, name: "One", depth: 0}, %{id: "a b", name: "Two", depth: 1}]
        },
        assigns
      )

    rendered_to_string(~H"""
    <Sortable.sortable
      id="s"
      label="Steps"
      on_change="reorder"
      target="#box"
      handle={@handle}
      layout={@layout}
      max_depth={@max_depth}
      disabled={@disabled}
      item_class="p-8"
    >
      <:item :for={item <- @items} value={item.id} label={item.name} depth={item.depth}>
        {item.name}
      </:item>
      <:empty>Nothing</:empty>
    </Sortable.sortable>
    """)
  end

  test "a named list whose items carry their value, their name and a grip" do
    with_locale("en", fn ->
      html = list()
      assert attr_of(html, "#s-list", "aria-label") == "Steps"
      assert attr_of(html, "#s-item-1", "data-move-item") == "1"
      assert attr_of(html, "#s-item-1", "data-move-label") == "One"
      assert attr_of(html, "#s-item-1 button", "aria-label") == "Move One"
      assert attr_of(html, "#s-item-1 button", "aria-describedby") == "s-help"
      # A value that cannot stand in an id is encoded.
      assert attr_of(html, "#s-item-YSBi", "data-move-item") == "a b"
      # The caller's class wins.
      assert "p-8" in classes(html, "#s-item-1")
      refute "px-3" in classes(html, "#s-item-1")
      assert html =~ "Press Space to pick it up"
      refute html =~ "Nothing"
    end)

    with_locale("sw", fn ->
      html = list()
      assert attr_of(html, "#s-item-1 button", "aria-label") == "Hamisha One"
      assert html =~ "Bonyeza Space kuichukua"

      assert %{"dropped" => %{"one" => "{label} imehamia nafasi" <> _}} =
               html |> attr_of("#s", "data-text") |> JSON.decode!()
    end)
  end

  test "the event goes to its target" do
    assert list() |> attr_of("#s-list", "data-on-move") |> JSON.decode!() ==
             [["push", %{"event" => "reorder", "target" => "#box"}]]
  end

  test "where it is taken hold of" do
    assert attr_of(list(), "#s-list", "data-move-grab") == nil
    html = list(%{handle: "item"})
    assert attr_of(html, "#s-list", "data-move-grab") == "item"
    assert "not-focus:sr-only" in classes(html, "#s-item-1 button")
    assert attr_of(list(%{handle: "custom"}), "#s-item-1 button", "type") == nil

    html = list(%{disabled: true})
    assert attr_of(html, "#s-item-1", "data-move-locked") == ""
    assert attr_of(html, "#s-item-1 button", "type") == nil
  end

  test "nested items are set in, and only a list has them" do
    html = list(%{max_depth: 2})
    assert attr_of(html, "#s-list", "data-move-max-depth") == "2"
    assert attr_of(html, "#s-item-YSBi", "style") == "margin-inline-start: 24px"
    assert_raise ArgumentError, ~r/max_depth/, fn -> list(%{max_depth: 2, layout: "grid"}) end
  end

  test "no items shows the empty text, no name raises" do
    assert list(%{items: []}) =~ "Nothing"
    assigns = %{}

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(
        ~H|<Sortable.sortable id="s"><:item value="1" label="x" /></Sortable.sortable>|
      )
    end
  end

  describe "reorder/3" do
    @items [%{id: 1, depth: 0}, %{id: 2, depth: 0}, %{id: 3, depth: 1}, %{id: 4, depth: 0}]

    test "gives back your own items, each once" do
      order = ["4", "9", "1", "2"]
      assert [4, 1, 2, 3] == @items |> Sortable.reorder(%{"value" => order}) |> Enum.map(& &1.id)
    end

    test "moves what is under an item to its new depth too" do
      params = %{"value" => ["1", "2", "3", "4"], "item" => "2", "depth" => 1}

      assert [{1, 0}, {2, 1}, {3, 2}, {4, 0}] ==
               @items |> Sortable.reorder(params) |> Enum.map(&{&1.id, &1.depth})
    end
  end
end
