defmodule MojaUI.Examples.Slider.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "Slider")

  def description,
    do: dgettext("examples", "Pick a value by dragging, with or without steps.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.slider
        id={"#{@id}-volume"}
        name="volume"
        value={50}
        min={0}
        max={100}
        step={1}
        aria-label={dgettext("examples", "Volume")}
      />
      <.slider
        id={"#{@id}-steps"}
        name="steps"
        value={25}
        min={0}
        max={100}
        step={25}
        aria-label={dgettext("examples", "Brightness, in steps of 25")}
      />
    </div>
    """
  end
end
