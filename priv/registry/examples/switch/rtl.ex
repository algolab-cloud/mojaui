defmodule MojaUI.Examples.Switch.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The knob moves towards the left when on.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex items-center gap-2">
      <.switch id={"#{@id}-on"} name="on_ar" checked />
      <.label for={"#{@id}-on"}>{"تنبيهات الرسائل"}</.label>
    </div>
    """
  end
end
