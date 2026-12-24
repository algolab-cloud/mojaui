defmodule MojaUI.Examples.DropdownMenuExtras.SubMenu do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Sub-menus")

  def description,
    do: dgettext("examples", "Menus inside a menu.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that the menu and its open sub-menu stay open across server patches.
  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, chosen: nil, count: 0)}

  def handle_event("choose", %{"value" => value}, socket) do
    {:noreply, assign(socket, chosen: value, count: socket.assigns.count + 1)}
  end

  # Shortcut hints are key symbols, the same in every language, so they are
  # not translated.
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4" data-tick={@tick}>
      <.dropdown_menu id="tools-menu">
        <.dropdown_menu_trigger>
          <.button variant="outline" id="tools-menu-button">
            {dgettext("examples", "Open")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_item on_select="choose" value="new_tab" target={@myself}>
            {dgettext("examples", "New Tab")}
            <.dropdown_menu_shortcut>{"⌘T"}</.dropdown_menu_shortcut>
          </.dropdown_menu_item>
          <.dropdown_menu_item on_select="choose" value="new_window" target={@myself}>
            {dgettext("examples", "New Window")}
            <.dropdown_menu_shortcut>{"⌘N"}</.dropdown_menu_shortcut>
          </.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_sub>
            <.dropdown_menu_sub_trigger>
              {dgettext("examples", "More Tools")}
            </.dropdown_menu_sub_trigger>
            <.dropdown_menu_sub_content class="w-52">
              <.dropdown_menu_item on_select="choose" value="save_page" target={@myself}>
                {dgettext("examples", "Save Page...")}
                <.dropdown_menu_shortcut>{"⌘S"}</.dropdown_menu_shortcut>
              </.dropdown_menu_item>
              <.dropdown_menu_item on_select="choose" value="shortcut" target={@myself}>
                {dgettext("examples", "Create Shortcut...")}
              </.dropdown_menu_item>
              <.dropdown_menu_separator />
              <.dropdown_menu_sub>
                <.dropdown_menu_sub_trigger>
                  {dgettext("examples", "Developer")}
                </.dropdown_menu_sub_trigger>
                <.dropdown_menu_sub_content>
                  <.dropdown_menu_item on_select="choose" value="inspect" target={@myself}>
                    {dgettext("examples", "Inspect")}
                  </.dropdown_menu_item>
                  <.dropdown_menu_item on_select="choose" value="console" target={@myself}>
                    {dgettext("examples", "Console")}
                  </.dropdown_menu_item>
                </.dropdown_menu_sub_content>
              </.dropdown_menu_sub>
            </.dropdown_menu_sub_content>
          </.dropdown_menu_sub>
          <.dropdown_menu_separator />
          <.dropdown_menu_item on_select="choose" value="settings" target={@myself}>
            {dgettext("examples", "Settings")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <p id="tools-menu-chosen" class="text-sm text-muted-foreground" data-count={@count}>
        {if @chosen,
          do: dgettext("examples", "Chosen: %{value}", value: @chosen),
          else: dgettext("examples", "Nothing chosen yet")}
      </p>
    </div>
    """
  end
end
