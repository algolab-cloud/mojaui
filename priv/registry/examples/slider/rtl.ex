defmodule MojaUI.Examples.Slider.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Slider

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do: dgettext("examples", "The lowest value is on the right, and a drag follows the pointer.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="grid w-full max-w-sm gap-8">
      <.slider
        id={"#{@id}-volume"}
        name="volume"
        value={30}
        aria-label={dgettext("examples", "Volume")}
      />
      <.slider
        id={"#{@id}-price"}
        name="price"
        value={[10, 40]}
        aria-label={dgettext("examples", "Price")}
      />
    </div>
    """
  end
end
