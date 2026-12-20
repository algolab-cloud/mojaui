defmodule MojaUI.Examples.FilterChip.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterChip

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Chips")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, status: nil)}

  @impl true
  def handle_event("toggle", _params, socket) do
    {:noreply, assign(socket, :status, if(socket.assigns.status, do: nil, else: "Paid"))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-2 p-6">
      <.filter_chip
        id="chip-status"
        label={dgettext("examples", "Status")}
        value={@status && dgettext("examples", "Paid")}
        active={@status != nil}
        phx-click="toggle"
        phx-target={@myself}
      />
      <.filter_chip id="chip-date" label={dgettext("examples", "Date range")} />
      <.filter_chip id="chip-off" label={dgettext("examples", "Disabled")} disabled />
    </div>
    """
  end
end
