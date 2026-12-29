defmodule MojaUI.Examples.DataTable.Plan do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.CellChart
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "A plan as a tree")

  def description,
    do:
      dgettext(
        "examples",
        "Tasks under tasks, in the same columns. Choosing a task chooses the ones under it."
      )

  def mount(socket),
    do: {:ok, assign(socket, table: TableQuery.new(branches: ["build", "walls"]), moved: nil)}

  def handle_event("branch", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.toggle_branch(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  def handle_event("move", _params, socket) do
    count = length(TableQuery.selected(socket.assigns.table))

    {:noreply,
     socket |> assign(moved: count) |> update(:table, &TableQuery.select(&1, %{"none" => ""}))}
  end

  defp tasks do
    [
      task(
        "prepare",
        dgettext("examples", "Prepare"),
        "Amina",
        ~D[2026-02-02],
        ~D[2026-02-13],
        100,
        [
          task(
            "measure",
            dgettext("examples", "Measure the plot"),
            "Amina",
            ~D[2026-02-02],
            ~D[2026-02-04],
            100
          ),
          task(
            "permit",
            dgettext("examples", "Get the permit"),
            "Baraka",
            ~D[2026-02-05],
            ~D[2026-02-13],
            100
          )
        ]
      ),
      task("build", dgettext("examples", "Build"), "Baraka", ~D[2026-02-16], ~D[2026-04-24], 45, [
        task(
          "base",
          dgettext("examples", "Lay the base"),
          "Juma",
          ~D[2026-02-16],
          ~D[2026-02-27],
          100
        ),
        task("walls", dgettext("examples", "Walls"), "Juma", ~D[2026-03-02], ~D[2026-03-27], 50, [
          task(
            "bricks",
            dgettext("examples", "Order bricks"),
            "Neema",
            ~D[2026-03-02],
            ~D[2026-03-04],
            100
          ),
          task(
            "lay",
            dgettext("examples", "Lay bricks"),
            "Juma",
            ~D[2026-03-05],
            ~D[2026-03-27],
            25
          )
        ]),
        task("roof", dgettext("examples", "Roof"), "Baraka", ~D[2026-03-30], ~D[2026-04-24], 0)
      ]),
      task(
        "open",
        dgettext("examples", "Open the shop"),
        "Neema",
        ~D[2026-05-04],
        ~D[2026-05-04],
        0
      )
    ]
  end

  defp task(id, name, who, from, to, done, tasks \\ []),
    do: %{id: id, name: name, who: who, from: from, to: to, done: done, tasks: tasks}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <.data_table
        id="plan"
        label={dgettext("examples", "Plan")}
        rows={tasks()}
        query={@table}
        children={:tasks}
        on_branch="branch"
        on_select="select"
        target={@myself}
      >
        <:col :let={t} label={dgettext("examples", "Task")}>{t.name}</:col>
        <:col :let={t} label={dgettext("examples", "Who")}>{t.who}</:col>
        <:col :let={t} label={dgettext("examples", "Start")}>
          {Calendar.strftime(t.from, "%d/%m")}
        </:col>
        <:col :let={t} label={dgettext("examples", "End")}>{Calendar.strftime(t.to, "%d/%m")}</:col>
        <:col :let={t} label={dgettext("examples", "Done")}><.cell_ring value={t.done} /></:col>
        <:bulk>
          <.button
            size="sm"
            variant="outline"
            phx-click={JS.push("move") |> JS.focus(to: "#plan-select-all")}
            phx-target={@myself}
          >
            {dgettext("examples", "One week later")}
          </.button>
        </:bulk>
      </.data_table>
      <p id="plan-moved" role="status" class="text-sm text-muted-foreground">
        {if @moved, do: dgettext("examples", "Tasks moved: %{count}", count: @moved)}
      </p>
    </div>
    """
  end
end
