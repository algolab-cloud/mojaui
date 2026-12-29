defmodule MojaUI.Examples.Spreadsheet.Budget do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spreadsheet

  alias MojaUI.TableQuery

  @months ~w(jan feb mar apr may jun)

  def title, do: dgettext("examples", "A budget by month")

  def description,
    do:
      dgettext(
        "examples",
        "The line under the grid adds up the cells you choose. The total of a row follows what you type."
      )

  def mount(socket), do: {:ok, assign(socket, table: TableQuery.new())}

  def handle_event("edit", params, socket),
    do:
      {:noreply,
       update(
         socket,
         :table,
         &TableQuery.edit(&1, params, fn _id, month, text -> check(month, text) end)
       )}

  def handle_event("undo", params, socket),
    do:
      {:noreply,
       update(
         socket,
         :table,
         &TableQuery.undo(&1, params, fn _id, month, text -> check(month, text) end)
       )}

  defp check(month, "") when month in @months, do: {:ok, nil}

  defp check(month, text) when month in @months do
    case text |> String.replace(",", "") |> Integer.parse() do
      {number, ""} -> {:ok, number}
      _ -> {:error, dgettext("examples", "Write a whole number.")}
    end
  end

  defp check(_month, _text), do: {:error, dgettext("examples", "This cannot be changed.")}

  defp rows do
    for {{id, name}, n} <-
          Enum.with_index([
            {"rent", dgettext("examples", "Rent")},
            {"wages", dgettext("examples", "Wages")},
            {"power", dgettext("examples", "Power and water")},
            {"travel", dgettext("examples", "Travel")},
            {"other", dgettext("examples", "Other costs")}
          ]) do
      costs = for {month, m} <- Enum.with_index(@months), into: %{}, do: {month, cost(n, m)}
      Map.merge(costs, %{id: id, name: name})
    end
  end

  defp cost(0, _month), do: 600
  defp cost(n, month), do: rem(n * 137 + month * 53, 400) + 80

  defp names do
    [
      dgettext("examples", "January"),
      dgettext("examples", "February"),
      dgettext("examples", "March"),
      dgettext("examples", "April"),
      dgettext("examples", "May"),
      dgettext("examples", "June")
    ]
  end

  defp total(row), do: @months |> Enum.map(&(row[&1] || 0)) |> Enum.sum()

  def render(assigns) do
    assigns = assign(assigns, months: Enum.zip(@months, names()))

    ~H"""
    <div id={@id} class="w-full p-6">
      <.spreadsheet
        id="budget"
        label={dgettext("examples", "Budget in thousands")}
        rows={rows()}
        row_key={& &1.id}
        query={@table}
        on_edit="edit"
        on_undo="undo"
        target={@myself}
      >
        <:col :let={row} label={dgettext("examples", "Cost")} width={150}>{row.name}</:col>
        <:col :for={{key, name} <- @months} label={name} key={key} kind="number" width={92} />
        <:col :let={row} label={dgettext("examples", "Total")} align="end" width={96}>
          <span class="font-medium text-foreground">{total(row)}</span>
        </:col>
      </.spreadsheet>
    </div>
    """
  end
end
