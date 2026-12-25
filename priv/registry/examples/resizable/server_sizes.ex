defmodule MojaUI.Examples.Resizable.ServerSizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Resizable

  @impl true
  def title, do: dgettext("examples", "Panel sizes to the server")

  @impl true
  def description,
    do: dgettext("examples", "The server sets and receives the sizes.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, sizes: %{}, pushes: 0)}

  @impl true
  def handle_event("resized", %{"value" => sizes}, socket) do
    {:noreply, assign(socket, sizes: sizes, pushes: socket.assigns.pushes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <.resizable_panel_group
        id="resizable-server"
        class="h-[200px] max-w-md rounded-lg border"
        on_resize="resized"
        target={@myself}
      >
        <.resizable_panel id="resizable-server-one" default_size={25} min_size={10}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "One")}</span>
          </div>
        </.resizable_panel>
        <.resizable_handle />
        <.resizable_panel id="resizable-server-two" default_size={50}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Two")}</span>
          </div>
        </.resizable_panel>
        <.resizable_handle />
        <.resizable_panel id="resizable-server-three" default_size={25} min_size={10}>
          <div class="flex h-full items-center justify-center p-6">
            <span class="font-semibold">{dgettext("examples", "Three")}</span>
          </div>
        </.resizable_panel>
      </.resizable_panel_group>
      <p id="resizable-server-sizes" class="font-mono text-xs text-muted-foreground">
        {format(@sizes)}
      </p>
      <p id="resizable-server-pushes" class="text-sm text-muted-foreground">
        {dgettext("examples", "%{pushes} updates from the browser", pushes: @pushes)}
      </p>
    </div>
    """
  end

  defp format(sizes) do
    sizes
    |> Enum.sort()
    |> Enum.map_join(", ", fn {id, size} ->
      "#{String.replace_prefix(id, "resizable-server-", "")}: #{size}"
    end)
  end
end
