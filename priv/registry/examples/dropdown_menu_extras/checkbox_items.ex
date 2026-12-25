defmodule MojaUI.Examples.DropdownMenuExtras.CheckboxItems do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Checkbox items")

  def description,
    do: dgettext("examples", "Items that switch something on and off.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that the menu stays open across server patches.
  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, last: nil, changes: 0)}

  def handle_event("toggle", %{"item" => item, "checked" => checked}, socket) do
    {:noreply, assign(socket, last: {item, checked}, changes: socket.assigns.changes + 1)}
  end

  defp state_text(true), do: dgettext("examples", "on")
  defp state_text(false), do: dgettext("examples", "off")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4" data-tick={@tick}>
      <.dropdown_menu id="view-menu">
        <.dropdown_menu_trigger>
          <.button variant="outline" id="view-menu-button">
            {dgettext("examples", "Open")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_label>{dgettext("examples", "Appearance")}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_checkbox_item
            value="status_bar"
            checked
            on_change="toggle"
            target={@myself}
          >
            {dgettext("examples", "Status Bar")}
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_checkbox_item value="activity_bar" disabled>
            {dgettext("examples", "Activity Bar")}
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_checkbox_item value="panel" on_change="toggle" target={@myself}>
            {dgettext("examples", "Panel")}
          </.dropdown_menu_checkbox_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <p id="view-menu-last" class="text-sm text-muted-foreground" data-count={@changes}>
        {if @last,
          do:
            dgettext("examples", "%{item} is %{state}",
              item: elem(@last, 0),
              state: state_text(elem(@last, 1))
            ),
          else: dgettext("examples", "Nothing changed yet")}
      </p>
    </div>
    """
  end
end
