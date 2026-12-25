defmodule MojaUI.Examples.Meter.WithText do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Meter

  def title, do: dgettext("examples", "With the numbers")

  def description,
    do: dgettext("examples", "The value can be written under the bar.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-5 p-6">
      <div class="flex flex-col gap-1.5">
        <span class="text-sm font-medium" aria-hidden="true">
          {dgettext("examples", "Channels in use")}
        </span>
        <.meter
          id={"#{@id}-channels"}
          value={10}
          max={16}
          show_text
          label={dgettext("examples", "Channels in use")}
        />
      </div>
      <div class="flex flex-col gap-1.5">
        <span class="text-sm font-medium" aria-hidden="true">
          {dgettext("examples", "Storage used")}
        </span>
        <.meter
          id={"#{@id}-storage"}
          value={12.5}
          max={15}
          show_text
          label={dgettext("examples", "Storage used")}
        />
      </div>
    </div>
    """
  end
end
