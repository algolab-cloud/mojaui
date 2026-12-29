defmodule MojaUI.Examples.Kanban.Compact do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kanban

  def title, do: dgettext("examples", "Close together")

  def description,
    do:
      dgettext(
        "examples",
        "Small cards with a grip, columns that scroll, a line for the new place and a sum below."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:columns, fn ->
       [
         column("open", dgettext("examples", "Open"), 1..12),
         column("sent", dgettext("examples", "Sent"), 13..16),
         column("paid", dgettext("examples", "Paid"), 17..19)
       ]
     end)}
  end

  defp column(value, label, numbers) do
    cards =
      for n <- numbers,
          do: %{
            value: n,
            label: dgettext("examples", "Invoice %{number}", number: 100 + n),
            sum: n * 25
          }

    %{value: value, label: label, cards: cards}
  end

  @impl true
  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :columns, &move(&1, params))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.kanban
        id="invoices"
        label={dgettext("examples", "Invoices")}
        columns={@columns}
        size="sm"
        column_width="sm"
        handle="start"
        indicator="line"
        list_class="max-h-64"
        on_change="move"
        target={@myself}
      >
        <:card :let={card}>
          <span class="flex justify-between gap-2">
            <span class="truncate">{card.label}</span>
            <span class="text-muted-foreground tabular-nums">{card.sum}</span>
          </span>
        </:card>
        <:column_footer :let={column}>
          <p class="flex justify-between border-t px-1 pt-2 text-xs text-muted-foreground tabular-nums">
            <span>{dgettext("examples", "Total")}</span>
            <span>{column.cards |> Enum.map(& &1.sum) |> Enum.sum()}</span>
          </p>
        </:column_footer>
      </.kanban>
    </div>
    """
  end
end
