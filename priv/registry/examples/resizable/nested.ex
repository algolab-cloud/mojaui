defmodule MojaUI.Examples.Resizable.Nested do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Resizable

  @impl true
  def title, do: dgettext("examples", "Nested")

  @impl true
  def description,
    do: dgettext("examples", "A group inside a panel makes three areas.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.resizable_panel_group id="resizable-nested" class="min-h-[200px] max-w-md rounded-lg border">
        <.resizable_panel id="resizable-nested-one" default_size={50}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "One")}</span>
          </div>
        </.resizable_panel>
        <.resizable_handle />
        <.resizable_panel id="resizable-nested-right" default_size={50}>
          <.resizable_panel_group id="resizable-nested-inner" orientation="vertical">
            <.resizable_panel id="resizable-nested-two" default_size={25}>
              <div class="flex h-full items-center justify-center p-6">
                <span class="font-semibold">{dgettext("examples", "Two")}</span>
              </div>
            </.resizable_panel>
            <.resizable_handle />
            <.resizable_panel id="resizable-nested-three" default_size={75}>
              <div class="flex h-full items-center justify-center p-6">
                <span class="font-semibold">{dgettext("examples", "Three")}</span>
              </div>
            </.resizable_panel>
          </.resizable_panel_group>
        </.resizable_panel>
      </.resizable_panel_group>
    </div>
    """
  end
end
