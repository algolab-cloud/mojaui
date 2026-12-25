defmodule MojaUI.Examples.Field.ChoiceCard do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Choice card")

  def description,
    do: dgettext("examples", "The whole card is the label of its radio button.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.radio_group
        :let={g}
        id="field-choice"
        name="plan"
        value="team"
        aria-label={dgettext("examples", "Plan")}
      >
        <label
          for="field-choice-solo"
          class="flex cursor-pointer items-start justify-between gap-3 rounded-lg border p-4 has-[:checked]:border-primary has-[:checked]:bg-primary/5"
        >
          <span class="grid gap-1">
            <span class="text-sm font-medium">{dgettext("examples", "Solo")}</span>
            <span class="text-sm text-muted-foreground">{dgettext(
              "examples",
              "One person, one number."
            )}</span>
          </span>
          <.radio_group_item {g} value="solo" id="field-choice-solo" />
        </label>
        <label
          for="field-choice-team"
          class="flex cursor-pointer items-start justify-between gap-3 rounded-lg border p-4 has-[:checked]:border-primary has-[:checked]:bg-primary/5"
        >
          <span class="grid gap-1">
            <span class="text-sm font-medium">{dgettext("examples", "Team")}</span>
            <span class="text-sm text-muted-foreground">{dgettext("examples", "Up to ten people.")}</span>
          </span>
          <.radio_group_item {g} value="team" id="field-choice-team" />
        </label>
      </.radio_group>
    </div>
    """
  end
end
