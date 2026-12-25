defmodule MojaUI.Examples.Switch.ChoiceCard do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Choice card")

  def description,
    do: dgettext("examples", "The whole card turns the switch.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-3">
      <.label
        :for={
          {key, name, note, on} <- [
            {"calls", dgettext("examples", "Record calls"),
             dgettext("examples", "Callers are told first."), false},
            {"hours", dgettext("examples", "Office hours only"),
             dgettext("examples", "Ring outside hours is off."), true}
          ]
        }
        for={"#{@id}-#{key}"}
        class="flex items-start gap-4 rounded-lg border p-4 has-[:checked]:border-primary"
      >
        <span class="grid flex-1 gap-1">
          <span class="text-sm font-medium">{name}</span>
          <span class="text-sm font-normal text-muted-foreground">{note}</span>
        </span>
        <.switch id={"#{@id}-#{key}"} name={key} checked={on} />
      </.label>
    </div>
    """
  end
end
