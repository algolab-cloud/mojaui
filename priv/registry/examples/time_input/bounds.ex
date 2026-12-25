defmodule MojaUI.Examples.TimeInput.Bounds do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TimeInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Opening hours and steps")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Only times inside the opening hours are accepted.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-2">
      <.label id={"#{@id}-visit-label"} for={"#{@id}-visit"}>
        {dgettext("examples", "Visit time")}
      </.label>
      <.time_input id={"#{@id}-visit"} name="visit" min="08:00" max="17:00" minute_step={15} />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "From 08:00 to 17:00, every 15 minutes.")}
      </p>
    </div>
    """
  end
end
