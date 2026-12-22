defmodule MojaUI.Examples.Stepper.Links do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stepper

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Steps that are links")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns) |> assign_new(:step, fn -> "details" end)

    case assigns do
      %{params: %{"step" => step}} -> {:ok, assign(socket, :step, step)}
      _ -> {:ok, socket}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-4">
      <.stepper id="stepper-links" value={@step} label={dgettext("examples", "Booking")}>
        <:step value="details" label={dgettext("examples", "Details")} patch="?step=details" />
        <:step value="time" label={dgettext("examples", "Time")} patch="?step=time" />
        <:step value="confirm" label={dgettext("examples", "Confirm")} patch="?step=confirm" />
      </.stepper>
      <p id="stepper-links-step" class="text-sm text-muted-foreground">
        {dgettext("examples", "Open step: %{step}", step: @step)}
      </p>
    </div>
    """
  end
end
