defmodule MojaUI.Examples.NumberInput.MinMax do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NumberInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Minimum and maximum")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The buttons stop at the lowest and highest value.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-guests"}>{dgettext("examples", "Guests")}</.label>
        <.number_input id={"#{@id}-guests"} name="guests" value={5} min={0} max={10} step={1} />
        <p class="text-sm text-muted-foreground">{dgettext("examples", "From 0 to 10.")}</p>
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-rooms"}>{dgettext("examples", "Rooms")}</.label>
        <.number_input id={"#{@id}-rooms"} name="rooms" value={1} min={1} max={3} />
        <p class="text-sm text-muted-foreground">{dgettext("examples", "From 1 to 3.")}</p>
      </div>
    </div>
    """
  end
end
