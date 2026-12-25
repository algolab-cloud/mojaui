defmodule MojaUI.Examples.ListState.Error do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ListState

  @impl true
  def title, do: dgettext("examples", "Failed to load")

  @impl true
  def description,
    do: dgettext("examples", "A failed load with a button that asks the server again.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, loading: false)}

  # "Try again" shows the skeleton. A real list would load its rows here.
  @impl true
  def handle_event("reload", _params, socket), do: {:noreply, assign(socket, :loading, true)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <div class="rounded-md border">
        <.list_skeleton :if={@loading} rows={3} />
        <.list_error :if={!@loading} on_retry="reload" target={@myself} />
      </div>
    </div>
    """
  end
end
