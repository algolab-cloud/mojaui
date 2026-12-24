defmodule MojaUI.Examples.Meter.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Meter

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The bar fills from the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="grid w-full max-w-sm gap-2">
      <p class="text-sm">{"مساحة التخزين"}</p>
      <.meter id={"#{@id}-meter"} value={6} max={10} label="مساحة التخزين" />
    </div>
    """
  end
end
