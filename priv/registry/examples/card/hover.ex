defmodule MojaUI.Examples.Card.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "The first goes up a little, and a light follows the pointer on the second. The keyboard does the same."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-4 p-4 sm:grid-cols-2">
      <.card :for={hover <- ["lift", "light"]} id={"card-#{hover}"} hover={hover} size="sm">
        <.card_header>
          <.card_title href={"#card-#{hover}"}>
            {dgettext("examples", "Order placed and paid.")}
          </.card_title>
          <.card_description>{dgettext("examples", "Added to the main account")}</.card_description>
          <.card_action>
            <.icon_tile hover="tilt" variant="soft"><.icon name="package" /></.icon_tile>
          </.card_action>
        </.card_header>
      </.card>
    </div>
    """
  end
end
