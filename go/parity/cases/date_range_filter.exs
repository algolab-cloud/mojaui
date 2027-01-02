defmodule Parity.Cases.DateRangeFilter do
  use Parity.Cases
  import MojaUI.Components.DateRangeFilter

  @options [
    {"This month", "this_month"},
    {"Last month", "last_month"},
    {"Custom", "custom"}
  ]

  def cases do
    assigns = %{options: @options}

    [
      {"preset default",
       ~H|<.date_range_filter id="dr" preset="last_month" options={@options} />|},
      {"preset with summary and custom label", ~H|<.date_range_filter
  id="dr"
  preset="this_month"
  options={@options}
  summary="October 2026"
  label="Period"
  on_change="changed"
  class="gap-4"
/>|},
      {"custom with dates", ~H|<.date_range_filter
  id="dr"
  preset="custom"
  from={~D[2026-09-01]}
  to={~D[2026-09-30]}
  options={@options}
  summary="September"
/>|},
      {"custom reversed dates",
       ~H|<.date_range_filter id="dr" preset="custom" from="2026-09-30" to="2026-09-01" options={@options} />|},
      {"custom invalid dates",
       ~H|<.date_range_filter id="dr" preset="custom" from="not-a-date" to="2026-02-31" options={@options} />|},
      {"custom one valid date",
       ~H|<.date_range_filter id="dr" preset="custom" from="bad" to="2026-09-30" options={@options} />|}
    ]
  end
end
