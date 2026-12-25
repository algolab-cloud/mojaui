defmodule MojaUI.Examples.Card.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "A header, content and footer around a small form.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex p-6">
      <.card class="w-full max-w-sm">
        <.card_header>
          <.card_title>{dgettext("examples", "Balance")}</.card_title>
          <.card_description>
            {dgettext("examples", "Outstanding on the main account")}
          </.card_description>
        </.card_header>
        <.card_content>
          <p class="text-2xl font-semibold tabular-nums">{"TZS 1,240,000"}</p>
        </.card_content>
        <.card_footer class="gap-2">
          <.button>{dgettext("examples", "Pay now")}</.button>
          <.button variant="outline">{dgettext("examples", "Statement")}</.button>
        </.card_footer>
      </.card>
    </div>
    """
  end
end
