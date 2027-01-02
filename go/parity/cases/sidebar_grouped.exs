defmodule Parity.Cases.SidebarGrouped do
  use Parity.Cases
  import MojaUI.Components.SidebarGrouped

  def cases do
    assigns = %{
      groups: [
        %{
          id: "work",
          label: "Work",
          items: [
            %{
              id: "orders",
              label: "Orders",
              icon: "list-checks",
              patch: "?page=orders",
              count: 3
            },
            %{id: "calls", label: "Calls", icon: "phone", href: "/calls", count: 2}
          ]
        },
        %{
          id: "admin",
          label: "Admin",
          open: false,
          items: [
            %{id: "team", label: "Team", icon: "users", href: "/team"}
          ]
        }
      ]
    }

    [
      {"uncontrolled opens group containing current",
       ~H"""
       <.sidebar_grouped id="sg" brand="Shop" groups={@groups} current="team">
         <p>Body</p>
       </.sidebar_grouped>
       """},
      {"controlled honors closed even with current",
       ~H"""
       <.sidebar_grouped
         id="sg2"
         groups={@groups}
         current="team"
         on_group_open_change="grp"
         cookie={false}
         shortcut={false}
       >
         <p>Body</p>
       </.sidebar_grouped>
       """}
    ]
  end
end
