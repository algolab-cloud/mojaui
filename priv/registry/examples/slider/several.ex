defmodule MojaUI.Examples.Slider.Several do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Slider

  @impl true
  def title, do: dgettext("examples", "Several handles")

  @impl true
  def description,
    do:
      dgettext("examples", "One handle for each number in the list, each with a name of its own.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.slider
        id={"#{@id}-levels"}
        name="levels"
        value={[15, 40, 80]}
        aria-label={dgettext("examples", "Stock levels")}
        labels={[
          dgettext("examples", "Order again"),
          dgettext("examples", "Enough"),
          dgettext("examples", "Too much")
        ]}
      />
    </div>
    """
  end
end
