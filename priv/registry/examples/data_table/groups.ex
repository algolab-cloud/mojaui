defmodule MojaUI.Examples.DataTable.Groups do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Groups with subtotals")

  def description,
    do:
      dgettext(
        "examples",
        "Rows stand under their region. A closed region still shows its sum, and its row stays while the shops scroll."
      )

  def mount(socket) do
    query = TableQuery.new(sort_keys: ~w(shop orders income))
    {:ok, assign(socket, table: query, printed: nil)}
  end

  def handle_event("group", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.toggle_group(&1, params))}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  def handle_event("print", _params, socket) do
    count =
      socket.assigns.table
      |> TableQuery.keep(Enum.map(shops(), & &1.id))
      |> TableQuery.selected()
      |> length()

    {:noreply,
     socket |> assign(printed: count) |> update(:table, &TableQuery.select(&1, %{"none" => ""}))}
  end

  defp shops do
    for {{region, shop, orders, income}, id} <-
          Enum.with_index(
            [
              {"coast", "Kariakoo", 412, 18_400},
              {"coast", "Tanga", 188, 7_250},
              {"coast", "Bagamoyo", 96, 3_100},
              {"north", "Arusha", 301, 14_900},
              {"north", "Moshi", 154, 6_800},
              {"lake", "Mwanza", 267, 11_300},
              {"lake", "Bukoba", 73, 2_450},
              {"south", "Mbeya", 205, 8_900},
              {"south", "Songea", 61, 1_980}
            ],
            1
          ),
        do: %{id: id, region: region, shop: shop, orders: orders, income: income * 1000}
  end

  defp region("coast"), do: dgettext("examples", "Coast")
  defp region("north"), do: dgettext("examples", "North")
  defp region("lake"), do: dgettext("examples", "Lake")
  defp region("south"), do: dgettext("examples", "South")

  defp sum(rows, key), do: rows |> Enum.map(&Map.fetch!(&1, key)) |> Enum.sum() |> grouped()

  defp grouped(number),
    do: number |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <.data_table
        id="regions"
        label={dgettext("examples", "Income by region")}
        rows={shops()}
        query={@table}
        group_by={:region}
        group_sticky
        scroll_class="max-h-96"
        on_group="group"
        on_sort="sort"
        on_select="select"
        target={@myself}
      >
        <:group :let={g}>{region(g.key)}</:group>
        <:col
          :let={s}
          label={dgettext("examples", "Shop")}
          sort_key="shop"
          foot={dgettext("examples", "Total")}
        >
          {s.shop}
        </:col>
        <:col
          :let={s}
          label={dgettext("examples", "Orders")}
          sort_key="orders"
          align="end"
          subtotal={&sum(&1, :orders)}
          foot={sum(shops(), :orders)}
        >
          {s.orders}
        </:col>
        <:col
          :let={s}
          label={dgettext("examples", "Income in TZS")}
          sort_key="income"
          align="end"
          subtotal={&sum(&1, :income)}
          foot={sum(shops(), :income)}
        >
          {grouped(s.income)}
        </:col>
        <:bulk>
          <.button
            size="sm"
            variant="outline"
            phx-click={JS.push("print") |> JS.focus(to: "#regions-select-all")}
            phx-target={@myself}
          >
            {dgettext("examples", "Print")}
          </.button>
        </:bulk>
      </.data_table>
      <p id="regions-printed" role="status" class="text-sm text-muted-foreground">
        {if @printed, do: dgettext("examples", "Shops to print: %{count}", count: @printed)}
      </p>
    </div>
    """
  end
end
