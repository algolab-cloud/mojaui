defmodule Parity.Cases.SidebarIcons do
  use Parity.Cases
  import MojaUI.Components.SidebarIcons

  def cases do
    assigns = %{
      items: [
        %{id: "home", label: "Home", icon: "home", href: "/home"},
        %{id: "orders", label: "Orders", icon: "list-checks", patch: "?page=orders", count: 3}
      ],
      user: %{name: "Asha K.", email: "asha@example.com"}
    }

    [
      {"expanded default",
       ~H"""
       <.sidebar_icons id="si" brand="Shop" user={@user} items={@items} current="home">
         <p>Body</p>
       </.sidebar_icons>
       """},
      {"collapsed with on_open_change",
       ~H"""
       <.sidebar_icons
         id="si2"
         items={@items}
         current="orders"
         open={false}
         on_open_change="toggled"
         cookie={false}
         shortcut={false}
       >
         <p>Body</p>
       </.sidebar_icons>
       """}
    ]
  end
end
