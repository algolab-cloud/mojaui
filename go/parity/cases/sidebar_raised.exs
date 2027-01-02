defmodule Parity.Cases.SidebarRaised do
  use Parity.Cases
  import MojaUI.Components.SidebarRaised

  def cases do
    assigns = %{
      groups: [
        %{
          id: "work",
          label: "Work",
          items: [%{id: "orders", label: "Orders", icon: "list-checks", patch: "?page=orders"}]
        },
        %{
          id: "misc",
          items: [%{id: "other", label: "Other", href: "/other"}]
        }
      ],
      secondary: [%{id: "help", label: "Help", icon: "life-buoy", href: "/help"}]
    }

    [
      {"groups with secondary and unlabeled group",
       ~H"""
       <.sidebar_raised id="sr" brand="Shop" groups={@groups} secondary={@secondary} current="orders">
         <p>Body</p>
       </.sidebar_raised>
       """},
      {"loading state",
       ~H"""
       <.sidebar_raised id="sr2" groups={[]} loading cookie={false} shortcut={false}>
         <p>Wait</p>
       </.sidebar_raised>
       """}
    ]
  end
end
