defmodule MojaUI.Examples.Stepper.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Stepper

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A few steps across")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Where the person is in a short task.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, step: 2)}

  @impl true
  def handle_event("move", %{"by" => by}, socket) do
    {:noreply,
     assign(socket, step: (socket.assigns.step + String.to_integer(by)) |> max(1) |> min(6))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl gap-6">
      <.stepper id="stepper-basic" value={@step} label={dgettext("examples", "New clinic visit")}>
        <:step label={dgettext("examples", "Patient")} />
        <:step label={dgettext("examples", "Symptoms")} />
        <:step label={dgettext("examples", "Tests")} />
        <:step label={dgettext("examples", "Medicine")} />
        <:step label={dgettext("examples", "Payment")} />
      </.stepper>
      <div class="flex gap-2">
        <.button variant="outline" phx-click="move" phx-value-by="-1" phx-target={@myself}>
          {dgettext("examples", "Back")}
        </.button>
        <.button phx-click="move" phx-value-by="1" phx-target={@myself}>
          {dgettext("examples", "Continue")}
        </.button>
      </div>
    </div>
    """
  end
end
