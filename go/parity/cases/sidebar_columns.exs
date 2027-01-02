defmodule Parity.Cases.SidebarColumns do
  use Parity.Cases
  import MojaUI.Components.SidebarColumns

  def cases do
    assigns = %{
      sections: [
        %{id: "inbox", label: "Inbox", icon: "inbox"},
        %{id: "sent", label: "Sent", icon: "mail"}
      ],
      entries: [
        %{
          title: "Asha K.",
          sub: "Hello",
          value: "10:00",
          unread: true,
          current: true,
          patch: "?id=1"
        },
        %{title: "Juma R.", href: "/m/2"}
      ]
    }

    [
      {"with filters and entries",
       ~H"""
       <.sidebar_columns
         id="sc"
         brand="Mail"
         sections={@sections}
         section="inbox"
         on_section="sec"
         entries={@entries}
         search="as"
         on_search="find"
         unread={true}
         on_unread="tog"
       >
         <p>Body</p>
       </.sidebar_columns>
       """},
      {"empty without filters",
       ~H"""
       <.sidebar_columns
         id="sc2"
         sections={@sections}
         section="sent"
         on_section="sec"
         entries={[]}
         cookie={false}
         shortcut={false}
       >
         <p>Empty</p>
       </.sidebar_columns>
       """}
    ]
  end
end
