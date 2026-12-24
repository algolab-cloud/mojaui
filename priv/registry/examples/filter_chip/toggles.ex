defmodule MojaUI.Examples.FilterChip.Toggles do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterChip

  def title, do: dgettext("examples", "Quick filters")

  def description,
    do: dgettext("examples", "A row of chips that switch filters on and off.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, on: ["missed"])}

  def handle_event("toggle", %{"key" => key}, socket) do
    on = socket.assigns.on
    {:noreply, assign(socket, :on, if(key in on, do: List.delete(on, key), else: [key | on]))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-2 p-6">
      <.filter_chip
        :for={
          {key, label} <- [
            {"missed", dgettext("examples", "Missed")},
            {"mine", dgettext("examples", "Mine")},
            {"today", dgettext("examples", "Today")}
          ]
        }
        id={"chip-toggle-" <> key}
        label={label}
        active={key in @on}
        phx-click="toggle"
        phx-value-key={key}
        phx-target={@myself}
      />
    </div>
    """
  end
end
