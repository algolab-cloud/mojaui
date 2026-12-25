defmodule MojaUI.Examples.DropdownMenu.RadioIcons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Radio group with icons")

  def description,
    do: dgettext("examples", "The same set with an icon each.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, sort: "newest")}

  def handle_event("sort", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :sort, value)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.dropdown_menu id="menu-radio-icons">
        <.dropdown_menu_trigger>
          <.button variant="outline">{dgettext("examples", "Order")}</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-52">
          <.dropdown_menu_label>{dgettext("examples", "Sort by")}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_radio_group name="sort" value={@sort} on_change="sort" target={@myself}>
            <.dropdown_menu_radio_item value="newest">
              <.icon name="arrow-down" />{dgettext("examples", "Newest first")}
            </.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="oldest">
              <.icon name="arrow-up" />{dgettext("examples", "Oldest first")}
            </.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="name">
              <.icon name="arrow-up-down" />{dgettext("examples", "Name")}
            </.dropdown_menu_radio_item>
          </.dropdown_menu_radio_group>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
