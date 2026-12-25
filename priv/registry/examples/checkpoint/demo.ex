defmodule MojaUI.Examples.Checkpoint.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.Marker
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Go back to a point")

  def description,
    do:
      dgettext(
        "examples",
        "Restore drops what came after the point. Until the next message it can be put back."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, restored: false)}

  @impl true
  def handle_event("restore", _params, socket), do: {:noreply, assign(socket, restored: true)}
  def handle_event("undo", _params, socket), do: {:noreply, assign(socket, restored: false)}

  attr :from, :string, required: true
  slot :inner_block, required: true

  defp turn(assigns) do
    ~H"""
    <.message align={if @from == "user", do: "end", else: "start"}>
      <.message_content>
        <.bubble variant={if @from == "user", do: "muted", else: "ghost"}>
          <.bubble_content>{render_slot(@inner_block)}</.bubble_content>
        </.bubble>
      </.message_content>
    </.message>
    """
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-72 w-full max-w-md flex-col gap-5">
      <.turn from="user">{dgettext("examples", "Put the price list in order of price.")}</.turn>
      <.turn from="assistant">{dgettext("examples", "Done: 32 items, the cheapest first.")}</.turn>
      <.marker variant="separator">
        <.marker_content class="flex items-center gap-2">
          {dgettext("examples", "Price list in order")}
          <.button
            id={"#{@id}-restore"}
            variant="outline"
            size="xs"
            phx-click={if @restored, do: "undo", else: "restore"}
            phx-target={@myself}
          >
            {if @restored, do: dgettext("examples", "Undo"), else: dgettext("examples", "Restore")}
          </.button>
        </.marker_content>
      </.marker>
      <.turn :if={!@restored} from="user">
        {dgettext("examples", "Now raise every price by 5%.")}
      </.turn>
      <.turn :if={!@restored} from="assistant">
        {dgettext("examples", "All 32 prices are 5% higher, rounded to whole shillings.")}
      </.turn>
      <p role="status" class="text-sm text-muted-foreground">
        {if @restored,
          do: dgettext("examples", "Back at this point: the prices are as they were.")}
      </p>
    </div>
    """
  end
end
