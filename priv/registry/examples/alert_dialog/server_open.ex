defmodule MojaUI.Examples.AlertDialog.ServerOpen do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Opened by the server")

  def description,
    do: dgettext("examples", "The server opens the question by assigning `open`.")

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
          id="alert-server-open"
          variant="outline"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="alert-server-open-client"
          variant="ghost"
          phx-click={MojaUI.JS.open("#alert-server")}
        >
          {dgettext("examples", "Open in the browser")}
        </.button>
      </div>
      <.alert_dialog id="alert-server" open={@open} on_open_change="open-change" target={@myself}>
        <.alert_dialog_trigger for="alert-server" variant="outline">
          {dgettext("examples", "Open")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-server">
          <.alert_dialog_header>
            <.alert_dialog_title for="alert-server">
              {dgettext("examples", "Leave without saving?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-server">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-server">
              <.button variant="outline">{dgettext("examples", "Stay")}</.button>
            </.alert_dialog_cancel>
            <.button
              id="alert-server-close"
              variant="outline"
              phx-click="server-close"
              phx-target={@myself}
            >
              {dgettext("examples", "Close from the server")}
            </.button>
            <.button id="alert-server-close-client" phx-click={MojaUI.JS.close("#alert-server")}>
              {dgettext("examples", "Close in the browser")}
            </.button>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
      <p id="alert-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the dialog open."),
          else: dgettext("examples", "The server sees the dialog closed.")}
      </p>
      <p id="alert-server-closes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Closed by the person: %{count}", count: @user_closes)}
      </p>
    </div>
    """
  end
end
