defmodule MojaUI.Examples.FunnelChart.Colors do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FunnelChart

  def title, do: dgettext("examples", "Stage colours and text values")

  def description,
    do: dgettext("examples", "Stage colours and values written as text.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.funnel_chart
        id={"#{@id}-chart"}
        class="h-40"
        label={dgettext("examples", "Calls by outcome")}
        stages={[
          %{label: dgettext("examples", "Calls"), value: 800, display_value: "800"},
          %{label: dgettext("examples", "Answered"), value: 720, color: "chart-2"},
          %{label: dgettext("examples", "Resolved"), value: 500, color: "chart-3"}
        ]}
      />
    </div>
    """
  end
end
