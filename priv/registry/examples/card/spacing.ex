defmodule MojaUI.Examples.Card.Spacing do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Spacing")

  def description,
    do: dgettext("examples", "Padding and gap changed with classes, for a denser card.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6">
      <.card class="w-full max-w-xs gap-3 py-4">
        <.card_header class="px-4">
          <.card_title>{dgettext("examples", "Compact card")}</.card_title>
          <.card_description>{dgettext("examples", "Less space, more rows.")}</.card_description>
        </.card_header>
        <.card_content class="grid gap-1 px-4 text-sm">
          <p class="flex justify-between">
            <span>{dgettext("examples", "Open calls")}</span><span class="tabular-nums">12</span>
          </p>
          <p class="flex justify-between">
            <span>{dgettext("examples", "Missed calls")}</span><span class="tabular-nums">3</span>
          </p>
        </.card_content>
      </.card>
    </div>
    """
  end
end
