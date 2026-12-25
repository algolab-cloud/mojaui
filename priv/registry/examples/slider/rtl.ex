defmodule MojaUI.Examples.Slider.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The low end is on the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-sm">
      <.slider id={"#{@id}-volume"} name="volume_ar" value={70} aria-label="مستوى الصوت" />
    </div>
    """
  end
end
