defmodule MojaUI.Examples.Switch.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A switch that cannot be changed.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="group flex items-center gap-3" data-disabled="true">
        <.switch id={"#{@id}-off"} disabled />
        <.label for={"#{@id}-off"}>{dgettext("examples", "Not available")}</.label>
      </div>
      <div class="group flex items-center gap-3" data-disabled="true">
        <.switch id={"#{@id}-on"} disabled checked />
        <.label for={"#{@id}-on"}>{dgettext("examples", "Always on")}</.label>
      </div>
    </div>
    """
  end
end
