defmodule MojaUI.Examples.Command.Dialog do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Command
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "A dialog, opened by a shortcut")

  def description,
    do: dgettext("examples", "A command palette opened by a button or a shortcut.")

  # The example route sends a tick every second, so browser tests can check
  # the dialog stays open across a server patch — and one item's text shows
  # that items inside stay patchable while it is open.
  def tick?, do: true

  def mount(socket) do
    {:ok, assign(socket, tick: 0, open: false, last: nil, runs: 0, open_events: 0)}
  end

  def handle_event("palette-open", %{"open" => open}, socket) do
    {:noreply, assign(socket, open: open, open_events: socket.assigns.open_events + 1)}
  end

  def handle_event("run", %{"value" => value}, socket) do
    {:noreply,
     assign(socket,
       last: value,
       runs: socket.assigns.runs + 1,
       open: false
     )}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.input
        id="palette-other-field"
        type="text"
        class="w-full max-w-80"
        placeholder={dgettext("examples", "Focus me, then press the shortcut")}
      />
      <.command_dialog
        id="palette"
        shortcut="mod+k"
        open={@open}
        on_open_change="palette-open"
        on_select="run"
        target={@myself}
        content_class="sm:max-w-[425px]"
      >
        <:trigger>{dgettext("examples", "Search commands…")}</:trigger>
        <.command_input for="palette" autofocus />
        <.command_empty for="palette" />
        <.command_list for="palette">
          <.command_group
            for="palette"
            key="suggestions"
            heading={dgettext("examples", "Suggestions")}
          >
            <.command_item for="palette" value="calendar" icon="calendar">
              {dgettext("examples", "Calendar")}
            </.command_item>
            <.command_item for="palette" value="search-emoji" icon="smile">
              {dgettext("examples", "Search Emoji")}
            </.command_item>
            <.command_item for="palette" value="calculator" icon="calculator">
              {dgettext("examples", "Calculator")}
            </.command_item>
          </.command_group>
          <.command_separator for="palette" />
          <.command_group for="palette" key="settings" heading={dgettext("examples", "Settings")}>
            <.command_item for="palette" value="profile" icon="user" hint="mod+p">
              {dgettext("examples", "Profile")}
            </.command_item>
            <.command_item for="palette" value="billing" icon="credit-card" hint="mod+b">
              {dgettext("examples", "Billing")}
            </.command_item>
            <.command_item for="palette" value="settings" icon="settings" hint="mod+s">
              {dgettext("examples", "Settings")}
            </.command_item>
            <.command_item for="palette" value="tick" icon="bell">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </.command_item>
          </.command_group>
        </.command_list>
      </.command_dialog>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Last command:")}
        <span id="palette-last" class="font-medium text-foreground">{@last}</span>
        <span id="palette-runs" class="sr-only">{@runs}</span>
      </p>
      <p id="palette-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the dialog open."),
          else: dgettext("examples", "The server sees the dialog closed.")}
      </p>
      <span id="palette-open-events" class="sr-only">{@open_events}</span>
    </div>
    """
  end
end
