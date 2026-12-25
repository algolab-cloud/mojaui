defmodule MojaUI.Examples.Resizable.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Resizable

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do: dgettext("examples", "Dragging and arrow keys follow the reading direction.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="p-6">
      <.resizable_panel_group id="resizable-rtl" class="h-[200px] max-w-md rounded-lg border">
        <.resizable_panel id="resizable-rtl-one" default_size={30} min_size={10}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "One")}</span>
          </div>
        </.resizable_panel>
        <.resizable_handle with_handle />
        <.resizable_panel id="resizable-rtl-two" default_size={70}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Two")}</span>
          </div>
        </.resizable_panel>
      </.resizable_panel_group>
    </div>
    """
  end
end
