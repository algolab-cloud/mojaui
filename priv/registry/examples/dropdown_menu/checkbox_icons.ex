defmodule MojaUI.Examples.DropdownMenu.CheckboxIcons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Checkboxes with icons")

  def description,
    do: dgettext("examples", "The same choices with an icon each.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, shown: ["status"])}

  def handle_event("show", %{"value" => value, "checked" => checked}, socket) do
    shown = List.delete(socket.assigns.shown, value)

    {:noreply,
     assign(socket, :shown, if(checked in [true, "true"], do: [value | shown], else: shown))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.dropdown_menu id="menu-checkbox-icons">
        <.dropdown_menu_trigger>
          <.button variant="outline">{dgettext("examples", "Panels")}</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-52">
          <.dropdown_menu_label>{dgettext("examples", "Show")}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_checkbox_item
            value="status"
            checked={"status" in @shown}
            on_change="show"
            target={@myself}
          >
            <.icon name="info" />{dgettext("examples", "Status bar")}
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_checkbox_item
            value="activity"
            checked={"activity" in @shown}
            on_change="show"
            target={@myself}
          >
            <.icon name="phone" />{dgettext("examples", "Activity")}
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_checkbox_item
            value="panel"
            checked={"panel" in @shown}
            on_change="show"
            target={@myself}
          >
            <.icon name="panel-left" />{dgettext("examples", "Side panel")}
          </.dropdown_menu_checkbox_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
