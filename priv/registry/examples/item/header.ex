defmodule MojaUI.Examples.Item.Header do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Header and footer")

  def description,
    do: dgettext("examples", "A full-width row above or below the main content.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4 sm:grid-cols-2">
      <.item
        :for={
          {name, state, note} <- [
            {dgettext("examples", "Morning round"), dgettext("examples", "On the way"),
             dgettext("examples", "6 stops, 2 left")},
            {dgettext("examples", "Evening round"), dgettext("examples", "Planned"),
             dgettext("examples", "4 stops")}
          ]
        }
        variant="outline"
      >
        <.item_header>
          <.badge variant="secondary">{state}</.badge>
        </.item_header>
        <.item_content>
          <.item_title>{name}</.item_title>
        </.item_content>
        <.item_footer><span class="text-sm text-muted-foreground">{note}</span></.item_footer>
      </.item>
    </div>
    """
  end
end
