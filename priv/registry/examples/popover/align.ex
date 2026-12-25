defmodule MojaUI.Examples.Popover.Align do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover

  def title, do: dgettext("examples", "Align")

  def description,
    do: dgettext("examples", "Line the panel up with the start, centre or end of its button.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-4 py-24">
      <.popover
        :for={
          {align, label} <- [
            {"start", dgettext("examples", "Start")},
            {"center", dgettext("examples", "Centre")},
            {"end", dgettext("examples", "End")}
          ]
        }
        id={"#{@id}-#{align}"}
      >
        <.popover_trigger for={"#{@id}-#{align}"}>{label}</.popover_trigger>
        <.popover_content for={"#{@id}-#{align}"} align={align} class="w-48 text-sm">
          {dgettext("examples", "Lined up with its button.")}
        </.popover_content>
      </.popover>
    </div>
    """
  end
end
