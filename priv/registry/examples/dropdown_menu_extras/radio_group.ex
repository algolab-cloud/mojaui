defmodule MojaUI.Examples.DropdownMenuExtras.RadioGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Radio items")

  def description,
    do: dgettext("examples", "One choice from a set, kept on the server.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, position: "bottom", changes: 0)}

  def handle_event("position", %{"group" => "position", "value" => value}, socket) do
    {:noreply, assign(socket, position: value, changes: socket.assigns.changes + 1)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.dropdown_menu id="position-menu">
        <.dropdown_menu_trigger>
          <.button variant="outline" id="position-menu-button">
            {dgettext("examples", "Open")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_label>{dgettext("examples", "Panel Position")}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_radio_group
            name="position"
            value="bottom"
            on_change="position"
            target={@myself}
          >
            <.dropdown_menu_radio_item value="top">
              {dgettext("examples", "Top")}
            </.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="bottom">
              {dgettext("examples", "Bottom")}
            </.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="right">
              {dgettext("examples", "Right")}
            </.dropdown_menu_radio_item>
          </.dropdown_menu_radio_group>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <p id="position-menu-chosen" class="text-sm text-muted-foreground" data-count={@changes}>
        {dgettext("examples", "Position: %{value}", value: @position)}
      </p>
    </div>
    """
  end
end
