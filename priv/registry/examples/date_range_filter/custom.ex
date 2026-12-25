defmodule MojaUI.Examples.DateRangeFilter.Custom do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateRangeFilter

  def title, do: dgettext("examples", "Custom range")

  def description,
    do: dgettext("examples", "Two pickers limit each other so the range is never backwards.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, preset: "custom")}

  def handle_event("range", %{"date_range" => params}, socket),
    do: {:noreply, assign(socket, :preset, params["range"] || socket.assigns.preset)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.date_range_filter
        id="date-range-custom"
        preset={@preset}
        from={~D[2027-03-01]}
        to={~D[2027-03-31]}
        options={[
          {dgettext("examples", "Today"), "today"},
          {dgettext("examples", "This week"), "week"},
          {dgettext("examples", "This month"), "month"},
          {dgettext("examples", "Custom"), "custom"}
        ]}
        on_change="range"
        target={@myself}
      />
    </div>
    """
  end
end
