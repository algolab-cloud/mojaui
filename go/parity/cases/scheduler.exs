defmodule Parity.Cases.Scheduler do
  use Parity.Cases
  import MojaUI.Components.{Button, Scheduler}

  def cases do
    assigns = %{}

    [
      {"empty with custom slot and actions",
       ~H"""
       <.scheduler
         id="sc-empty"
         label="Empty board"
         resources={[]}
         date={~D[2026-12-29]}
         now={~N[2026-12-29 10:00:00]}
         waiting="always"
         waiting_label="Backlog"
         loading
       >
         <:actions>
           <.button size="sm">Add</.button>
         </:actions>
         <:empty>No resources</:empty>
       </.scheduler>
       """},
      {"empty default message",
       ~H"""
       <.scheduler
         id="sc-empty-def"
         label="Empty"
         resources={[]}
         date={~D[2026-12-29]}
         now={~N[2026-12-29 10:00:00]}
         now_line={false}
       />
       """},
      {"icons avatars badges select and weeks view",
       ~H"""
       <.scheduler
         id="sc-full"
         label="Board"
         date={~D[2026-12-29]}
         view="weeks"
         now={~N[2026-12-29 10:00:00]}
         week_starts_on={1}
         legend={false}
         conflicts={false}
         movable={false}
         resizable={false}
         on_select="pick"
         on_resource_select="pick_row"
         categories={[%{value: "a", label: "Work", tone: "success"}]}
         resources={[
           %{value: "r/1", label: "Van 1", icon: "truck"},
           %{value: "r2", label: "Amina", avatar: "/images/avatar.png"}
         ]}
         events={[
           %{
             value: "e/1",
             label: "Trip",
             resource: "r/1",
             category: "a",
             icon: "clock",
             badge: "VIP",
             start: ~N[2026-12-29 09:00:00],
             end: ~N[2026-12-30 12:00:00]
           },
           %{
             value: "w1",
             label: "Later",
             note: "Check",
             minutes: 90,
             category: "a",
             badge: "New"
           }
         ]}
       />
       """},
      {"custom resource slot and waiting none",
       ~H"""
       <.scheduler
         id="sc-slot"
         label="Custom"
         date={~D[2026-12-29]}
         view="day"
         now={~N[2026-12-29 10:00:00]}
         waiting="none"
         resources={[%{value: "r1", label: "Row 1"}]}
         events={[%{value: "w1", label: "Unplanned", minutes: 45}]}
       >
         <:resource :let={r}>
           <strong>{r.label}</strong>
         </:resource>
       </.scheduler>
       """}
    ]
  end
end
