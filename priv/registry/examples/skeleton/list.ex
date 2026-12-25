defmodule MojaUI.Examples.Skeleton.List do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "In a card")

  def description,
    do: dgettext("examples", "Rows with a round picture and two lines.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex p-6">
      <.card class="w-full max-w-sm" aria-busy="true">
        <.card_header>
          <.skeleton class="h-4 w-1/2" />
          <.skeleton class="h-4 w-3/4" />
        </.card_header>
        <.card_content class="grid gap-3">
          <.skeleton class="h-10 w-full" />
          <.skeleton class="h-10 w-full" />
          <.skeleton class="h-10 w-full" />
        </.card_content>
      </.card>
    </div>
    """
  end
end
