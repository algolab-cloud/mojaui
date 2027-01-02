defmodule Parity.Cases.TimeInput do
  use Parity.Cases
  import MojaUI.Components.{Field, TimeInput}

  def cases do
    assigns = %{}

    [
      {"24h empty", ~H|<.time_input id="t" name="t" label="Time" />|},
      {"24h value sm", ~H|<.time_input id="t" name="t" value="09:05" size="sm" label="Time" />|},
      {"12h morning", ~H|<.time_input
  id="t"
  name="t"
  value="00:15"
  hour_cycle="12"
  min="08:00"
  max="20:30"
  minute_step={15}
  label="Time"
/>|},
      {"12h afternoon",
       ~H|<.time_input id="t" name="t" value="14:45" hour_cycle="12" label="Time" />|},
      {"12h empty", ~H|<.time_input id="t" name="t" hour_cycle="12" label="Time" />|},
      {"disabled required",
       ~H|<.time_input id="t" name="t" value="12:00" disabled required class="w-40" label="Time" />|},
      {"invalid value", ~H|<.time_input id="t" name="t" value="99:99" label="Time" />|},
      {"with an error",
       ~H"""
       <.field
         :let={c}
         id="t"
         name="t"
         label="Opens"
         value=""
         description="24 hour"
         errors={["Required"]}
       >
         <.time_input {c} />
       </.field>
       """}
    ]
  end
end
