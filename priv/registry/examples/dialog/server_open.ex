defmodule MojaUI.Examples.Dialog.ServerOpen do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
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
          id="dialog-server-open"
          variant="outline"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="dialog-server-open-client"
          variant="ghost"
          phx-click={MojaUI.JS.open("#dialog-server")}
        >
          {dgettext("examples", "Open in the browser")}
        </.button>
      </div>
      <.dialog id="dialog-server" open={@open} on_open_change="open-change" target={@myself}>
        <.dialog_trigger for="dialog-server" variant="outline">
          {dgettext("examples", "Open")}
        </.dialog_trigger>
        <.dialog_content for="dialog-server">
          <.dialog_header>
            <.dialog_title for="dialog-server">
              {dgettext("examples", "Opened by the server")}
            </.dialog_title>
            <.dialog_description for="dialog-server">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </.dialog_description>
          </.dialog_header>
          <.dialog_footer>
            <.button
              id="dialog-server-close"
              variant="outline"
              phx-click="server-close"
              phx-target={@myself}
            >
              {dgettext("examples", "Close from the server")}
            </.button>
            <.button id="dialog-server-close-client" phx-click={MojaUI.JS.close("#dialog-server")}>
              {dgettext("examples", "Close in the browser")}
            </.button>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
      <p id="dialog-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the dialog open."),
          else: dgettext("examples", "The server sees the dialog closed.")}
      </p>
      <p id="dialog-server-closes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Closed by the person: %{count}", count: @user_closes)}
      </p>
    </div>
    """
  end
end
