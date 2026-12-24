defmodule MojaUI.Examples.Checkbox.Indeterminate do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Indeterminate")

  def description,
    do: dgettext("examples", "A third state for \"some of the items\".")

  @rows ~w(mon tue wed)

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:picked, fn -> MapSet.new(["tue"]) end)}
  end

  # The server owns the state: "all" is on when every row is, off when none is,
  # and indeterminate in between.
  def handle_event("toggle_all", _params, socket) do
    picked =
      if MapSet.size(socket.assigns.picked) == length(@rows),
        do: MapSet.new(),
        else: MapSet.new(@rows)

    {:noreply, assign(socket, :picked, picked)}
  end

  def handle_event("toggle", %{"row" => row}, socket) do
    picked = socket.assigns.picked

    picked =
      if MapSet.member?(picked, row),
        do: MapSet.delete(picked, row),
        else: MapSet.put(picked, row)

    {:noreply, assign(socket, :picked, picked)}
  end

  def render(assigns) do
    count = MapSet.size(assigns.picked)

    assigns =
      assigns
      |> assign(:rows, [
        {"mon", dgettext("examples", "Monday")},
        {"tue", dgettext("examples", "Tuesday")},
        {"wed", dgettext("examples", "Wednesday")}
      ])
      |> assign(:all?, count == length(@rows))
      |> assign(:some?, count > 0 and count < length(@rows))

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-3">
      <div class="flex items-center gap-3">
        <.checkbox
          id={"#{@id}-all"}
          checked={@all?}
          indeterminate={@some?}
          phx-click="toggle_all"
          phx-target={@myself}
        />
        <.label for={"#{@id}-all"}>{dgettext("examples", "All days")}</.label>
      </div>
      <div :for={{row, name} <- @rows} class="ms-7 flex items-center gap-3">
        <.checkbox
          id={"#{@id}-#{row}"}
          checked={MapSet.member?(@picked, row)}
          phx-click="toggle"
          phx-value-row={row}
          phx-target={@myself}
        />
        <.label for={"#{@id}-#{row}"}>{name}</.label>
      </div>
    </div>
    """
  end
end
