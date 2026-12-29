defmodule MojaUI.Examples.Card.Deck do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "A deck of cards")

  def description,
    do: dgettext("examples", "Two edges behind the card say that more follow.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6 pb-10">
      <div class="relative w-full max-w-sm">
        <div aria-hidden="true" class="absolute inset-x-6 -bottom-4 h-12 rounded-xl border bg-card">
        </div>
        <div aria-hidden="true" class="absolute inset-x-3 -bottom-2 h-12 rounded-xl border bg-card">
        </div>
        <.card class="relative">
          <.card_header>
            <.card_title>{dgettext("examples", "Approve a payment")}</.card_title>
            <.card_description>{dgettext("examples", "1 of 3 waiting for you")}</.card_description>
          </.card_header>
          <.card_content>
            <p class="text-2xl font-semibold tabular-nums">{"TZS 350,000"}</p>
          </.card_content>
          <.card_footer class="gap-2">
            <.button>{dgettext("examples", "Approve")}</.button>
            <.button variant="outline">{dgettext("examples", "Later")}</.button>
          </.card_footer>
        </.card>
      </div>
    </div>
    """
  end
end
