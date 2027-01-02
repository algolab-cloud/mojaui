defmodule Parity.Cases.DatePicker do
  use Parity.Cases
  import MojaUI.Components.{DatePicker, Field}

  def cases do
    assigns = %{}

    [
      {"single empty", ~H|<.date_picker id="dp" name="due" label="Due" />|},
      {"single value sm", ~H|<.date_picker
  id="dp"
  name="due"
  value="2026-10-16"
  size="sm"
  side="top"
  align="end"
  label="Due"
  class="w-60"
  content_class="p-1"
/>|},
      {"single disabled required", ~H|<.date_picker
  id="dp"
  name="due"
  value="2026-10-16"
  disabled
  required
  placeholder="Choose"
  label="Due"
/>|},
      {"single with presets",
       ~H"""
       <.date_picker id="dp" name="due" value="2026-10-16" show_today today="2026-10-16" label="Due">
         <:preset value="2026-10-23">Next week</:preset>
       </.date_picker>
       """},
      {"single with bounds and dropdown", ~H|<.date_picker
  id="dp"
  name="due"
  min="2026-01-01"
  max="2026-12-31"
  unavailable={["2026-10-20"]}
  caption="dropdown"
  week_starts_on={1}
  label="Due"
/>|},
      {"single with time",
       ~H|<.date_picker id="dp" name="at" value="2026-10-16T14:30" time default_time="08:00" label="When" />|},
      {"single with time empty",
       ~H|<.date_picker id="dp" name="at" time default_time="08:00" label="When" />|},
      {"range empty", ~H|<.date_picker id="dp" mode="range" name="stay" label="Stay" />|},
      {"range value with periods",
       ~H"""
       <.date_picker
         id="dp"
         mode="range"
         name="stay"
         end_name="stay_end"
         value={{"2026-10-12", "2026-10-16"}}
         min_days={2}
         max_days={14}
         periods={["today", "yesterday", "last_7_days"]}
         today="2026-10-16"
         label="Stay"
       >
         <:preset value={{"2026-10-01", "2026-10-31"}}>October</:preset>
       </.date_picker>
       """},
      {"with an error",
       ~H"""
       <.field
         :let={c}
         id="dp"
         name="due"
         label="Due"
         value=""
         description="Required date"
         errors={["Required"]}
       >
         <.date_picker {c} />
       </.field>
       """}
    ]
  end
end
