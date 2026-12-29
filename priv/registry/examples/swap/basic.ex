defmodule MojaUI.Examples.Swap.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Swap

  def title, do: dgettext("examples", "An icon and words")

  def description,
    do: dgettext("examples", "The icon grows into the other one, and the words slide.")

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:step, fn -> 0 end)}

  @impl true
  def handle_event("next", _params, socket),
    do: {:noreply, update(socket, :step, &rem(&1 + 1, 3))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid justify-items-start gap-5">
      <.button
        variant="outline"
        size="icon"
        label={if @step == 0, do: dgettext("examples", "Open"), else: dgettext("examples", "Close")}
        phx-click="next"
        phx-target={@myself}
      >
        <.swap value={if @step == 0, do: "closed", else: "open"}>
          <:item value="closed"><.icon name="plus" /></:item>
          <:item value="open"><.icon name="x" /></:item>
        </.swap>
      </.button>
      <p role="status" class="text-sm font-medium">
        <.swap id={"#{@id}-words"} value={@step} effect="slide" align="start">
          <:item value={0}>{dgettext("examples", "Order received")}</:item>
          <:item value={1}>{dgettext("examples", "Being packed")}</:item>
          <:item value={2}>{dgettext("examples", "On its way")}</:item>
        </.swap>
      </p>
      <.button size="sm" phx-click="next" phx-target={@myself}>{dgettext("examples", "Next step")}</.button>
    </div>
    """
  end
end
