defmodule MojaUI.Examples.Resizable.WithHandle do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Resizable

  @impl true
  def title, do: dgettext("examples", "With a grip")

  @impl true
  def description,
    do: dgettext("examples", "A visible grip on the line.")

  # The page re-renders every second, so the sizes and the handle's values that
  # the hook sets show that a server patch does not reset them.
  @impl true
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="p-6">
      <.resizable_panel_group id="resizable-grip" class="min-h-[200px] max-w-md rounded-lg border">
        <.resizable_panel id="resizable-grip-sidebar" default_size={30} min_size={20} max_size={60}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Sidebar")}</span>
          </div>
        </.resizable_panel>
        <.resizable_handle with_handle />
        <.resizable_panel id="resizable-grip-content" default_size={70}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Content")}</span>
          </div>
        </.resizable_panel>
      </.resizable_panel_group>
    </div>
    """
  end
end
