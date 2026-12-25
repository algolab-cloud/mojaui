defmodule MojaUI.Examples.Drawer.SnapPoints do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Resting heights")

  def description,
    do:
      dgettext(
        "examples",
        "It rests at 40%, 70% or the full height. Drag it, or press the handle."
      )

  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, height: "0.4")}

  @impl true
  def handle_event("height", %{"value" => height}, socket),
    do: {:noreply, assign(socket, :height, height)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="flex flex-col items-center gap-3 p-6">
      <.drawer
        id="drawer-snap"
        snap_points={[0.4, 0.7, 1]}
        snap_point={@height}
        on_snap_change="height"
        target={@myself}
      >
        <.drawer_trigger for="drawer-snap" variant="outline">
          {dgettext("examples", "Show branches")}
        </.drawer_trigger>
        <.drawer_content for="drawer-snap" size="full" handle="button">
          <div class="mx-auto flex min-h-0 w-full max-w-sm flex-1 flex-col">
            <.drawer_header class="pt-0">
              <.drawer_title for="drawer-snap">{dgettext("examples", "Branches")}</.drawer_title>
              <.drawer_description for="drawer-snap">
                {dgettext("examples", "Pull up to see more of them.")}
              </.drawer_description>
            </.drawer_header>
            <ul
              id="drawer-snap-list"
              tabindex="0"
              aria-label={dgettext("examples", "Branches")}
              class="min-h-0 flex-1 overflow-y-auto px-4 pb-4 text-sm outline-none focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring"
            >
              <li
                :for={{name, calls} <- branches()}
                class="flex items-center justify-between border-b py-3 last:border-b-0"
              >
                <span class="font-medium">{name}</span>
                <span class="text-muted-foreground tabular-nums">
                  {dgettext("examples", "%{count} calls", count: calls)}
                </span>
              </li>
            </ul>
          </div>
        </.drawer_content>
      </.drawer>
      <div class="flex items-center gap-3">
        <p id="drawer-snap-height" class="text-sm text-muted-foreground tabular-nums">
          {dgettext("examples", "Opens at %{percent}% of the screen",
            percent: round(String.to_float(@height <> dot(@height)) * 100)
          )}
        </p>
      </div>
    </div>
    """
  end

  # "1" is a whole number, which `String.to_float/1` does not take.
  defp dot(height), do: if(String.contains?(height, "."), do: "", else: ".0")

  defp branches do
    Enum.zip(
      ~w(Arusha Bukoba Dodoma Iringa Kigoma Lindi Mbeya Morogoro Moshi Mtwara Musoma Mwanza Njombe
         Singida Songea Tabora Tanga),
      Stream.map(1..17, &(420 - &1 * 21))
    )
  end
end
