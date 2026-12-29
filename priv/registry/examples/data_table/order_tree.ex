defmodule MojaUI.Examples.DataTable.OrderTree do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "A tree in another order")

  def description,
    do:
      dgettext(
        "examples",
        "A task takes the ones under it along, and stays under its own parent."
      )

  def mount(socket),
    do: {:ok, assign(socket, table: TableQuery.new(branches: ["build"]), tasks: tasks())}

  def handle_event("branch", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.toggle_branch(&1, params))}

  def handle_event("order", params, socket),
    do: {:noreply, update(socket, :tasks, &TableQuery.reorder(&1, params, children: :tasks))}

  defp tasks do
    [
      task("prepare", dgettext("examples", "Prepare"), "Amina", [
        task("measure", dgettext("examples", "Measure the plot"), "Amina"),
        task("permit", dgettext("examples", "Get the permit"), "Baraka")
      ]),
      task("build", dgettext("examples", "Build"), "Baraka", [
        task("base", dgettext("examples", "Lay the base"), "Juma"),
        task("walls", dgettext("examples", "Walls"), "Juma"),
        task("roof", dgettext("examples", "Roof"), "Baraka")
      ]),
      task("open", dgettext("examples", "Open the shop"), "Neema")
    ]
  end

  defp task(id, name, who, tasks \\ []), do: %{id: id, name: name, who: who, tasks: tasks}

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="tasks"
        label={dgettext("examples", "Plan")}
        rows={@tasks}
        query={@table}
        children={:tasks}
        on_branch="branch"
        on_order="order"
        target={@myself}
      >
        <:col :let={t} label={dgettext("examples", "Task")}>{t.name}</:col>
        <:col :let={t} label={dgettext("examples", "Who")}>{t.who}</:col>
      </.data_table>
    </div>
    """
  end
end
