defmodule MojaUI.Examples.Stat.Live do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Stat

  def title, do: dgettext("examples", "Live figures")

  def description,
    do: dgettext("examples", "The digits roll to the new value, and the graph draws itself.")

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:calls, fn -> 128 end)}

  @impl true
  def handle_event("call", _params, socket),
    do: {:noreply, update(socket, :calls, &(&1 + 17))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl gap-4 p-6">
      <.stat_band id={"#{@id}-band"} cols={2}>
        <.stat
          id={"#{@id}-calls"}
          animate
          label={dgettext("examples", "Calls today")}
          value={@calls}
          delta="12%"
          delta_dir="up"
          spark={[12, 18, 15, 22, 30, 28, 34]}
        />
        <.stat
          id={"#{@id}-revenue"}
          animate
          label={dgettext("examples", "Revenue")}
          prefix="TZS"
          value={@calls * 2350}
          spark={[30, 28, 34, 31, 40, 44, 52]}
        />
      </.stat_band>
      <.button
        variant="outline"
        size="sm"
        class="justify-self-start"
        phx-click="call"
        phx-target={@myself}
      >
        {dgettext("examples", "Add calls")}
      </.button>
    </div>
    """
  end
end
