defmodule MojaUI.Examples.Card.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The header action moves to the left.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex w-full justify-center p-6">
      <.card class="w-full max-w-sm">
        <.card_header>
          <.card_title>{dgettext("examples", "Balance")}</.card_title>
          <.card_description>{dgettext("examples", "Owed on the account")}</.card_description>
          <.card_action>
            <.button variant="link">{dgettext("examples", "Details")}</.button>
          </.card_action>
        </.card_header>
        <.card_content class="text-2xl font-semibold">{"TZS 1,240,000"}</.card_content>
      </.card>
    </div>
    """
  end
end
