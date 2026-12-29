defmodule MojaUI.Examples.Kanban.Columns do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Kanban
  import MojaUI.Components.Sortable, only: [reorder: 3]

  def title, do: dgettext("examples", "Columns that move and fold")

  def description,
    do:
      dgettext(
        "examples",
        "Take a column by its grip. A folded one still takes cards, and the plus adds one."
      )

  @impl true
  def update(assigns, socket),
    do:
      {:ok,
       socket
       |> assign(assigns)
       |> assign_new(:columns, &columns/0)
       |> assign_new(:next, fn -> 6 end)}

  defp columns do
    [
      column("new", dgettext("examples", "New"), "chart-1", [1, 2], false),
      column("called", dgettext("examples", "Called"), "chart-2", [3], false),
      column("quoted", dgettext("examples", "Quoted"), "chart-3", [4], false),
      column("lost", dgettext("examples", "Lost"), "muted", [5], true)
    ]
  end

  defp column(value, label, tone, numbers, collapsed) do
    %{
      value: value,
      label: label,
      tone: tone,
      collapsed: collapsed,
      cards: Enum.map(numbers, &card/1)
    }
  end

  defp card(n), do: %{value: n, label: dgettext("examples", "Customer %{number}", number: n)}

  @impl true
  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :columns, &move(&1, params))}

  def handle_event("move_column", params, socket),
    do: {:noreply, update(socket, :columns, &reorder(&1, params, :value))}

  def handle_event("fold", %{"value" => value, "open" => open}, socket),
    do: {:noreply, change(socket, value, &%{&1 | collapsed: !open})}

  def handle_event("add", %{"column" => value}, socket) do
    card = card(socket.assigns.next)

    {:noreply,
     socket |> change(value, &%{&1 | cards: &1.cards ++ [card]}) |> update(:next, &(&1 + 1))}
  end

  defp change(socket, value, fun) do
    update(socket, :columns, fn columns ->
      Enum.map(columns, &if(&1.value == value, do: fun.(&1), else: &1))
    end)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.kanban
        id="sales"
        label={dgettext("examples", "Customers")}
        columns={@columns}
        column_width="sm"
        on_change="move"
        on_column_change="move_column"
        on_open_change="fold"
        target={@myself}
      >
        <:card :let={card}>{card.label}</:card>
        <:column_action :let={column}>
          <.button
            variant="ghost"
            size="icon-sm"
            phx-click="add"
            phx-value-column={column.value}
            phx-target={@myself}
            label={dgettext("examples", "Add to %{name}", name: column.label)}
          >
            <.icon name="plus" />
          </.button>
        </:column_action>
      </.kanban>
    </div>
    """
  end
end
