defmodule MojaUIDocsWeb.ShowcaseChat do
  @moduledoc """
  A chat with an assistant that pretends (`MojaUIDocs.PretendChat`). The answer
  is written by a process of its own, whose id is in the address: a reload or a
  lost connection does not end it. `ShowcaseLive` hands on what that process
  sends.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Item
  import MojaUI.Components.Marker
  import MojaUI.Components.Message
  import MojaUI.Components.MessageScroller
  import MojaUI.Components.PromptInput
  import MojaUI.Components.Trace
  import MojaUIDocsWeb.PageComponents, only: [copy_button: 1]

  alias MojaUIDocs.PretendChat
  alias Phoenix.LiveView.JS

  @none %{id: nil, turns: [], state: :ready}

  @impl true
  def mount(socket), do: {:ok, socket |> assign(:note, nil) |> put(@none)}

  # A change, sent on by the page. One from a conversation that was left is late.
  @impl true
  def update(%{chat: %{id: id} = chat}, %{assigns: %{chat: %{id: id}}} = socket),
    do: {:ok, put(socket, chat)}

  def update(%{chat: _other}, socket), do: {:ok, socket}

  def update(assigns, socket),
    do: {:ok, socket |> assign(:id, assigns.id) |> open(assigns.params["chat"])}

  defp open(%{assigns: %{chat: %{id: id}}} = socket, id), do: socket

  defp open(socket, id) do
    if socket.assigns.chat.id, do: PretendChat.leave(socket.assigns.chat.id)
    # Listen first, then read: a word that comes in between is in what is read.
    if id && connected?(socket), do: PretendChat.listen(id)

    case id && PretendChat.read(id) do
      nil ->
        if id && connected?(socket), do: PretendChat.leave(id)

        socket
        |> assign(:note, id && dgettext("pages", "That conversation has ended."))
        |> put(@none)

      chat ->
        socket |> assign(:note, nil) |> put(chat)
    end
  end

  # What the page draws is worked out here and not in `render`: a value made there
  # counts as changed each time, and is sent again with every word. For the same
  # reason an entry of the list has in it all that it needs.
  defp put(socket, chat) do
    last = length(chat.turns)

    turns =
      for turn <- chat.turns,
          do: Map.put(turn, :state, if(turn.id == last, do: chat.state, else: :ready))

    asked = for %{role: :user, text: text} <- chat.turns, do: text

    assign(socket,
      chat: chat,
      turns: turns,
      questions: for({_, text} <- PretendChat.questions(), text not in asked, do: text),
      busy: chat.state in [:answering, :waiting],
      full: PretendChat.full?(chat),
      said: if(turns != [], do: said(chat.state))
    )
  end

  @impl true
  def handle_event("ask", %{"prompt" => text}, socket) when is_binary(text) do
    with nil <- socket.assigns.chat.id && PretendChat.ask(socket.assigns.chat.id, text),
         {:ok, id} <- PretendChat.start() do
      PretendChat.ask(id, text)
      {:noreply, push_patch(socket, to: "/examples/chat?chat=" <> id)}
    else
      {:error, :full} ->
        {:noreply,
         assign(
           socket,
           :note,
           dgettext("pages", "Too many conversations are open. Try again in a few minutes.")
         )}

      _chat ->
        {:noreply, socket}
    end
  end

  def handle_event("stop", _params, socket) do
    PretendChat.stop(socket.assigns.chat.id)
    {:noreply, socket}
  end

  def handle_event("allow", %{"answer" => answer}, socket) do
    PretendChat.allow(socket.assigns.chat.id, answer == "yes")
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <section
      id={@id}
      aria-label={dgettext("pages", "Chat with an assistant that pretends")}
      class="flex h-[min(46rem,calc(100svh-6rem))] min-h-120 flex-col overflow-hidden rounded-xl border bg-background shadow-sm"
    >
      <header class="flex min-h-14 items-center gap-3 border-b px-4">
        <.icon name="bot" class="size-5 text-muted-foreground" />
        <p class="min-w-0 text-sm">
          <span class="font-medium">{dgettext("pages", "Pretend assistant")}</span>
          <span class="text-muted-foreground max-sm:hidden">
            {dgettext("pages", "Its answers were written in advance")}
          </span>
        </p>
        <.button
          :if={@chat.id}
          variant="ghost"
          size="sm"
          class="ms-auto"
          patch="/examples/chat"
        >
          <.icon name="plus" />{dgettext("pages", "New chat")}
        </.button>
      </header>

      <.message_scroller id={"#{@id}-scroller"} anchor_turns class="min-h-0 flex-1">
        <.message_scroller_viewport aria-label={dgettext("pages", "Conversation")}>
          <.message_scroller_content
            announce={false}
            class="mx-auto w-full max-w-2xl gap-6 px-4 py-6"
          >
            <.empty :if={@turns == []} class="my-auto">
              <.empty_header>
                <.empty_title>{dgettext("pages", "What would you like to know?")}</.empty_title>
                <.empty_description>
                  {dgettext(
                    "pages",
                    "Choose a question, or write one. Nothing you write leaves this site, and it is forgotten ten minutes after you stop."
                  )}
                </.empty_description>
              </.empty_header>
            </.empty>
            <.message_scroller_item
              :for={turn <- @turns}
              :key={turn.id}
              id={"#{@id}-turn-#{turn.id}"}
              scroll_anchor={turn.role == :user}
            >
              <.question :if={turn.role == :user} text={turn.text} />
              <.answer
                :if={turn.role == :assistant}
                id={"#{@id}-answer-#{turn.id}"}
                turn={turn}
                target={@myself}
              />
            </.message_scroller_item>
          </.message_scroller_content>
        </.message_scroller_viewport>
        <.message_scroller_button />
      </.message_scroller>

      <div class="mx-auto grid w-full max-w-2xl gap-3 p-4 pt-2">
        <%!-- Hidden, not removed: what comes and goes before the field would move it, and
        the button would lose the focus. --%>
        <ul
          hidden={@busy or @full or @questions == []}
          aria-label={dgettext("pages", "Questions to ask")}
          class="-m-1 flex gap-2 overflow-x-auto p-1 [scrollbar-width:none] sm:flex-wrap [&[hidden]]:hidden"
        >
          <li :for={question <- @questions} class="shrink-0">
            <.button
              variant="outline"
              size="sm"
              phx-click="ask"
              phx-value-prompt={question}
              phx-target={@myself}
            >
              {question}
            </.button>
          </li>
        </ul>
        <p hidden={!@note} class="text-sm text-muted-foreground">{@note}</p>
        <.prompt_input
          id={"#{@id}-ask"}
          on_submit="ask"
          on_stop="stop"
          target={@myself}
          busy={@busy}
          disabled={@full and !@busy}
          placeholder={
            if @full and !@busy,
              do: dgettext("pages", "This conversation is full. Start a new one."),
              else: dgettext("pages", "Ask the pretend assistant…")
          }
        />
      </div>
      <p role="status" class="sr-only">{@said}</p>
    </section>
    """
  end

  defp said(:answering), do: dgettext("pages", "The assistant is answering.")
  defp said(:waiting), do: dgettext("pages", "The assistant waits for your yes or no.")
  defp said(:stopped), do: dgettext("pages", "The answer was stopped.")
  defp said(:ready), do: dgettext("pages", "The answer is ready.")

  attr :text, :string, required: true

  defp question(assigns) do
    ~H"""
    <.message align="end">
      <.message_content>
        <.bubble variant="muted">
          <.bubble_content><span class="whitespace-pre-line">{@text}</span></.bubble_content>
        </.bubble>
      </.message_content>
    </.message>
    """
  end

  attr :id, :string, required: true
  attr :turn, :map, required: true
  attr :target, :any, required: true

  defp answer(assigns) do
    ~H"""
    <.message>
      <.message_content class="gap-4">
        <.trace :if={@turn.steps != []} label={dgettext("pages", "What the assistant did")}>
          <%= for {step, i} <- Enum.with_index(@turn.steps) do %>
            <.trace_step :if={!step.detail} icon={step.icon} title={step.title} status={step.status} />
            <.trace_step
              :if={step.detail}
              id={"#{@id}-step-#{i}"}
              icon={step.icon}
              title={step.title}
              status={step.status}
            >
              {step.detail}
            </.trace_step>
          <% end %>
        </.trace>
        <.bubble :if={@turn.text != ""} variant="ghost">
          <.bubble_content class="space-y-3 leading-relaxed">
            <p :for={{text, i} <- paragraphs(@turn.text)} :key={i}>{text}</p>
          </.bubble_content>
        </.bubble>
        <.marker :if={@turn.state == :answering and @turn.text == "" and @turn.steps == []}>
          <.marker_content shimmer>{dgettext("pages", "Thinking…")}</.marker_content>
        </.marker>
        <.item
          :if={@turn.request}
          id={"#{@id}-request"}
          variant="outline"
          size="sm"
          role="group"
          aria-labelledby={"#{@id}-request-title"}
        >
          <.item_content class="basis-52">
            <.item_title id={"#{@id}-request-title"}>{@turn.request.title}</.item_title>
            <.item_description>{@turn.request.description}</.item_description>
          </.item_content>
          <.item_actions class="ms-auto">
            <.button
              :for={
                {answer, text, variant} <- [
                  {"no", dgettext("pages", "Refuse"), "outline"},
                  {"yes", dgettext("pages", "Allow"), "default"}
                ]
              }
              size="sm"
              variant={variant}
              phx-click={
                JS.push("allow", target: @target, value: %{answer: answer})
                |> JS.focus(to: "#page-chat-ask-text")
              }
            >
              {text}
            </.button>
          </.item_actions>
        </.item>
        <p :if={@turn.state == :stopped} class="text-sm text-muted-foreground">
          {dgettext("pages", "You stopped the answer here.")}
        </p>
        <.trace :if={@turn.sources != [] and @turn.state != :answering}>
          <.trace_step
            id={"#{@id}-sources"}
            icon="globe"
            title={dgettext("pages", "Sources, made up like the answer")}
          >
            <ul class="grid gap-1.5">
              <li :for={source <- @turn.sources}>
                <span class="text-foreground">{source.title}</span>, {source.site}
              </li>
            </ul>
          </.trace_step>
        </.trace>
        <.message_footer :if={@turn.state in [:ready, :stopped] and @turn.text != ""} class="px-0">
          <.copy_button
            id={"#{@id}-copy"}
            class="-ms-2"
            text={@turn.text}
            label={dgettext("pages", "Copy the answer")}
          />
        </.message_footer>
      </.message_content>
    </.message>
    """
  end

  defp paragraphs(text), do: text |> String.split("\n\n", trim: true) |> Enum.with_index()
end
