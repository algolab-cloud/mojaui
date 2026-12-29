defmodule MojaUI.Examples.ColorPicker.Inline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ColorPicker

  @impl true
  def title, do: dgettext("examples", "In the page, with opacity")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Every part at once. The last line says how text in this colour reads on white."
      )

  @impl true
  def tick?, do: true

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, value: "rgb(47 127 184 / 90%)", white: "#ffffff", tick: assigns[:tick] || 0)

    ~H"""
    <div id={@id} data-tick={@tick}>
      <.color_picker
        id="inline"
        value={@value}
        variant="inline"
        format="rgb"
        alpha
        contrast={@white}
        label={dgettext("examples", "Colour of the text")}
      />
    </div>
    """
  end
end
