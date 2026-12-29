defmodule MojaUI.Examples.Spreadsheet.Readonly do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spreadsheet

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "To read and copy")

  def description,
    do:
      dgettext(
        "examples",
        "No column has a kind, so nothing can be typed. A range still copies and adds up."
      )

  def mount(socket), do: {:ok, assign(socket, table: TableQuery.new())}

  # nothing can be changed, so an event here is not from the grid
  def handle_event("edit", _params, socket), do: {:noreply, socket}

  defp readings do
    for {place, n} <-
          Enum.with_index([
            dgettext("examples", "Main tank"),
            dgettext("examples", "Roof tank"),
            dgettext("examples", "Garden")
          ]) do
      %{
        id: n,
        place: place,
        morning: 1240 - n * 310,
        noon: 1105 - n * 280,
        evening: 980 - n * 265
      }
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.spreadsheet
        id="readings"
        label={dgettext("examples", "Water in litres")}
        rows={readings()}
        query={@table}
        on_edit="edit"
        target={@myself}
      >
        <:col label={dgettext("examples", "Place")} key="place" width={160} />
        <:col label={dgettext("examples", "Morning")} key="morning" align="end" />
        <:col label={dgettext("examples", "Noon")} key="noon" align="end" />
        <:col label={dgettext("examples", "Evening")} key="evening" align="end" />
      </.spreadsheet>
    </div>
    """
  end
end
