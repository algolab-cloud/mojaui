defmodule Parity.Cases.DateInput do
  use Parity.Cases
  import MojaUI.Components.{DateInput, Field}

  def cases do
    assigns = %{}

    [
      {"empty", ~H|<.date_input id="d" name="d" label="Date" />|},
      {"value sm", ~H|<.date_input id="d" name="d" value="2026-12-22" size="sm" label="Date" />|},
      {"mdy order", ~H|<.date_input
  id="d"
  name="d"
  value="2026-12-22"
  order="mdy"
  min="2026-01-01"
  max="2027-12-31"
  label="Date"
/>|},
      {"ymd order",
       ~H|<.date_input id="d" name="d" value="2026-12-22" order="ymd" label="Date" />|},
      {"calendar label caption",
       ~H|<.date_input id="d" name="d" value="2026-12-22" calendar caption="label" size="sm" label="Date" />|},
      {"disabled required", ~H|<.date_input
  id="d"
  name="d"
  value="2026-12-22"
  calendar
  disabled
  required
  class="w-48"
  label="Date"
/>|},
      {"invalid value", ~H|<.date_input id="d" name="d" value="2025-02-31" label="Date" />|},
      {"with an error",
       ~H"""
       <.field
         :let={c}
         id="d"
         name="d"
         label="Born"
         value=""
         description="Day first"
         errors={["Required"]}
       >
         <.date_input {c} calendar />
       </.field>
       """}
    ]
  end
end
