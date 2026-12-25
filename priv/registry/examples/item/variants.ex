defmodule MojaUI.Examples.Item.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Variants")

  def description,
    do: dgettext("examples", "Default, outline and muted.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4">
      <.item
        :for={
          {variant, name, note} <- [
            {"default", dgettext("examples", "Default"),
             dgettext("examples", "No border, for lists inside a card.")},
            {"outline", dgettext("examples", "Outline"),
             dgettext("examples", "A border to set one row apart.")},
            {"muted", dgettext("examples", "Muted"),
             dgettext("examples", "A quiet fill for secondary content.")}
          ]
        }
        variant={variant}
      >
        <.item_content>
          <.item_title>{name}</.item_title>
          <.item_description>{note}</.item_description>
        </.item_content>
      </.item>
    </div>
    """
  end
end
