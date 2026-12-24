defmodule MojaUI.Examples.Card.Image do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Button
  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "With a picture")

  def description,
    do: dgettext("examples", "A picture at the top of the card, edge to edge.")

  # A small landscape drawn here, so the example needs no network.
  defp scene do
    svg =
      ~s|<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 90">| <>
        ~s|<rect width="160" height="90" fill="hsl(205 40% 82%)"/>| <>
        ~s|<circle cx="122" cy="24" r="12" fill="hsl(45 80% 85%)"/>| <>
        ~s|<path d="M0 90 48 36l34 36 24-22 54 40z" fill="hsl(150 25% 38%)"/></svg>|

    "data:image/svg+xml," <> URI.encode(svg, &URI.char_unreserved?/1)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.card class="w-full max-w-sm overflow-hidden pt-0">
        <img src={scene()} alt="" class="aspect-video w-full object-cover" />
        <.card_header>
          <.card_title>{dgettext("examples", "Field visit")}</.card_title>
          <.card_description>
            {dgettext("examples", "Saturday, 9:00, at the north site.")}
          </.card_description>
          <.card_action>
            <.badge variant="secondary">{dgettext("examples", "New")}</.badge>
          </.card_action>
        </.card_header>
        <.card_footer>
          <.button class="w-full">{dgettext("examples", "Join the visit")}</.button>
        </.card_footer>
      </.card>
    </div>
    """
  end
end
