defmodule MojaUI.Examples.RadioGroup.ChoiceCard do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Choice cards")

  def description,
    do: dgettext("examples", "The whole card is the label, so it can be pressed anywhere.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="grid w-full max-w-sm gap-3"
      role="radiogroup"
      aria-label={dgettext("examples", "Plan")}
    >
      <.label
        :for={
          {value, name, note} <- [
            {"basic", dgettext("examples", "Basic"),
             dgettext("examples", "One person answers calls.")},
            {"team", dgettext("examples", "Team"), dgettext("examples", "Up to ten people.")}
          ]
        }
        for={"#{@id}-#{value}"}
        class="flex items-start gap-3 rounded-lg border p-4 has-[:checked]:border-primary has-[:checked]:bg-muted/50"
      >
        <span class="grid flex-1 gap-1">
          <span class="text-sm font-medium">{name}</span>
          <span class="text-sm font-normal text-muted-foreground">{note}</span>
        </span>
        <.radio_group_item
          id={"#{@id}-#{value}"}
          name="plan"
          value={value}
          checked={value == "basic"}
        />
      </.label>
    </div>
    """
  end
end
