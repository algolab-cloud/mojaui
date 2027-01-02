defmodule Parity.Cases.Calendar do
  use Parity.Cases
  import MojaUI.Components.Calendar

  def cases do
    assigns = %{}

    [
      {"default", ~H|<.calendar id="cal" />|},
      {"single value", ~H|<.calendar id="cal" value="2026-10-16" today="2026-10-10" />|},
      {"disabled and fixed weeks",
       ~H|<.calendar id="cal" month="2026-10" disabled fixed_weeks show_outside_days={false} />|},
      {"dropdown two months",
       ~H|<.calendar id="cal" month="2026-10" months={2} page_by="page" caption="dropdown" />|},
      {"range with allow unavailable", ~H|<.calendar
  id="cal"
  mode="range"
  value={["2026-10-16", "2026-10-12"]}
  min_days={2}
  max_days={10}
  allow_unavailable
/>|},
      {"multiple empty", ~H|<.calendar id="cal" mode="multiple" month="2026-10" value={[]} />|},
      {"week starts sunday and locale",
       ~H|<.calendar id="cal" month="2026-10" week_starts_on={0} locale="en" show_week_numbers />|},
      {"round single",
       ~H|<.calendar id="cal" value="2026-10-16" day_shape="round" class="p-4" />|}
    ]
  end
end
