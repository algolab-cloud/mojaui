defmodule MojaUI.Examples.DateRangeFilter.Summary do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateRangeFilter

  def title, do: dgettext("examples", "With a summary")

  def description,
    do: dgettext("examples", "The range written in words after the controls.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, preset: "month")}

  def handle_event("range", %{"date_range" => params}, socket),
    do: {:noreply, assign(socket, :preset, params["range"] || socket.assigns.preset)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.date_range_filter
        id="date-range-summary"
        preset={@preset}
        from={~D[2027-03-01]}
        to={~D[2027-03-31]}
        options={[
          {dgettext("examples", "Today"), "today"},
          {dgettext("examples", "This week"), "week"},
          {dgettext("examples", "This month"), "month"},
          {dgettext("examples", "Custom"), "custom"}
        ]}
        summary={dgettext("examples", "1 to 31 March 2027")}
        on_change="range"
        target={@myself}
      />
    </div>
    """
  end
end
