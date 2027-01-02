defmodule Parity.Cases.AppInbox do
  use Parity.Cases
  import MojaUI.Components.AppInbox
  import MojaUI.Components.Button

  def cases do
    folders = [
      %{id: "inbox", label: "Inbox", icon: "inbox", patch: "?f=inbox", count: 3},
      %{id: "sent", label: "Sent", href: "/sent"}
    ]

    messages = [
      %{
        id: "1",
        from: "Asha K.",
        email: "asha@example.com",
        subject: "Hello",
        preview: "First line",
        time: "10:00",
        unread: true,
        tags: ["Work"],
        patch: "?m=1"
      },
      %{
        id: "2",
        from: "Juma",
        subject: "Update",
        time: "09:00",
        href: "/m/2"
      }
    ]

    assigns = %{folders: folders, messages: messages, open: hd(messages)}

    [
      {"open message with search and unread",
       ~H"""
       <.app_inbox
         id="ai"
         folders={@folders}
         folder="inbox"
         messages={@messages}
         message={@open}
         back="?f=inbox"
         search="hi"
         on_search="search"
         unread
         on_unread="unread"
         class="h-96"
       >
         <:folders_top><.button size="sm">New</.button></:folders_top>
         <:body :let={m}>
           <p>Body {m.id}</p>
         </:body>
         <:actions :let={m}><.button size="sm">Act {m.id}</.button></:actions>
         <:reply :let={m}>
           <p>Reply {m.id}</p>
         </:reply>
       </.app_inbox>
       """},
      {"filtered empty",
       ~H"""
       <.app_inbox id="ai" messages={[]} search="zzz" on_search="search">
         <:body></:body>
       </.app_inbox>
       """},
      {"custom error",
       ~H"""
       <.app_inbox id="ai" messages={[]} error="Offline" on_retry="retry">
         <:body></:body>
       </.app_inbox>
       """}
    ]
  end
end
