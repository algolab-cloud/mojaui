defmodule Parity.Cases.Gantt do
  use Parity.Cases
  import MojaUI.Components.Gantt

  def cases do
    tasks = [
      %{
        id: "g1",
        label: "Phase 1",
        children: [
          %{id: "t1", label: "Design", start: ~D[2026-10-05], end: ~D[2026-10-09], progress: 100},
          %{
            id: "t2",
            label: "Build",
            start: ~D[2026-10-08],
            end: ~D[2026-10-15],
            progress: 40,
            after: ["t1"],
            tone: "chart-2",
            planned: {~D[2026-10-08], ~D[2026-10-12]}
          },
          %{
            id: "m1",
            label: "Launch",
            start: ~D[2026-10-16],
            milestone: true,
            tentative: true,
            after: ["t2"],
            tone: "success"
          }
        ]
      },
      %{id: "t3", label: "No dates"}
    ]

    assigns = %{tasks: tasks}

    [
      {"empty default", ~H|<.gantt id="g" label="Plan" tasks={[]} />|},
      {"loading with rows",
       ~H|<.gantt id="g" label="Plan" tasks={@tasks} today={~D[2026-10-12]} loading />|},
      {"no controls no links no marks no tooltip",
       ~H"""
       <.gantt
         id="g"
         label="Plan"
         tasks={@tasks}
         today={false}
         controls={false}
         links={false}
         marks={false}
         tooltip={false}
         days_off={[]}
       />
       """},
      {"closed branch and open_change",
       ~H"""
       <.gantt
         id="g"
         label="Plan"
         tasks={@tasks}
         today={~D[2026-10-12]}
         open={[]}
         on_open_change="open"
         bar_label="none"
         shortcuts={false}
         on_scale_change="scale"
       />
       """},
      {"bar_label inside and editable subset",
       ~H"""
       <.gantt
         id="g"
         label="Plan"
         tasks={@tasks}
         today={~D[2026-10-12]}
         bar_label="inside"
         editable={~w(move resize)}
         on_change="change"
         snap={2}
         scroll_to={~D[2026-10-10]}
         week_starts_on={1}
       />
       """},
      {"custom bar and tooltip slots",
       ~H"""
       <.gantt id="g" label="Plan" tasks={@tasks} today={~D[2026-10-12]} baseline>
         <:bar :let={b}><strong>{b.label}</strong></:bar>
         <:tooltip_content :let={b}><span>{b.label}</span></:tooltip_content>
       </.gantt>
       """}
    ]
  end
end
