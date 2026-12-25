defmodule MojaUI.Examples.Menubar.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Menubar

  @impl true
  def title, do: dgettext("examples", "File and Edit")

  @impl true
  def description,
    do: dgettext("examples", "A bar of menus with shortcuts and submenus, as in a desktop app.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that an open menu stays open across server patches.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, chosen: nil, count: 0)}

  @impl true
  def handle_event("choose", %{"value" => value}, socket) do
    {:noreply, assign(socket, chosen: value, count: socket.assigns.count + 1)}
  end

  # Shortcut hints are key symbols, the same in every language, so they are
  # not translated.
  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4" data-tick={@tick}>
      <.menubar id="app-bar" label={dgettext("examples", "Application")} class="w-fit">
        <.menubar_menu>
          <.menubar_trigger id="app-bar-file">{dgettext("examples", "File")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_item on_select="choose" value="new_tab" target={@myself}>
              {dgettext("examples", "New Tab")}
              <.menubar_shortcut>{"⌘T"}</.menubar_shortcut>
            </.menubar_item>
            <.menubar_item on_select="choose" value="new_window" target={@myself}>
              {dgettext("examples", "New Window")}
              <.menubar_shortcut>{"⌘N"}</.menubar_shortcut>
            </.menubar_item>
            <.menubar_item disabled>{dgettext("examples", "New Incognito Window")}</.menubar_item>
            <.menubar_separator />
            <.menubar_sub>
              <.menubar_sub_trigger>{dgettext("examples", "Share")}</.menubar_sub_trigger>
              <.menubar_sub_content>
                <.menubar_item on_select="choose" value="email" target={@myself}>
                  {dgettext("examples", "Email link")}
                </.menubar_item>
                <.menubar_item on_select="choose" value="messages" target={@myself}>
                  {dgettext("examples", "Messages")}
                </.menubar_item>
                <.menubar_item on_select="choose" value="notes" target={@myself}>
                  {dgettext("examples", "Notes")}
                </.menubar_item>
              </.menubar_sub_content>
            </.menubar_sub>
            <.menubar_separator />
            <.menubar_item on_select="choose" value="print" target={@myself}>
              {dgettext("examples", "Print...")}
              <.menubar_shortcut>{"⌘P"}</.menubar_shortcut>
            </.menubar_item>
          </.menubar_content>
        </.menubar_menu>
        <.menubar_menu>
          <.menubar_trigger id="app-bar-edit">{dgettext("examples", "Edit")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_item on_select="choose" value="undo" target={@myself}>
              {dgettext("examples", "Undo")}
              <.menubar_shortcut>{"⌘Z"}</.menubar_shortcut>
            </.menubar_item>
            <.menubar_item on_select="choose" value="redo" target={@myself}>
              {dgettext("examples", "Redo")}
              <.menubar_shortcut>{"⇧⌘Z"}</.menubar_shortcut>
            </.menubar_item>
            <.menubar_separator />
            <.menubar_sub>
              <.menubar_sub_trigger>{dgettext("examples", "Find")}</.menubar_sub_trigger>
              <.menubar_sub_content>
                <.menubar_item on_select="choose" value="search_web" target={@myself}>
                  {dgettext("examples", "Search the web")}
                </.menubar_item>
                <.menubar_separator />
                <.menubar_item on_select="choose" value="find" target={@myself}>
                  {dgettext("examples", "Find...")}
                </.menubar_item>
                <.menubar_item on_select="choose" value="find_next" target={@myself}>
                  {dgettext("examples", "Find Next")}
                </.menubar_item>
              </.menubar_sub_content>
            </.menubar_sub>
            <.menubar_separator />
            <.menubar_item on_select="choose" value="cut" target={@myself}>
              {dgettext("examples", "Cut")}
            </.menubar_item>
            <.menubar_item on_select="choose" value="copy" target={@myself}>
              {dgettext("examples", "Copy")}
            </.menubar_item>
            <.menubar_item on_select="choose" value="paste" target={@myself}>
              {dgettext("examples", "Paste")}
            </.menubar_item>
          </.menubar_content>
        </.menubar_menu>
        <.menubar_menu>
          <.menubar_trigger id="app-bar-help" disabled>
            {dgettext("examples", "Help")}
          </.menubar_trigger>
          <.menubar_content>
            <.menubar_item>{dgettext("examples", "Documentation")}</.menubar_item>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
      <p id="app-bar-chosen" class="text-sm text-muted-foreground" data-count={@count}>
        {if @chosen,
          do: dgettext("examples", "Chosen: %{value}", value: @chosen),
          else: dgettext("examples", "Nothing chosen yet")}
      </p>
    </div>
    """
  end
end
