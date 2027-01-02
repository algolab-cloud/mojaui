defmodule Parity.Cases.SidebarTeams do
  use Parity.Cases
  import MojaUI.Components.{SidebarTeams, DropdownMenu}

  def cases do
    assigns = %{
      teams: [
        %{id: "a", name: "Alpha", note: "4 people", icon: "building-2"},
        %{id: "b", name: "Beta", icon: "shopping-cart"}
      ],
      items: [
        %{
          id: "work",
          label: "Work",
          icon: "layout-dashboard",
          children: [%{id: "orders", label: "Orders", patch: "?page=orders"}]
        }
      ],
      projects: [%{id: "p1", label: "Shop", patch: "?page=p1"}]
    }

    [
      {"multiple teams with actions and project menu",
       ~H"""
       <.sidebar_teams
         id="st"
         teams={@teams}
         team="b"
         on_team="pick"
         items={@items}
         items_title="Main"
         current="orders"
         projects={@projects}
         projects_title="Work"
       >
         <:team_actions>
           <.dropdown_menu_item>Add</.dropdown_menu_item>
         </:team_actions>
         <:project_menu :let={p}>
           <.dropdown_menu_item value={p.id}>Open</.dropdown_menu_item>
         </:project_menu>
         <p>Body</p>
       </.sidebar_teams>
       """},
      {"single team without projects and loading",
       ~H"""
       <.sidebar_teams
         id="st2"
         teams={[%{id: "a", name: "Solo"}]}
         items={[]}
         loading
         cookie={false}
         shortcut={false}
       >
         <p>Wait</p>
       </.sidebar_teams>
       """}
    ]
  end
end
