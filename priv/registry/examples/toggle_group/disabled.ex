defmodule MojaUI.Examples.ToggleGroup.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Disabled")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The group or one item can be off.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.toggle_group
        id="toggle-group-disabled-item"
        type="multiple"
        value={["bold"]}
        label={dgettext("examples", "Text formatting")}
      >
        <:item value="bold">{dgettext("examples", "Bold")}</:item>
        <:item value="italic" disabled>{dgettext("examples", "Italic")}</:item>
        <:item value="underline">{dgettext("examples", "Underline")}</:item>
      </.toggle_group>
      <.toggle_group
        id="toggle-group-disabled-all"
        disabled
        value="week"
        label={dgettext("examples", "Period")}
      >
        <:item value="day">{dgettext("examples", "Day")}</:item>
        <:item value="week">{dgettext("examples", "Week")}</:item>
        <:item value="month">{dgettext("examples", "Month")}</:item>
      </.toggle_group>
    </div>
    """
  end
end
