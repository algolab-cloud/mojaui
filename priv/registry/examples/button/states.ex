defmodule MojaUI.Examples.Button.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A button that reports back")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "state changes the label in place, and the button keeps its width."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, save: "idle", send: "idle")}

  # The "work" is a timer: what the button says follows the server.
  @impl true
  def update(%{step: {button, state}} = assigns, socket) do
    if state != "idle", do: next(assigns.id, button, "idle", 1800)
    {:ok, assign(socket, button, state)}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("save", _params, socket) do
    next(socket.assigns.id, :save, "success", 1400)
    {:noreply, assign(socket, save: "loading")}
  end

  def handle_event("send", _params, socket) do
    next(socket.assigns.id, :send, "error", 1400)
    {:noreply, assign(socket, send: "loading")}
  end

  defp next(id, button, state, after_ms),
    do: send_update_after(__MODULE__, [id: id, step: {button, state}], after_ms)

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.button
        id="button-state-save"
        state={@save}
        loading_label={dgettext("examples", "Saving")}
        phx-click="save"
        phx-target={@myself}
      >
        {dgettext("examples", "Save changes")}
      </.button>
      <.button
        id="button-state-send"
        variant="outline"
        state={@send}
        loading_label={dgettext("examples", "Sending")}
        error_label={dgettext("examples", "Not sent")}
        phx-click="send"
        phx-target={@myself}
      >
        <.icon name="send" />{dgettext("examples", "Send receipt")}
      </.button>
    </div>
    """
  end
end
