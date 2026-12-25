defmodule MojaUI.Examples.Sonner.Action do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With an action")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A toast with a button, such as undo.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, archived: 0, undone: 0)}

  # The action's `target` is this component's root, so the Undo event comes
  # back here and not to the page's LiveView.
  @impl true
  def handle_event("archive", _params, socket) do
    {:noreply,
     socket
     |> update(:archived, &(&1 + 1))
     |> MojaUI.Toast.push(dgettext("examples", "Message archived"),
       action: [
         label: dgettext("examples", "Undo"),
         event: "undo",
         target: "#" <> socket.assigns.id
       ]
     )}
  end

  def handle_event("undo", %{"id" => _toast_id}, socket) do
    {:noreply, socket |> update(:archived, &max(&1 - 1, 0)) |> update(:undone, &(&1 + 1))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3">
      <.button id="sonner-archive" variant="outline" phx-click="archive" phx-target={@myself}>
        {dgettext("examples", "Archive message")}
      </.button>
      <p id="sonner-archived" class="text-sm text-muted-foreground">
        {dgettext("examples", "Archived: %{count}", count: @archived)}
      </p>
      <p id="sonner-undone" class="text-sm text-muted-foreground">
        {dgettext("examples", "Undone: %{count}", count: @undone)}
      </p>
    </div>
    """
  end
end
