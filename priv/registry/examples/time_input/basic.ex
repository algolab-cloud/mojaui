defmodule MojaUI.Examples.TimeInput.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TimeInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A time")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Hours and minutes typed or stepped with the arrow keys.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-6">
      <div class="grid gap-2">
        <.label id={"#{@id}-start-label"} for={"#{@id}-start"}>
          {dgettext("examples", "Start time")}
        </.label>
        <.time_input id={"#{@id}-start"} name="start" value="09:30" />
      </div>
      <div class="grid gap-2">
        <.label id={"#{@id}-end-label"} for={"#{@id}-end"}>
          {dgettext("examples", "End time")}
        </.label>
        <.time_input id={"#{@id}-end"} name="end" />
      </div>
    </div>
    """
  end
end
