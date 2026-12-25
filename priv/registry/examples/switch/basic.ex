defmodule MojaUI.Examples.Switch.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Switch")

  def description,
    do: dgettext("examples", "On or off, in two sizes.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm items-center gap-6">
      <.switch id={"#{@id}-off"} name="off" aria-label={dgettext("examples", "Airplane mode")} />
      <.switch id={"#{@id}-on"} name="on" checked aria-label={dgettext("examples", "Wi-Fi")} />
      <.switch
        id={"#{@id}-small"}
        name="small"
        size="sm"
        checked
        aria-label={dgettext("examples", "Bluetooth")}
      />
    </div>
    """
  end
end
