defmodule MojaUI.Examples.ToggleGroup.Single do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "One at a time")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "One of a set stays pressed.")

  # The example route sends a tick every second, so browser tests can check
  # that the pressed button survives server patches.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "week", changes: 0)}

  @impl true
  def handle_event("set", %{"period" => period}, socket) do
    {:noreply, assign(socket, :value, if(period == "", do: nil, else: period))}
  end

  # on_change: the person's choice, a string or nil.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.toggle_group
        id="toggle-group-single"
        type="single"
        value={@value}
        on_change="changed"
        target={@myself}
        label={dgettext("examples", "Period")}
      >
        <:item value="day">{dgettext("examples", "Day")}</:item>
        <:item value="week">{dgettext("examples", "Week")}</:item>
        <:item value="month">{dgettext("examples", "Month")}</:item>
      </.toggle_group>
      <div class="flex flex-wrap gap-2">
        <.button
          id="toggle-group-single-set-month"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-period="month"
          phx-target={@myself}
        >
          {dgettext("examples", "Choose month")}
        </.button>
        <.button
          id="toggle-group-single-clear"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-period=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="toggle-group-single-value" class="font-medium text-foreground">{@value}</span>
        <span id="toggle-group-single-changes" class="sr-only">{@changes}</span>
        <span id="toggle-group-single-tick" class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
