defmodule MojaUI.Examples.FunnelChart.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FunnelChart

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The labels start on the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xl p-6">
      <.funnel_chart
        id="funnel-rtl"
        label={dgettext("examples", "Sign ups")}
        stages={[
          %{label: dgettext("examples", "Visited"), value: 800},
          %{label: dgettext("examples", "Started"), value: 420},
          %{label: dgettext("examples", "Finished"), value: 260}
        ]}
      />
    </div>
    """
  end
end
