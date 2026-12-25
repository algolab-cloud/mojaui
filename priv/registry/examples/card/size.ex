defmodule MojaUI.Examples.Card.Size do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Small card")

  def description,
    do: dgettext("examples", "Less space and a smaller title, for a page with many cards.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6">
      <.card size="sm" class="w-full max-w-xs">
        <.card_header>
          <.card_title>{dgettext("examples", "Small card")}</.card_title>
          <.card_description>
            {dgettext("examples", "The same parts, closer together.")}
          </.card_description>
        </.card_header>
        <.card_content class="text-sm">
          {dgettext("examples", "Use it where several cards share a row.")}
        </.card_content>
        <.card_footer>
          <.button variant="outline" size="sm" class="w-full">{dgettext("examples", "Open")}</.button>
        </.card_footer>
      </.card>
    </div>
    """
  end
end
