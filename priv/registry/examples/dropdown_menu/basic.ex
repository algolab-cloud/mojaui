defmodule MojaUI.Examples.DropdownMenu.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "Groups, labels, shortcuts and a disabled item.")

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
      <.dropdown_menu id="basic-menu">
        <.dropdown_menu_trigger>
          <.button variant="outline" id="basic-menu-button">
            {dgettext("examples", "Open")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_label>{dgettext("examples", "My Account")}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_item on_select="choose" value="profile" target={@myself}>
            {dgettext("examples", "Profile")}
          </.dropdown_menu_item>
          <.dropdown_menu_item on_select="choose" value="billing" target={@myself}>
            {dgettext("examples", "Billing")}
          </.dropdown_menu_item>
          <.dropdown_menu_item on_select="choose" value="team" target={@myself}>
            {dgettext("examples", "Team")}
          </.dropdown_menu_item>
          <.dropdown_menu_item on_select="choose" value="subscription" target={@myself}>
            {dgettext("examples", "Subscription")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <p id="basic-menu-chosen" class="text-sm text-muted-foreground" data-count={@count}>
        {if @chosen,
          do: dgettext("examples", "Chosen: %{value}", value: @chosen),
          else: dgettext("examples", "Nothing chosen yet")}
      </p>
    </div>
    """
  end
end
