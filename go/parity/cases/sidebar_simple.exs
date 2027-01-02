defmodule Parity.Cases.SidebarSimple do
  use Parity.Cases
  import MojaUI.Components.{SidebarSimple, DropdownMenu, Button}

  def cases do
    assigns = %{
      items: [
        %{id: "home", label: "Home", icon: "home", href: "/home"},
        %{id: "orders", label: "Orders", icon: "list-checks", patch: "?page=orders", count: 4}
      ],
      user: %{name: "Asha K.", email: "asha@example.com"}
    }

    [
      {"default with brand, user, and actions",
       ~H"""
       <.sidebar_simple
         id="ss"
         brand="Shop"
         brand_note="Main"
         brand_icon="store"
         user={@user}
         items={@items}
         current="orders"
         class="h-96"
       >
         <:account_menu>
           <.dropdown_menu_item href="/out">Sign out</.dropdown_menu_item>
         </:account_menu>
         <:actions>
           <.button size="sm">Add</.button>
         </:actions>
         <p>Body</p>
       </.sidebar_simple>
       """},
      {"collapsed with div page tag and custom breadcrumb",
       ~H"""
       <.sidebar_simple
         id="ss2"
         items={@items}
         current="home"
         open={false}
         on_open_change="toggled"
         cookie={false}
         shortcut={false}
         page_tag="div"
         label="Nav"
         breadcrumb={[%{label: "Root"}, %{label: "Home", href: "/home"}, %{label: "Detail"}]}
       >
         <p>Body</p>
       </.sidebar_simple>
       """},
      {"empty items and empty breadcrumb",
       ~H"""
       <.sidebar_simple id="ss3" items={[]} breadcrumb={[]}>
         <p>Empty</p>
       </.sidebar_simple>
       """},
      {"user without email",
       ~H"""
       <.sidebar_simple id="ss4" items={@items} user={%{name: "Single"}}>
         <p>Body</p>
       </.sidebar_simple>
       """},
      {"layout with width, rail, and no landmark",
       ~H"""
       <.sidebar_layout id="sl" collapsible="icon" variant="inset" rail landmark={false} width="18rem">
         <:head :let={sb}>
           <div id={"h" <> sb.suffix}>Head</div>
         </:head>
         <:nav :let={sb}>
           <nav aria-label="Custom">
             <.sidebar_nav id="sl" items={@items} current="home" sb={sb} tooltips />
           </nav>
         </:nav>
         <:foot :let={sb}>
           <div id={"f" <> sb.suffix}>Foot</div>
         </:foot>
         <:beside>
           <aside>Right</aside>
         </:beside>
         <p>Body</p>
       </.sidebar_layout>
       """}
    ]
  end
end
