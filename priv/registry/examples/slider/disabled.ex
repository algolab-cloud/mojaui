defmodule MojaUI.Examples.Slider.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A slider that cannot be moved.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.slider
        id={"#{@id}-volume"}
        name="volume"
        value={40}
        disabled
        aria-label={dgettext("examples", "Volume, locked")}
      />
    </div>
    """
  end
end
