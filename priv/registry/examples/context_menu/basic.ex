defmodule MojaUI.Examples.ContextMenu.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "Right click, or long press, to open the menu.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that the menu stays open across server patches.
  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, chosen: nil, count: 0)}

  def handle_event("choose", %{"value" => value}, socket) do
    {:noreply, assign(socket, chosen: value, count: socket.assigns.count + 1)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4" data-tick={@tick}>
      <.context_menu id="page-menu">
        <.context_menu_trigger
          id="page-menu-area"
          class="flex h-[150px] w-[300px] items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_item on_select="choose" value="back" inset target={@myself}>
            {dgettext("examples", "Back")}
          </.context_menu_item>
          <.context_menu_item disabled inset>
            {dgettext("examples", "Forward")}
          </.context_menu_item>
          <.context_menu_item on_select="choose" value="reload" inset target={@myself}>
            {dgettext("examples", "Reload")}
          </.context_menu_item>
          <.context_menu_separator />
          <.context_menu_item on_select="choose" value="print" target={@myself}>
            {dgettext("examples", "Print")}
          </.context_menu_item>
        </.context_menu_content>
      </.context_menu>
      <p id="page-menu-chosen" class="text-sm text-muted-foreground" data-count={@count}>
        {if @chosen,
          do: dgettext("examples", "Chosen: %{value}", value: @chosen),
          else: dgettext("examples", "Nothing chosen yet")}
      </p>
    </div>
    """
  end
end
