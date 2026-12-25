defmodule MojaUI.Examples.Popover.ServerOpen do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Opened from the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server opens and closes it.")

  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, open: false, user_closes: 0)}

  @impl true
  def handle_event("server-open", _params, socket), do: {:noreply, assign(socket, :open, true)}
  def handle_event("server-close", _params, socket), do: {:noreply, assign(socket, :open, false)}

  def handle_event("open-change", %{"open" => open}, socket) do
    closes = socket.assigns.user_closes + if(open, do: 0, else: 1)
    {:noreply, assign(socket, open: open, user_closes: closes)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3">
      <div class="flex flex-wrap gap-2">
        <.button
          id="popover-server-open"
          variant="secondary"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="popover-server-open-client"
          variant="ghost"
          phx-click={MojaUI.JS.open("#popover-server")}
        >
          {dgettext("examples", "Open in the browser")}
        </.button>
      </div>
      <.popover id="popover-server" open={@open} on_open_change="open-change" target={@myself}>
        <.popover_trigger for="popover-server">{dgettext("examples", "Open")}</.popover_trigger>
        <.popover_content for="popover-server">
          <div class="grid gap-4">
            <.popover_header>
              <.popover_title for="popover-server">
                {dgettext("examples", "Opened from the server")}
              </.popover_title>
              <.popover_description for="popover-server">
                {dgettext("examples", "Server updates: %{count}", count: @tick)}
              </.popover_description>
            </.popover_header>
            <div class="flex flex-wrap justify-end gap-2">
              <.button
                id="popover-server-close"
                variant="outline"
                size="sm"
                phx-click="server-close"
                phx-target={@myself}
              >
                {dgettext("examples", "Close from the server")}
              </.button>
              <.button
                id="popover-server-close-client"
                size="sm"
                phx-click={MojaUI.JS.close("#popover-server")}
              >
                {dgettext("examples", "Close in the browser")}
              </.button>
            </div>
          </div>
        </.popover_content>
      </.popover>
      <p id="popover-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the popover open."),
          else: dgettext("examples", "The server sees the popover closed.")}
      </p>
      <p id="popover-server-closes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Closed by the person: %{count}", count: @user_closes)}
      </p>
    </div>
    """
  end
end
