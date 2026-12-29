defmodule MojaUI.Examples.DataTable.Edit do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Edit in place")

  def description,
    do:
      dgettext(
        "examples",
        "Type in a cell and go on with Tab. The server checks each value; a price below zero is refused. Nothing is stored before Save."
      )

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, table: TableQuery.new(), goods: goods())}

  def handle_event("edit", params, socket),
    do:
      {:noreply,
       update(
         socket,
         :table,
         &TableQuery.edit(&1, params, fn _id, column, text -> check(column, text) end)
       )}

  def handle_event("discard", _params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.discard/1)}

  def handle_event("save", _params, socket) do
    changes = TableQuery.changes(socket.assigns.table)

    goods =
      for item <- socket.assigns.goods do
        # only the columns that `check/2` lets through can be here
        for {column, value} <- Map.get(changes, to_string(item.id), %{}), into: item do
          {String.to_existing_atom(column), value}
        end
      end

    {:noreply, socket |> assign(goods: goods) |> update(:table, &TableQuery.discard/1)}
  end

  defp check("name", text) do
    case String.trim(text) do
      "" -> {:error, dgettext("examples", "Write a name.")}
      name -> {:ok, name}
    end
  end

  defp check(column, text) when column in ~w(stock price) do
    case text |> String.replace([",", " "], "") |> Integer.parse() do
      {number, ""} when number >= 0 -> {:ok, number}
      {_number, ""} -> {:error, dgettext("examples", "Not below zero.")}
      _ -> {:error, dgettext("examples", "Write a whole number.")}
    end
  end

  defp check("shelf", shelf) when shelf in ~w(A B C), do: {:ok, shelf}
  defp check("sold", text) when text in ~w(true false), do: {:ok, text == "true"}
  defp check(_column, _text), do: {:error, dgettext("examples", "This cannot be changed.")}

  defp goods do
    [
      %{
        id: 1,
        name: dgettext("examples", "Rice, 5 kg"),
        stock: 42,
        price: 18_000,
        shelf: "A",
        sold: true
      },
      %{
        id: 2,
        name: dgettext("examples", "Beans, 1 kg"),
        stock: 8,
        price: 3_500,
        shelf: "A",
        sold: true
      },
      %{
        id: 3,
        name: dgettext("examples", "Cooking oil, 3 l"),
        stock: 0,
        price: 16_500,
        shelf: "B",
        sold: false
      },
      %{
        id: 4,
        name: dgettext("examples", "Tea, 250 g"),
        stock: 65,
        price: 4_200,
        shelf: "C",
        sold: true
      }
    ]
  end

  defp grouped(number),
    do: number |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")

  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="w-full p-6">
      <.data_table
        id="stock"
        label={dgettext("examples", "Stock")}
        rows={@goods}
        query={@table}
        on_edit="edit"
        on_save="save"
        on_discard="discard"
        target={@myself}
      >
        <:col
          :let={g}
          label={dgettext("examples", "Item")}
          key="name"
          editable="text"
          class="font-medium"
        >
          {g.name}
        </:col>
        <:col
          :let={g}
          label={dgettext("examples", "In stock")}
          key="stock"
          editable="number"
          align="end"
        >
          {g.stock}
        </:col>
        <:col
          :let={g}
          label={dgettext("examples", "Price in TZS")}
          key="price"
          editable="number"
          align="end"
        >
          {grouped(g.price)}
        </:col>
        <:col
          :let={g}
          label={dgettext("examples", "Shelf")}
          key="shelf"
          editable="select"
          options={~w(A B C)}
        >
          {g.shelf}
        </:col>
        <:col label={dgettext("examples", "On sale")} key="sold" editable="switch"></:col>
        <:col :let={g} label={dgettext("examples", "Status")}>
          <.badge variant={if g.stock == 0, do: "destructive-soft", else: "secondary"}>
            {if g.stock == 0,
              do: dgettext("examples", "Sold out"),
              else: dgettext("examples", "In stock")}
          </.badge>
        </:col>
      </.data_table>
    </div>
    """
  end
end
