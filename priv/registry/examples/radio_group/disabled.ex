defmodule MojaUI.Examples.RadioGroup.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "The whole group or one item can be off.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.radio_group
        id={"#{@id}-one"}
        name="one"
        value="pro"
        aria-label={dgettext("examples", "Plan")}
      >
        <:item value="free" label={dgettext("examples", "Free")} />
        <:item value="pro" label={dgettext("examples", "Pro")} />
        <:item value="team" label={dgettext("examples", "Team, not available yet")} disabled />
      </.radio_group>

      <.radio_group
        id={"#{@id}-all"}
        name="all"
        value="free"
        disabled
        aria-label={dgettext("examples", "Locked plan")}
      >
        <:item value="free" label={dgettext("examples", "Free")} />
        <:item value="pro" label={dgettext("examples", "Pro")} />
      </.radio_group>
    </div>
    """
  end
end
