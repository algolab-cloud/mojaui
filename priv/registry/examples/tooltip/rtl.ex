defmodule MojaUI.Examples.Tooltip.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Tooltip

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The words are read from the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex justify-center p-12">
      <.tooltip id={"#{@id}-tip"}>
        <.tooltip_trigger><.button variant="outline">{"مرر هنا"}</.button></.tooltip_trigger>
        <.tooltip_content>{"إضافة إلى القائمة"}</.tooltip_content>
      </.tooltip>
    </div>
    """
  end
end
