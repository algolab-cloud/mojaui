defmodule MojaUI.Examples.FunnelChart.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FunnelChart

  def title, do: dgettext("examples", "Bills from issued to paid")

  def description,
    do: dgettext("examples", "How many get through each step, with the share that stays.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.funnel_chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Bills from issued to paid")}
        stages={[
          %{label: dgettext("examples", "Issued"), value: 1200},
          %{label: dgettext("examples", "Opened"), value: 960},
          %{label: dgettext("examples", "Promised"), value: 610},
          %{label: dgettext("examples", "Paid in full"), value: 540}
        ]}
      />
    </div>
    """
  end
end
