defmodule MojaUI.Examples.Card.Tones do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card

  def title, do: dgettext("examples", "A card that stands out")

  def description,
    do: dgettext("examples", "A coloured line for the one to notice. The words say why.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl gap-4 sm:grid-cols-3">
      <.card
        :for={
          {tone, title, text} <- [
            {"primary", dgettext("examples", "Monthly"), dgettext("examples", "Our suggestion")},
            {"success", dgettext("examples", "Payment"), dgettext("examples", "Paid")},
            {"destructive", dgettext("examples", "Upload stopped"), dgettext("examples", "Try again")}
          ]
        }
        tone={tone}
        size="sm"
        animate
      >
        <.card_header>
          <.card_title>{title}</.card_title>
          <.card_description>{text}</.card_description>
        </.card_header>
      </.card>
    </div>
    """
  end
end
