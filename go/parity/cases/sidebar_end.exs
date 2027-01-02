defmodule Parity.Cases.SidebarEnd do
  use Parity.Cases
  import MojaUI.Components.{SidebarEnd, Button}

  def cases do
    assigns = %{
      items: [
        %{id: "orders", label: "Orders", icon: "list-checks", patch: "?page=orders", count: 3}
      ],
      user: %{name: "Asha K.", email: "asha@example.com"}
    }

    [
      {"open details with custom title and actions",
       ~H"""
       <.sidebar_end
         id="se"
         brand="Shop"
         user={@user}
         items={@items}
         current="orders"
         details_title="Order 1"
       >
         <:actions><.button size="sm">Edit</.button></:actions>
         <:details :let={sb}>
           <p id={"d" <> sb.suffix}>Info</p>
         </:details>
         <p>Body</p>
       </.sidebar_end>
       """},
      {"closed details with default title",
       ~H"""
       <.sidebar_end
         id="se2"
         items={@items}
         details_open={false}
         on_details_open_change="det"
         details_cookie={false}
         cookie={false}
         shortcut={false}
       >
         <:details>
           <p>Hidden</p>
         </:details>
         <p>Body</p>
       </.sidebar_end>
       """}
    ]
  end
end
