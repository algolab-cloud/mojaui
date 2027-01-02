defmodule Parity.Cases.SidebarTopbar do
  use Parity.Cases
  import MojaUI.Components.{SidebarTopbar, Button}

  def cases do
    assigns = %{
      items: [
        %{
          id: "work",
          label: "Work",
          icon: "layout-dashboard",
          children: [%{id: "overview", label: "Overview", patch: "?page=overview"}]
        }
      ],
      secondary: [%{id: "help", label: "Help", icon: "life-buoy", href: "/help"}],
      user: %{name: "Asha K.", email: "asha@example.com"}
    }

    [
      {"full topbar with search and actions",
       ~H"""
       <.sidebar_topbar
         id="stb"
         brand="Shop"
         items={@items}
         secondary={@secondary}
         current="overview"
         user={@user}
         search=""
         on_search="find"
       >
         <:actions><.button size="sm">New</.button></:actions>
         <p>Body</p>
       </.sidebar_topbar>
       """},
      {"loading without brand or search",
       ~H"""
       <.sidebar_topbar id="stb2" items={[]} loading cookie={false} shortcut={false}>
         <p>Wait</p>
       </.sidebar_topbar>
       """}
    ]
  end
end
