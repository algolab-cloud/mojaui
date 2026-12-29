defmodule MojaUI.Examples.ColorPicker.Formats do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ColorPicker

  @value "oklch(0.6 0.12 235)"

  @impl true
  def title, do: dgettext("examples", "Formats and sizes")

  @impl true
  def description,
    do:
      dgettext("examples", "One format takes the choice away. Paste a colour in any of the four.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, value: @value)

    ~H"""
    <div id={@id} class="flex flex-wrap items-start gap-8">
      <.color_picker
        id="only-oklch"
        value={@value}
        variant="inline"
        size="sm"
        format="oklch"
        formats={[]}
        label={dgettext("examples", "Small, only OKLCH")}
      />
      <.color_picker
        id="large"
        value={@value}
        variant="inline"
        size="lg"
        format="hsl"
        formats={~w(hex hsl)}
        parts={~w(area sliders text)}
        label={dgettext("examples", "Large, hex or HSL")}
      />
      <.color_picker
        id="off"
        value={@value}
        disabled
        label={dgettext("examples", "Disabled")}
      />
    </div>
    """
  end
end
