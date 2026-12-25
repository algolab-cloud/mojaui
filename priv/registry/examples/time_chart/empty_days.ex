defmodule MojaUI.Examples.TimeChart.EmptyDays do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.TimeChart

  def title, do: dgettext("examples", "Quiet days")

  def description,
    do: dgettext("examples", "Days with nothing keep their place, so the axis stays honest.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl">
      <.time_chart
        id={"#{@id}-chart"}
        title={dgettext("examples", "Orders in two weeks")}
        x_label={dgettext("examples", "Day")}
        every={2}
        series={[%{name: dgettext("examples", "Orders"), color: "chart-2"}]}
        data={
          for {n, day} <- Enum.with_index([4, 7, 3, 0, 0, 9, 6, 8, 5, 0, 0, 11, 7, 4], 1),
              do: %{label: to_string(day), values: [n]}
        }
      />
    </div>
    """
  end
end
