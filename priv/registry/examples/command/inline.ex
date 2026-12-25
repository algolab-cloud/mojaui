defmodule MojaUI.Examples.Command.Inline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Command

  def title, do: dgettext("examples", "Inline")

  def description,
    do: dgettext("examples", "A search box over grouped commands, run on the server.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, last: nil, runs: 0)}

  def handle_event("run", %{"value" => value}, socket) do
    {:noreply, assign(socket, last: value, runs: socket.assigns.runs + 1)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.command
        id="inline"
        on_select="run"
        target={@myself}
        class="max-w-[450px] rounded-lg border shadow-md"
      >
        <.command_input for="inline" />
        <.command_empty for="inline" />
        <.command_list for="inline">
          <.command_group
            for="inline"
            key="suggestions"
            heading={dgettext("examples", "Suggestions")}
          >
            <.command_item for="inline" value="calendar" icon="calendar">
              {dgettext("examples", "Calendar")}
            </.command_item>
            <.command_item for="inline" value="search-emoji" icon="smile">
              {dgettext("examples", "Search Emoji")}
            </.command_item>
            <.command_item for="inline" value="calculator" icon="calculator">
              {dgettext("examples", "Calculator")}
            </.command_item>
          </.command_group>
          <.command_separator for="inline" />
          <.command_group for="inline" key="settings" heading={dgettext("examples", "Settings")}>
            <.command_item for="inline" value="profile" icon="user" shortcut="mod+p">
              {dgettext("examples", "Profile")}
            </.command_item>
            <.command_item for="inline" value="billing" icon="credit-card" hint="mod+b">
              {dgettext("examples", "Billing")}
            </.command_item>
            <.command_item for="inline" value="settings" icon="settings" hint="mod+s">
              {dgettext("examples", "Settings")}
            </.command_item>
          </.command_group>
        </.command_list>
      </.command>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Last command:")}
        <span id="inline-last" class="font-medium text-foreground">{@last}</span>
        <span id="inline-runs" class="sr-only">{@runs}</span>
      </p>
    </div>
    """
  end
end
