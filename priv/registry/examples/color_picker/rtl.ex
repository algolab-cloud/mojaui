defmodule MojaUI.Examples.ColorPicker.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ColorPicker

  @value "#8a4fbf"

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The parts change sides. The area and the sliders keep their direction."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, value: @value)

    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="grid justify-items-start gap-6">
      <.color_picker id="rtl-colour" value={@value} label="لون الخلفية" />
      <.color_picker id="rtl-inline" value={@value} variant="inline" alpha label="لون الخط" />
    </div>
    """
  end
end
