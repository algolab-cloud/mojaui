defmodule MojaUI.Examples.TimeInput.TwelveHour do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TimeInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "12 hour clock")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "With AM and PM.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-2">
      <.label id={"#{@id}-call-label"} for={"#{@id}-call"}>
        {dgettext("examples", "Call me at")}
      </.label>
      <.time_input id={"#{@id}-call"} name="call_at" value="16:45" hour_cycle="12" />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Type the digits, then A or P.")}
      </p>
    </div>
    """
  end
end
