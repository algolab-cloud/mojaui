defmodule MojaUI.Examples.RadioGroup.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Radio group")

  def description,
    do: dgettext("examples", "One choice out of a few.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.radio_group
        id={"#{@id}-density"}
        name="density"
        value="comfortable"
        aria-label={dgettext("examples", "Density")}
      >
        <:item value="default" label={dgettext("examples", "Default")} />
        <:item value="comfortable" label={dgettext("examples", "Comfortable")} />
        <:item value="compact" label={dgettext("examples", "Compact")} />
      </.radio_group>
    </div>
    """
  end
end
