defmodule Parity.Cases.SidebarFloating do
  use Parity.Cases
  import MojaUI.Components.SidebarFloating

  def cases do
    assigns = %{
      items: [
        %{id: "home", label: "Home", icon: "home", href: "/home"},
        %{id: "orders", label: "Orders", icon: "list-checks", patch: "?page=orders", count: 3}
      ],
      user: %{name: "Asha K.", email: "asha@example.com"}
    }

    [
      {"offcanvas default",
       ~H"""
       <.sidebar_floating id="sf" brand="Shop" user={@user} items={@items} current="home">
         <p>Body</p>
       </.sidebar_floating>
       """},
      {"icon collapsible with tooltips",
       ~H"""
       <.sidebar_floating
         id="sf2"
         collapsible="icon"
         items={@items}
         current="orders"
         open={false}
         cookie={false}
         shortcut={false}
       >
         <p>Body</p>
       </.sidebar_floating>
       """}
    ]
  end
end
