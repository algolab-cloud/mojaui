defmodule MojaUI.Examples.Slider.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Slider

  @impl true
  def title, do: dgettext("examples", "Vertical")

  @impl true
  def description,
    do: dgettext("examples", "The lowest value is at the bottom. One handle or several.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center gap-10">
      <.slider
        id={"#{@id}-low"}
        name="low"
        value={60}
        orientation="vertical"
        aria-label={dgettext("examples", "Low tones")}
      />
      <.slider
        id={"#{@id}-high"}
        name="high"
        value={30}
        orientation="vertical"
        aria-label={dgettext("examples", "High tones")}
      />
      <.slider
        id={"#{@id}-heat"}
        name="heat"
        value={[25, 75]}
        orientation="vertical"
        aria-label={dgettext("examples", "Temperature")}
      />
    </div>
    """
  end
end
