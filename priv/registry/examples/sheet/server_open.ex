defmodule MojaUI.Examples.Sheet.ServerOpen do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Opened by the server")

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
          id="sheet-server-open"
          variant="outline"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="sheet-server-open-client"
          variant="ghost"
          phx-click={MojaUI.JS.open("#sheet-server")}
        >
          {dgettext("examples", "Open in the browser")}
        </.button>
      </div>
      <.sheet id="sheet-server" open={@open} on_open_change="open-change" target={@myself}>
        <.sheet_trigger for="sheet-server" variant="outline">
          {dgettext("examples", "Open")}
        </.sheet_trigger>
        <.sheet_content for="sheet-server">
          <.sheet_header>
            <.sheet_title for="sheet-server">
              {dgettext("examples", "Opened by the server")}
            </.sheet_title>
            <.sheet_description for="sheet-server">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </.sheet_description>
          </.sheet_header>
          <.sheet_footer>
            <.button
              id="sheet-server-close"
              variant="outline"
              phx-click="server-close"
              phx-target={@myself}
            >
              {dgettext("examples", "Close from the server")}
            </.button>
            <.button id="sheet-server-close-client" phx-click={MojaUI.JS.close("#sheet-server")}>
              {dgettext("examples", "Close in the browser")}
            </.button>
          </.sheet_footer>
        </.sheet_content>
      </.sheet>
      <p id="sheet-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the sheet open."),
          else: dgettext("examples", "The server sees the sheet closed.")}
      </p>
      <p id="sheet-server-closes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Closed by the person: %{count}", count: @user_closes)}
      </p>
    </div>
    """
  end
end
