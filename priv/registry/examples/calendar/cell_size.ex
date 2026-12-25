defmodule MojaUI.Examples.Calendar.CellSize do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Larger cells")

  def description,
    do: dgettext("examples", "The cell size is one CSS variable, --cell-size.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center-safe overflow-x-auto p-6">
      <.calendar
        id="calendar-cell-size"
        class="rounded-md border shadow-sm [--cell-size:--spacing(9)] sm:[--cell-size:--spacing(10)]"
      />
    </div>
    """
  end
end
