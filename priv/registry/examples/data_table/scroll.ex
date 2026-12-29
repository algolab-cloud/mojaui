defmodule MojaUI.Examples.DataTable.Scroll do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "A heading and a column that stay")

  def description,
    do: dgettext("examples", "The rows scroll under the heading, and the months beside the name.")

  def mount(socket), do: {:ok, assign(socket, table: TableQuery.new(sort_keys: ~w(name)))}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  defp months do
    [
      dgettext("examples", "January"),
      dgettext("examples", "February"),
      dgettext("examples", "March"),
      dgettext("examples", "April"),
      dgettext("examples", "May"),
      dgettext("examples", "June")
    ]
  end

  defp branches do
    names = ~w(Arusha Dodoma Iringa Kigoma Mbeya Morogoro Moshi Mtwara Mwanza Songea Tabora Tanga)

    for {name, n} <- Enum.with_index(names, 1) do
      %{id: n, name: name, income: for(m <- 1..6, do: 100_000 * n + 35_000 * m)}
    end
  end

  defp money(amount),
    do: "TZS " <> (amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ","))

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.data_table
        id="branches"
        scroll_class="max-h-72"
        label={dgettext("examples", "Income by branch")}
        rows={branches()}
        query={@table}
        on_sort="sort"
        target={@myself}
      >
        <:col
          :let={b}
          label={dgettext("examples", "Branch")}
          sort_key="name"
          class="font-medium"
          pinned
        >
          {b.name}
        </:col>
        <:col
          :let={b}
          :for={{month, index} <- Enum.with_index(months())}
          label={month}
          align="end"
        >
          {money(Enum.at(b.income, index))}
        </:col>
      </.data_table>
    </div>
    """
  end
end
