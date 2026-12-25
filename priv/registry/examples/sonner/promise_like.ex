defmodule MojaUI.Examples.Sonner.PromiseLike do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Loading, then done")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext("examples", "A loading toast that turns into the result when the server finishes.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, saving: false)}

  # A loading toast first; when the work is done, a toast with the same id
  # replaces it in place. The "work" here is a timer.
  @impl true
  def update(%{saved: true}, socket) do
    {:ok,
     socket
     |> assign(:saving, false)
     |> MojaUI.Toast.push(dgettext("examples", "Settings saved"),
       id: "settings-save",
       variant: "success",
       description: dgettext("examples", "Your changes are live.")
     )}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("save", _params, socket) do
    send_update_after(__MODULE__, [id: socket.assigns.id, saved: true], 1500)

    {:noreply,
     socket
     |> assign(:saving, true)
     |> MojaUI.Toast.push(dgettext("examples", "Saving settings…"),
       id: "settings-save",
       variant: "loading"
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.button id="sonner-save" phx-click="save" phx-target={@myself} loading={@saving}>
        {dgettext("examples", "Save settings")}
      </.button>
    </div>
    """
  end
end
