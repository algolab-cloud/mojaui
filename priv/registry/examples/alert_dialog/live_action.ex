defmodule MojaUI.Examples.AlertDialog.LiveAction do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  @project "garden"

  def title, do: dgettext("examples", "An action that runs on the server")

  def description,
    do:
      dgettext(
        "examples",
        "The action runs on the server and is enabled only when the project's name is typed."
      )

  # The server sends a tick every second, so the dialog is patched while the
  # person types the project's name.
  def tick?, do: true

  def mount(socket) do
    {:ok, assign(socket, tick: 0, open: false, typed: "", deleted: 0, project: @project)}
  end

  def handle_event("open-change", %{"open" => open}, socket) do
    # A fresh question each time it opens. Not on close: the action's own
    # click and the close may reach the server in either order.
    {:noreply, assign(socket, open: open, typed: if(open, do: "", else: socket.assigns.typed))}
  end

  def handle_event("type", %{"confirm" => %{"name" => typed}}, socket) do
    {:noreply, assign(socket, :typed, typed)}
  end

  def handle_event("delete", _params, socket) do
    if socket.assigns.typed == socket.assigns.project do
      {:noreply, assign(socket, deleted: socket.assigns.deleted + 1)}
    else
      {:noreply, socket}
    end
  end

  def render(assigns) do
    assigns = assign(assigns, :matches, assigns.typed == assigns.project)

    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3">
      <.alert_dialog id="alert-live" open={@open} on_open_change="open-change" target={@myself}>
        <.alert_dialog_trigger for="alert-live" variant="destructive">
          {dgettext("examples", "Delete project")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-live">
          <.alert_dialog_header>
            <.alert_dialog_title for="alert-live">
              {dgettext("examples", "Delete the project %{name}?", name: @project)}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-live">
              {dgettext("examples", "Its files are deleted for everyone. Type its name to confirm.")}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <form id="alert-live-form" phx-change="type" phx-target={@myself}>
            <.field
              :let={c}
              id="alert-live-name"
              name="confirm[name]"
              value={@typed}
              label={dgettext("examples", "Project name")}
            >
              <.input {c} autocomplete="off" />
            </.field>
          </form>
          <p id="alert-live-tick" class="text-xs text-muted-foreground">
            {dgettext("examples", "Server updates: %{count}", count: @tick)}
          </p>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-live">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-live">
              <.button
                id="alert-live-delete"
                variant="destructive"
                disabled={!@matches}
                phx-click="delete"
                phx-target={@myself}
              >
                {dgettext("examples", "Delete")}
              </.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
      <p id="alert-live-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the dialog open."),
          else: dgettext("examples", "The server sees the dialog closed.")}
      </p>
      <p id="alert-live-deleted" class="text-sm text-muted-foreground">
        {dgettext("examples", "Deleted on the server: %{count}", count: @deleted)}
      </p>
    </div>
    """
  end
end
