defmodule MojaUI.Examples.DropdownMenuExtras.ServerState do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "State set by the server")

  def description,
    do: dgettext("examples", "The server changes what is ticked while the menu is in use.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that the menu, with its server-set state, stays open across patches.
  def tick?, do: true

  def mount(socket),
    do: {:ok, assign(socket, tick: 0, ruler: false, theme: "system", changes: 0)}

  def handle_event("ruler", %{"checked" => checked}, socket) do
    {:noreply, assign(socket, ruler: checked, changes: socket.assigns.changes + 1)}
  end

  def handle_event("theme", %{"value" => value}, socket) do
    {:noreply, assign(socket, theme: value, changes: socket.assigns.changes + 1)}
  end

  # The server changes the state itself: no change event comes back.
  def handle_event("set", %{"ruler" => ruler, "theme" => theme}, socket) do
    {:noreply, assign(socket, ruler: ruler == "true", theme: theme)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4" data-tick={@tick}>
      <.dropdown_menu
        id="server-menu"
        {dropdown_menu_state(checked: %{"ruler" => @ruler}, values: %{"theme" => @theme})}
      >
        <.dropdown_menu_trigger>
          <.button variant="outline" id="server-menu-button">
            {dgettext("examples", "View")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_checkbox_item
            value="ruler"
            checked={@ruler}
            on_change="ruler"
            target={@myself}
          >
            {dgettext("examples", "Show Ruler")}
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_label>{dgettext("examples", "Theme")}</.dropdown_menu_label>
          <.dropdown_menu_radio_group
            name="theme"
            value={@theme}
            on_change="theme"
            target={@myself}
          >
            <.dropdown_menu_radio_item value="light">
              {dgettext("examples", "Light")}
            </.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="dark">
              {dgettext("examples", "Dark")}
            </.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="system">
              {dgettext("examples", "System")}
            </.dropdown_menu_radio_item>
          </.dropdown_menu_radio_group>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <div class="flex flex-wrap gap-2">
        <.button
          id="server-set-on"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-ruler="true"
          phx-value-theme="dark"
          phx-target={@myself}
        >
          {dgettext("examples", "Ruler on, theme dark")}
        </.button>
        <.button
          id="server-set-off"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-ruler="false"
          phx-value-theme="light"
          phx-target={@myself}
        >
          {dgettext("examples", "Ruler off, theme light")}
        </.button>
      </div>
      <p id="server-state" class="text-sm text-muted-foreground">
        {dgettext("examples", "Ruler: %{ruler}, theme: %{theme}",
          ruler: to_string(@ruler),
          theme: @theme
        )}
      </p>
      <p id="server-changes" class="text-sm text-muted-foreground" data-count={@changes}>
        {dgettext("examples", "Changes made in the menu: %{count}", count: @changes)}
      </p>
    </div>
    """
  end
end
