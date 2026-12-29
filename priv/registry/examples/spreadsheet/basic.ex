defmodule MojaUI.Examples.Spreadsheet.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spreadsheet

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Stock to type and paste in")

  def description,
    do:
      dgettext(
        "examples",
        "Choose cells with the arrow keys and Shift, copy and paste them, and undo. A number below zero is refused."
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

  def handle_event("undo", params, socket),
    do:
      {:noreply,
       update(
         socket,
         :table,
         &TableQuery.undo(&1, params, fn _id, column, text -> check(column, text) end)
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

  defp check("name", text), do: {:ok, String.trim(text)}

  defp check(column, "") when column in ~w(stock price), do: {:ok, nil}

  defp check(column, text) when column in ~w(stock price) do
    case text |> String.replace([",", " "], "") |> Integer.parse() do
      {number, ""} when number >= 0 -> {:ok, number}
      {_number, ""} -> {:error, dgettext("examples", "Not below zero.")}
      _ -> {:error, dgettext("examples", "Write a whole number.")}
    end
  end

  defp check("shelf", shelf) when shelf in ~w(A B C), do: {:ok, shelf}
  defp check("shelf", _shelf), do: {:error, dgettext("examples", "The shelf is A, B or C.")}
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
      },
      %{
        id: 5,
        name: dgettext("examples", "Sugar, 1 kg"),
        stock: 20,
        price: 2_900,
        shelf: "C",
        sold: true
      }
    ]
  end

  defp worth(%{stock: stock, price: price}) when is_integer(stock) and is_integer(price),
    do: (stock * price) |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")

  defp worth(_item), do: "—"

  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="w-full p-6">
      <.spreadsheet
        id="sheet"
        label={dgettext("examples", "Stock")}
        rows={@goods}
        query={@table}
        on_edit="edit"
        on_undo="undo"
        on_save="save"
        on_discard="discard"
        target={@myself}
      >
        <:col label={dgettext("examples", "Item")} key="name" kind="text" width={180} />
        <:col label={dgettext("examples", "In stock")} key="stock" kind="number" width={96} />
        <:col label={dgettext("examples", "Price in TZS")} key="price" kind="number" />
        <:col :let={g} label={dgettext("examples", "Worth")} align="end">{worth(g)}</:col>
        <:col
          label={dgettext("examples", "Shelf")}
          key="shelf"
          kind="select"
          options={~w(A B C)}
          width={80}
        />
        <:col label={dgettext("examples", "On sale")} key="sold" kind="switch" width={88} />
      </.spreadsheet>
    </div>
    """
  end
end
