defmodule MojaUI.Examples.AppInbox.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AppInbox
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Textarea

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Folders, a list and the open message")

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, q: "", unread: false, sent: nil, read: [])}

  @impl true
  def update(assigns, socket) do
    # An open message is read.
    id = get_in(assigns, [:query, "message"])

    {:ok,
     socket |> assign(assigns) |> update(:read, &if(id && id not in &1, do: [id | &1], else: &1))}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket), do: {:noreply, assign(socket, q: q)}

  def handle_event("unread", %{"value" => value}, socket),
    do: {:noreply, assign(socket, unread: value == "unread")}

  # An example only: a host sends the answer here.
  def handle_event("reply", _params, socket),
    do: {:noreply, assign(socket, sent: socket.assigns.query["message"])}

  @impl true
  def render(assigns) do
    folder = assigns[:query]["folder"] || "inbox"
    all = messages(folder)

    assigns =
      assign(assigns,
        folder: folder,
        found: found(all, assigns.q, assigns.unread, assigns.read),
        message: Enum.find(all, &(&1.id == assigns[:query]["message"]))
      )

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.app_inbox
        id={"#{@id}-block"}
        folders={folders()}
        folder={@folder}
        messages={@found}
        message={@message}
        back={"?folder=" <> @folder}
        search={@q}
        on_search="search"
        unread={@unread}
        on_unread="unread"
        target={@myself}
        class="h-full"
      >
        <:folders_top>
          <.button size="sm" class="w-full max-sm:h-10">
            <.icon name="plus" />{dgettext("examples", "Write")}
          </.button>
        </:folders_top>
        <:body :let={m}>
          <p :for={line <- m.text}>{line}</p>
        </:body>
        <:actions>
          <.button
            variant="ghost"
            size="icon"
            label={dgettext("examples", "Archive")}
            title={dgettext("examples", "Archive")}
          >
            <.icon name="archive" />
          </.button>
          <.button
            variant="ghost"
            size="icon"
            label={dgettext("examples", "Delete")}
            title={dgettext("examples", "Delete")}
          >
            <.icon name="trash-2" />
          </.button>
        </:actions>
        <:reply :let={m}>
          <form id={"#{@id}-reply-#{m.id}"} phx-submit="reply" phx-target={@myself} class="grid gap-3">
            <.textarea
              id={"#{@id}-reply-text-#{m.id}"}
              name="text"
              value=""
              rows="3"
              required
              aria-label={dgettext("examples", "Your answer")}
              placeholder={dgettext("examples", "Answer %{name}", name: m.from)}
            />
            <div class="flex items-center justify-between gap-4">
              <p role="status" class="text-sm text-muted-foreground">
                {if @sent == m.id, do: dgettext("examples", "Sent.")}
              </p>
              <.button type="submit" size="sm" class="max-sm:h-10">
                <.icon name="reply" />{dgettext("examples", "Answer")}
              </.button>
            </div>
          </form>
        </:reply>
      </.app_inbox>
    </div>
    """
  end

  defp folders do
    [
      %{
        id: "inbox",
        label: dgettext("examples", "Inbox"),
        icon: "inbox",
        patch: "?folder=inbox",
        count: 2
      },
      %{
        id: "starred",
        label: dgettext("examples", "Starred"),
        icon: "star",
        patch: "?folder=starred"
      },
      %{id: "sent", label: dgettext("examples", "Sent"), icon: "send", patch: "?folder=sent"},
      %{
        id: "archive",
        label: dgettext("examples", "Archive"),
        icon: "archive",
        patch: "?folder=archive"
      },
      %{id: "bin", label: dgettext("examples", "Bin"), icon: "trash-2", patch: "?folder=bin"}
    ]
  end

  defp found(messages, q, unread, read) do
    q = String.downcase(q)

    for message <- messages,
        message = Map.update!(message, :unread, &(&1 and message.id not in read)),
        message.unread or not unread,
        String.contains?(String.downcase(message.from <> " " <> message.subject), q),
        do: message
  end

  defp messages("inbox") do
    [
      message("1", "Asha K.", dgettext("examples", "Order A-1041 is ready?"), "10:42", true, [
        dgettext("examples", "Hello, I ordered two chairs on Monday."),
        dgettext("examples", "Are they ready? I can come for them this afternoon, before five."),
        dgettext("examples", "Thank you.")
      ])
      |> Map.put(:tags, [dgettext("examples", "Orders")]),
      message("2", "Neema J.", dgettext("examples", "Receipt for yesterday"), "09:15", true, [
        dgettext("examples", "Good morning. I paid in cash yesterday and forgot the receipt."),
        dgettext("examples", "Can you send it to this address?")
      ]),
      message(
        "3",
        "Juma R.",
        dgettext("examples", "New delivery address"),
        dgettext("examples", "Yesterday"),
        false,
        [
          dgettext(
            "examples",
            "We have moved. Please bring the next order to the new shop, beside the post office."
          ),
          dgettext("examples", "The phone number is the same.")
        ]
      )
      |> Map.put(:tags, [dgettext("examples", "Delivery"), dgettext("examples", "Orders")]),
      message(
        "4",
        "Rehema S.",
        dgettext("examples", "Price for twenty chairs"),
        dgettext("examples", "Yesterday"),
        false,
        [
          dgettext(
            "examples",
            "We are opening a small restaurant and need twenty chairs and five tables."
          ),
          dgettext("examples", "What is your best price, and how long does it take?")
        ]
      ),
      message(
        "5",
        "Daudi L.",
        dgettext("examples", "Thank you"),
        dgettext("examples", "Monday"),
        false,
        [
          dgettext("examples", "The table came on time and looks very good.")
        ]
      )
    ]
  end

  defp messages(_folder), do: []

  defp message(id, from, subject, time, unread, text) do
    %{
      id: id,
      from: from,
      email: String.downcase(hd(String.split(from))) <> "@example.com",
      subject: subject,
      preview: Enum.join(text, " "),
      time: time,
      unread: unread,
      text: text,
      patch: "?folder=inbox&message=" <> id
    }
  end
end
