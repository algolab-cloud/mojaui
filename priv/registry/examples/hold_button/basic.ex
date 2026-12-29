defmodule MojaUI.Examples.HoldButton.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.HoldButton
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Hold to delete")

  def description,
    do: dgettext("examples", "A colour fills the button; letting go early takes it back.")

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:deleted, fn -> 0 end)}

  @impl true
  def handle_event("delete", _params, socket), do: {:noreply, update(socket, :deleted, &(&1 + 1))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid justify-items-start gap-3">
      <.hold_button id={"#{@id}-hold"} on_confirm="delete" target={@myself}>
        <.icon name="trash-2" /> {dgettext("examples", "Hold to delete")}
      </.hold_button>
      <p role="status" class="text-sm text-muted-foreground tabular-nums">
        {dgettext("examples", "Deleted:")} {@deleted}
      </p>
    </div>
    """
  end
end
