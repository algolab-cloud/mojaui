defmodule MojaUI.Examples.Stat.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stat

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "The figure under the pointer grows a little."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.stat_band id={"#{@id}-band"} cols={3} framed>
        <.stat label={dgettext("examples", "Calls today")} value="128" hover="grow" />
        <.stat label={dgettext("examples", "Missed")} value="9" hover="grow" />
        <.stat
          label={dgettext("examples", "Answer rate")}
          value="94.2"
          unit="%"
          tone="accent"
          hover="grow"
        />
      </.stat_band>
    </div>
    """
  end
end
