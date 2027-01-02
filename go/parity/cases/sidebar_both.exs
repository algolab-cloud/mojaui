defmodule Parity.Cases.SidebarBoth do
  use Parity.Cases
  import MojaUI.Components.{SidebarBoth, Button}

  def cases do
    assigns = %{
      items: [%{id: "today", label: "Today", icon: "house", patch: "?page=today"}],
      favourites: [%{id: "plan", label: "Plan", icon: "file", patch: "?page=plan"}],
      folders: [
        %{
          id: "team",
          label: "Team",
          icon: "folder",
          children: [%{id: "rota", label: "Rota", href: "/rota"}]
        }
      ],
      events: [
        %{time: "09:00", title: "Standup", note: "Room 2"},
        %{time: "14:00", title: "Review"}
      ]
    }

    [
      {"full with planner foot and events",
       ~H"""
       <.sidebar_both
         id="sb"
         brand="Notes"
         items={@items}
         favourites={@favourites}
         favourites_title="Starred"
         folders={@folders}
         folders_title="Spaces"
         current="rota"
         day="2026-10-16"
         on_day="day"
         events={@events}
         planner_title="Day"
       >
         <:planner_foot :let={s}><.button id={"add" <> s.suffix} size="sm">Add</.button></:planner_foot>
         <p>Body</p>
       </.sidebar_both>
       """},
      {"closed planner loading",
       ~H"""
       <.sidebar_both
         id="sb2"
         items={[]}
         day="2026-10-16"
         planner_open={false}
         on_planner_open_change="pl"
         planner_cookie={false}
         loading
         cookie={false}
         shortcut={false}
       >
         <p>Wait</p>
       </.sidebar_both>
       """}
    ]
  end
end
