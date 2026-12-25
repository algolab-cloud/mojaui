defmodule MojaUI.Examples.Card.Plain do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Content only")

  def description,
    do: dgettext("examples", "A card with content alone.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap gap-4 p-6">
      <.card class="w-56">
        <.card_content>
          <p class="text-sm text-muted-foreground">{dgettext("examples", "Sales today")}</p>
          <p class="text-2xl font-semibold tabular-nums">128</p>
        </.card_content>
      </.card>
      <.card class="w-56">
        <.card_content>
          <p class="text-sm text-muted-foreground">{dgettext("examples", "Open invoices")}</p>
          <p class="text-2xl font-semibold tabular-nums">14</p>
        </.card_content>
      </.card>
    </div>
    """
  end
end
