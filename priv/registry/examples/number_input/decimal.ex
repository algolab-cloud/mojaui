defmodule MojaUI.Examples.NumberInput.Decimal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NumberInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Decimal step")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A step smaller than one for weights and prices.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-2">
      <.label for={"#{@id}-rating"}>{dgettext("examples", "Rating")}</.label>
      <.number_input id={"#{@id}-rating"} name="rating" value={2.5} min={0} max={5} step={0.5} />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Steps of 0.5, from 0 to 5.")}
      </p>
    </div>
    """
  end
end
