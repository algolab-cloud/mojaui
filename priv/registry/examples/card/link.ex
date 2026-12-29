defmodule MojaUI.Examples.Card.Link do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "A card that is a link")

  def description,
    do:
      dgettext(
        "examples",
        "The link of the title covers the card, and the button stays above it."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-4 sm:grid-cols-2">
      <.card :for={n <- [1042, 1043]} interactive size="sm">
        <.card_header>
          <.card_title href={"#order-#{n}"}>
            {dgettext("examples", "Order %{number}", number: n)}
          </.card_title>
          <.card_description>{dgettext("examples", "Order placed and paid.")}</.card_description>
          <.card_action>
            <.button size="sm" variant="outline">{dgettext("examples", "Track")}</.button>
          </.card_action>
        </.card_header>
      </.card>
    </div>
    """
  end
end
