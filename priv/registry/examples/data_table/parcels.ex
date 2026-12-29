defmodule MojaUI.Examples.DataTable.Parcels do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  @count 10_000

  def title, do: dgettext("examples", "Ten thousand rows")

  def description,
    do:
      dgettext(
        "examples",
        "Only the rows near the view are in the page. Scroll, sort, choose, or move a parcel to another place."
      )

  # The server keeps the order of the keys. A row is read when its window is shown, as from
  # a database.
  def mount(socket) do
    query =
      TableQuery.new(window: 40, sort_keys: ~w(number weight), unsort: true)

    {:ok, assign(socket, table: query, ids: Enum.to_list(1..@count))}
  end

  def handle_event("window", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.window(&1, params))}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("select", params, %{assigns: %{ids: ids}} = socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params, ids))}

  def handle_event("order", params, socket),
    do: {:noreply, update(socket, :ids, &TableQuery.reorder(&1, params, key: fn id -> id end))}

  def handle_event("go", _params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.window(&1, %{"first" => 4999}))}

  defp page(query, ids) do
    info = TableQuery.page_info(query, length(ids))
    value = if query.sort_by == "weight", do: &weight/1, else: & &1

    query
    |> TableQuery.order(ids, value)
    |> Enum.slice(info.offset, info.page_size)
    |> Enum.map(&parcel/1)
  end

  defp parcel(id) do
    %{
      id: id,
      number: "P-#{String.pad_leading(to_string(id), 5, "0")}",
      town: Enum.at(~w(Arusha Dodoma Iringa Mbeya Morogoro Moshi Mwanza Tanga), rem(id * 5, 8)),
      weight: weight(id),
      sent: rem(id * 7, 5) > 1
    }
  end

  defp weight(id), do: rem(id * 7919, 295) / 10 + 0.5

  def render(assigns) do
    assigns = assign(assigns, :rows, page(assigns.table, assigns.ids))

    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="parcels"
        label={dgettext("examples", "Parcels")}
        rows={@rows}
        total={length(@ids)}
        query={@table}
        scroll_class="h-96"
        on_window="window"
        on_order="order"
        on_sort="sort"
        on_select="select"
        target={@myself}
      >
        <:toolbar>
          <.button id="parcels-go" variant="outline" size="sm" phx-click="go" phx-target={@myself}>
            {dgettext("examples", "Go to row 5000")}
          </.button>
        </:toolbar>
        <:col :let={p} label={dgettext("examples", "Parcel")} sort_key="number">
          <span class="tabular-nums">{p.number}</span>
        </:col>
        <:col :let={p} label={dgettext("examples", "Town")} width={160}>{p.town}</:col>
        <:col :let={p} label={dgettext("examples", "Status")} width={140}>
          <.badge variant={if p.sent, do: "outline", else: "secondary"}>
            {if p.sent, do: dgettext("examples", "On its way"), else: dgettext("examples", "Waiting")}
          </.badge>
        </:col>
        <:col :let={p} label={dgettext("examples", "Weight")} sort_key="weight" align="end">
          {"#{p.weight} kg"}
        </:col>
      </.data_table>
    </div>
    """
  end
end
