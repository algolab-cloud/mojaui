defmodule MojaUI.Examples.Label.Checkbox do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "With a checkbox")

  def description,
    do: dgettext("examples", "Pressing the label ticks the box.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-2">
      <.checkbox id={"#{@id}-news"} name="news" />
      <.label for={"#{@id}-news"}>{dgettext("examples", "Send me price changes")}</.label>
    </div>
    """
  end
end
