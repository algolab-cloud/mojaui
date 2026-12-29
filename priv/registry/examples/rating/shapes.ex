defmodule MojaUI.Examples.Rating.Shapes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Rating

  def title, do: dgettext("examples", "Hearts")

  def description,
    do: dgettext("examples", "Another icon in place of the star.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-1">
      <span class="text-sm font-medium">{dgettext("examples", "How much did you like it?")}</span>
      <.rating
        id={"#{@id}-heart"}
        name="heart"
        icon="heart"
        value={3}
        clearable
        label={dgettext("examples", "How much did you like it?")}
      />
    </div>
    """
  end
end
