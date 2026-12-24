defmodule MojaUI.Examples.DateRangeFilter.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateRangeFilter

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The controls start on the right.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, preset: "month")}

  def handle_event("range", %{"date_range" => params}, socket),
    do: {:noreply, assign(socket, :preset, params["range"] || socket.assigns.preset)}

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="p-6">
      <.date_range_filter
        id="date-range-rtl"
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
