defmodule MojaUI.Examples.Slider.Marks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Slider

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Marks, bubble, sizes and tones")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Marks with a text under them, the number at the handle, three sizes and four colours."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8 px-4">
      <div class="grid gap-3">
        <.label for={"#{@id}-battery"}>{dgettext("examples", "Battery limit")}</.label>
        <.slider
          id={"#{@id}-battery"}
          name="battery"
          value={75}
          step={25}
          size="lg"
          tone="success"
          bubble="always"
          suffix="%"
          marks={[{0, "0%"}, {25, nil}, {50, "50%"}, {75, nil}, {100, "100%"}]}
        />
      </div>
      <div class="grid gap-3">
        <.label for={"#{@id}-volume"}>{dgettext("examples", "Volume")}</.label>
        <.slider id={"#{@id}-volume"} name="volume" value={30} size="sm" bubble="active" />
      </div>
    </div>
    """
  end
end
