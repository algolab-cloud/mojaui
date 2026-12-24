defmodule MojaUI.Examples.DateInput.Calendar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateInput
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "With a calendar")

  def description,
    do: dgettext("examples", "A typed field with a calendar beside it.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-2">
      <.label id={"#{@id}-travel-label"} for={"#{@id}-travel"}>
        {dgettext("examples", "Travel date")}
      </.label>
      <.date_input id={"#{@id}-travel"} name="travel" value="2026-12-22" calendar />
    </div>
    """
  end
end
