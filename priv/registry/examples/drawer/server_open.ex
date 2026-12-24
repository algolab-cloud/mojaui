defmodule MojaUI.Examples.Drawer.ServerOpen do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Opened by the server")

  def description,
    do: dgettext("examples", "The server opens and closes it with `open`.")

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, open: false, user_closes: 0)}

  def handle_event("server-open", _params, socket), do: {:noreply, assign(socket, :open, true)}
  def handle_event("server-close", _params, socket), do: {:noreply, assign(socket, :open, false)}

  def handle_event("open-change", %{"open" => open}, socket) do
    closes = socket.assigns.user_closes + if(open, do: 0, else: 1)
    {:noreply, assign(socket, open: open, user_closes: closes)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3">
      <div class="flex flex-wrap gap-2">
        <.button
          id="drawer-server-open"
          variant="outline"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="drawer-server-open-client"
          variant="ghost"
          phx-click={MojaUI.JS.open("#drawer-server")}
        >
          {dgettext("examples", "Open in the browser")}
        </.button>
      </div>
      <.drawer id="drawer-server" open={@open} on_open_change="open-change" target={@myself}>
        <.drawer_trigger for="drawer-server" variant="outline">
          {dgettext("examples", "Open")}
        </.drawer_trigger>
        <.drawer_content for="drawer-server">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-server">
                {dgettext("examples", "Opened by the server")}
              </.drawer_title>
              <.drawer_description for="drawer-server">
                {dgettext("examples", "Server updates: %{count}", count: @tick)}
              </.drawer_description>
            </.drawer_header>
            <.drawer_footer>
              <.button
                id="drawer-server-close"
                variant="outline"
                phx-click="server-close"
                phx-target={@myself}
              >
                {dgettext("examples", "Close from the server")}
              </.button>
              <.button id="drawer-server-close-client" phx-click={MojaUI.JS.close("#drawer-server")}>
                {dgettext("examples", "Close in the browser")}
              </.button>
            </.drawer_footer>
          </div>
        </.drawer_content>
      </.drawer>
      <p id="drawer-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the drawer open."),
          else: dgettext("examples", "The server sees the drawer closed.")}
      </p>
      <p id="drawer-server-closes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Closed by the person: %{count}", count: @user_closes)}
      </p>
    </div>
    """
  end
end
