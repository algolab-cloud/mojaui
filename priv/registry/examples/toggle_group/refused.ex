defmodule MojaUI.Examples.ToggleGroup.Refused do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "The server decides")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "The server may say no: Sunday is closed, and two extras are the most. The button goes back."
      )

  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, day: "friday", extras: ["wrapping"], answers: 0)}

  # A refusal changes no value, so nothing new is rendered for the buttons.
  # `data-moja-controlled` tells them that this server always keeps their value.
  @impl true
  def handle_event("day", %{"value" => day}, socket) when day in ~w(friday saturday),
    do: {:noreply, socket |> assign(:day, day) |> update(:answers, &(&1 + 1))}

  def handle_event("extras", %{"value" => extras}, socket) when length(extras) <= 2,
    do: {:noreply, socket |> assign(:extras, extras) |> update(:answers, &(&1 + 1))}

  def handle_event(_refused, _params, socket),
    do: {:noreply, update(socket, :answers, &(&1 + 1))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.toggle_group
        id="toggle-group-day"
        type="single"
        variant="outline"
        value={@day}
        on_change="day"
        target={@myself}
        label={dgettext("examples", "Delivery day")}
        data-moja-controlled
      >
        <:item value="friday">{dgettext("examples", "Friday")}</:item>
        <:item value="saturday">{dgettext("examples", "Saturday")}</:item>
        <:item value="sunday">{dgettext("examples", "Sunday")}</:item>
      </.toggle_group>
      <.toggle_group
        id="toggle-group-extras"
        type="multiple"
        variant="outline"
        value={@extras}
        on_change="extras"
        target={@myself}
        label={dgettext("examples", "Extras")}
        data-moja-controlled
      >
        <:item value="wrapping">{dgettext("examples", "Wrapping")}</:item>
        <:item value="card">{dgettext("examples", "Card")}</:item>
        <:item value="ribbon">{dgettext("examples", "Ribbon")}</:item>
      </.toggle_group>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="toggle-group-day-value" class="font-medium text-foreground">{@day}</span>
        <span id="toggle-group-extras-value" class="font-medium text-foreground">
          {Enum.join(@extras, ", ")}
        </span>
        <span id="toggle-group-refused-answers" class="sr-only">{@answers}</span>
        <span id="toggle-group-refused-tick" class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
