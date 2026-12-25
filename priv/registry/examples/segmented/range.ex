defmodule MojaUI.Examples.Segmented.Range do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Segmented

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Range buttons and a live dot")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Small buttons that pick a time range, and a dot for live data.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, range: "14")}

  @impl true
  def handle_event("range", %{"value" => v}, socket), do: {:noreply, assign(socket, :range, v)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.range_buttons
        id="range-buttons"
        label={dgettext("examples", "Range")}
        items={[
          %{value: "7", label: dgettext("examples", "7D")},
          %{value: "14", label: dgettext("examples", "14D")},
          %{value: "30", label: dgettext("examples", "30D")}
        ]}
        value={@range}
        on_change="range"
        target={@myself}
      />
      <.live_dot id="live-text" class="text-sm">{dgettext("examples", "Live")}</.live_dot>
      <.live_dot id="live-bare" />
    </div>
    """
  end
end
