defmodule MojaUI.Examples.DataTable.Campaigns do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CellChart
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Small charts in the cells")

  def description,
    do:
      dgettext(
        "examples",
        "A line, a bar with a target, a change and a score. Drag the edge of a heading, or choose the columns."
      )

  def mount(socket) do
    query = TableQuery.new(sort_by: "sales", sort_dir: "desc", sort_keys: ~w(name sales change))
    {:ok, assign(socket, table: query)}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("view", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.view(&1, params))}

  defp campaigns do
    [
      %{
        id: 1,
        name: dgettext("examples", "School start"),
        visits: [310, 420, 380, 560, 610, 740, 820],
        spent: 640,
        sales: 412,
        change: 18.4,
        score: 5
      },
      %{
        id: 2,
        name: dgettext("examples", "Rainy season"),
        visits: [520, 480, 510, 430, 390, 350, 330],
        spent: 910,
        sales: 268,
        change: -9.2,
        score: 3
      },
      %{
        id: 3,
        name: dgettext("examples", "New neighbours"),
        visits: [90, 110, nil, 160, 150, 190, 240],
        spent: 180,
        sales: 97,
        change: 31,
        score: 4
      },
      %{
        id: 4,
        name: dgettext("examples", "Weekend offer"),
        visits: [260, 255, 270, 262, 258, 266, 261],
        spent: 455,
        sales: 154,
        change: 0,
        score: 2
      }
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="campaigns"
        label={dgettext("examples", "Campaigns")}
        rows={campaigns()}
        query={@table}
        resizable
        on_sort="sort"
        on_view="view"
        target={@myself}
      >
        <:toolbar>
          <h3 class="text-sm font-medium">{dgettext("examples", "Campaigns")}</h3>
        </:toolbar>
        <:col
          :let={c}
          label={dgettext("examples", "Campaign")}
          sort_key="name"
          always
          class="font-medium"
        >
          {c.name}
        </:col>
        <:col :let={c} label={dgettext("examples", "Visits")} key="visits">
          <.cell_line points={c.visits} label={dgettext("examples", "Visits, last 7 days")} />
        </:col>
        <:col :let={c} label={dgettext("examples", "Budget used")} key="spent">
          <.cell_bar value={c.spent} max={1000} target={700} good="under" />
        </:col>
        <:col :let={c} label={dgettext("examples", "Sales")} sort_key="sales" align="end">
          <.cell_heat value={c.sales} max={412} />
        </:col>
        <:col :let={c} label={dgettext("examples", "Change")} sort_key="change" align="end">
          <.cell_change value={c.change} />
        </:col>
        <:col :let={c} label={dgettext("examples", "Quality")} key="score">
          <.cell_score value={c.score} />
        </:col>
      </.data_table>
    </div>
    """
  end
end
