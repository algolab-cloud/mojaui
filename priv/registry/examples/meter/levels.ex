defmodule MojaUI.Examples.Meter.Levels do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Meter

  def title, do: dgettext("examples", "Levels")

  def description,
    do:
      dgettext(
        "examples",
        "A meter shows how much of a limit is used, with a tone for how close it is."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-5 p-6">
      <.meter id={"#{@id}-ok"} value={6} max={16} label={dgettext("examples", "Lines in use")} />
      <.meter
        id={"#{@id}-primary"}
        value={9}
        max={16}
        tone="primary"
        label={dgettext("examples", "Seats taken")}
      />
      <.meter id={"#{@id}-warn"} value={14} max={16} label={dgettext("examples", "Storage used")} />
      <.meter id={"#{@id}-bad"} value={16} max={16} label={dgettext("examples", "Call minutes used")} />
    </div>
    """
  end
end
