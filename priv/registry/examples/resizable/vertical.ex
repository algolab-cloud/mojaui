defmodule MojaUI.Examples.Resizable.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Resizable

  @impl true
  def title, do: dgettext("examples", "Vertical")

  @impl true
  def description,
    do: dgettext("examples", "Panels stacked with a line to drag up and down.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.resizable_panel_group
        id="resizable-vertical"
        orientation="vertical"
        class="h-[200px] max-w-md rounded-lg border"
      >
        <.resizable_panel id="resizable-vertical-header" default_size={25} min_size={10}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Header")}</span>
          </div>
        </.resizable_panel>
        <.resizable_handle with_handle />
        <.resizable_panel id="resizable-vertical-content" default_size={75} min_size={20}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Content")}</span>
          </div>
        </.resizable_panel>
      </.resizable_panel_group>
    </div>
    """
  end
end
