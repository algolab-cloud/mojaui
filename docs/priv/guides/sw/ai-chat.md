# Mazungumzo ya AI

Mazungumzo na msaidizi ni LiveView ya kawaida. Seva hupokea maneno ya jibu na kuyatuma; ukurasa hauhitaji skripti yako wala maktaba ya upande wa kivinjari. Mwongozo huu unaonyesha jinsi ya kuyaunganisha ili yabaki mepesi, yaweze kusimamishwa na yavumilie muunganisho unaopotea.

mojaui haizungumzi na modeli. Unaleta mteja unaoupenda, na kuupa ukurasa maneno yake.

<!-- example: chat/demo -->

[Fungua ukurasa wa mfano](/examples/chat): hufanya kazi kama ilivyoelezwa hapa, na msaidizi wake anaigiza tu.

## Vipande

```sh
mix moja_ui.add message_scroller message bubble prompt_input trace
```

| Unataka | Angalia |
|---|---|
| Orodha ya ujumbe inayofuata mwisho | [message_scroller](/components/message_scroller) |
| Sehemu ya kuandikia, kitufe cha kutuma na cha kusimamisha | [prompt_input](/components/prompt_input) |
| Alichofanya msaidizi, hatua kwa hatua | [chain of thought](/components/chain_of_thought), [tool](/components/tool), [task](/components/task) |
| Anachofikiri kabla ya kujibu | [reasoning](/components/reasoning) |
| Swali kabla ya kutenda | [confirmation](/components/confirmation) |
| Jibu limetoka wapi | [sources](/components/sources), [inline citation](/components/inline_citation) |
| Kitu cha kuanzia | [suggestion](/components/suggestion) |

Nyingi ya kurasa hizi ni mapishi: mifano ya kunakili, iliyotengenezwa kwa vijenzi vichache. Hazisakinishi kitu chao wenyewe.

## Acha jibu liishi nje ya ukurasa

LiveView huisha muunganisho wake unapoisha. Ikiwa yenyewe inaandika jibu, simu inayopoteza mtandao kwa sekunde mbili hupoteza na jibu. Kwa hiyo mchakato mwingine huliandika. Ukurasa husoma kilichopo, kisha husikiliza.

```elixir
defmodule MyApp.Answer do
  use GenServer, restart: :temporary

  # In your supervision tree:
  #   {Registry, keys: :unique, name: MyApp.AnswerNames}
  #   {DynamicSupervisor, name: MyApp.Answers, max_children: 200}

  def start(chat_id, question),
    do: DynamicSupervisor.start_child(MyApp.Answers, {__MODULE__, {chat_id, question}})

  def start_link({chat_id, question}),
    do: GenServer.start_link(__MODULE__, {chat_id, question}, name: name(chat_id))

  def listen(chat_id), do: Phoenix.PubSub.subscribe(MyApp.PubSub, "chat:#{chat_id}")
  def stop(chat_id), do: call(chat_id, :stop)

  @doc "What is written so far, or nil when nothing is being written."
  def read(chat_id), do: call(chat_id, :read)

  defp call(chat_id, message) do
    GenServer.call(name(chat_id), message)
  catch
    :exit, _ended -> nil
  end

  defp name(chat_id), do: {:via, Registry, {MyApp.AnswerNames, chat_id}}

  @impl true
  def init({chat_id, question}) do
    Process.flag(:trap_exit, true)
    writer = self()
    # Your client calls the function with each piece of text as it comes.
    task = Task.async(fn -> MyApp.Model.stream(question, &send(writer, {:piece, &1})) end)
    {:ok, %{chat_id: chat_id, text: "", task: task}}
  end

  @impl true
  def handle_call(:read, _from, state), do: {:reply, state.text, state}

  def handle_call(:stop, _from, state) do
    Task.shutdown(state.task, :brutal_kill)
    {:stop, :normal, :ok, finish(state)}
  end

  @impl true
  def handle_info({:piece, piece}, state) do
    state = %{state | text: state.text <> piece}
    tell(state, {:answer, state.text})
    {:noreply, state}
  end

  # The client is done, or it broke: what there is of the answer is kept.
  def handle_info({:EXIT, _task, _reason}, state), do: {:stop, :normal, finish(state)}
  def handle_info(_result_of_the_task, state), do: {:noreply, state}

  defp finish(state) do
    MyApp.Chats.save_answer(state.chat_id, state.text)
    tell(state, :answered)
    state
  end

  defp tell(state, message),
    do: Phoenix.PubSub.broadcast(MyApp.PubSub, "chat:#{state.chat_id}", message)
end
```

`MyApp.Model` na `MyApp.Chats` ni vyako: mteja wa modeli, na mahali mazungumzo yanapohifadhiwa.

Hii hufanya kazi kwenye mashine moja. Zikiwa kadhaa, mtu anaweza kurudi kwenye nyingine: tumia sajili inayoshirikiwa na zote, kama `:global`, au andika maandishi kwenye hifadhidata kila sekunde.

## Ukurasa

```elixir
defmodule MyAppWeb.ChatLive do
  use MyAppWeb, :live_view

  alias MyApp.{Answer, Chats}

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    # Only the owner's chats are looked in: an id in the address proves nothing.
    chat = Chats.get!(socket.assigns.current_scope, id)
    # Listen first, then read. A word that comes in between is in what is read.
    if connected?(socket), do: Answer.listen(chat.id)
    answer = Answer.read(chat.id)
    {:ok, assign(socket, chat: chat, turns: Chats.turns(chat), answer: answer, busy: answer != nil)}
  end

  @impl true
  def handle_event("ask", %{"prompt" => text}, %{assigns: %{answer: nil}} = socket) do
    chat = socket.assigns.chat
    turn = Chats.save_question(chat, String.slice(text, 0, 4000))
    {:ok, _pid} = Answer.start(chat.id, turn.text)
    {:noreply, assign(socket, turns: socket.assigns.turns ++ [turn], answer: "", busy: true)}
  end

  def handle_event("ask", _params, socket), do: {:noreply, socket}

  def handle_event("stop", _params, socket) do
    Answer.stop(socket.assigns.chat.id)
    {:noreply, socket}
  end

  @impl true
  def handle_info({:answer, text}, socket), do: {:noreply, assign(socket, :answer, text)}

  def handle_info(:answered, socket),
    do: {:noreply, assign(socket, turns: Chats.turns(socket.assigns.chat), answer: nil, busy: false)}
end
```

Baada ya muunganisho kupotea, LiveView huendesha `mount` tena. Hukuta maandishi yaliyoandikwa wakati huo na kuendelea kutoka hapo.

```heex
<.message_scroller id="chat" anchor_turns class="min-h-0 flex-1">
  <.message_scroller_viewport aria-label="Conversation">
    <.message_scroller_content announce={false}>
      <.message_scroller_item
        :for={turn <- @turns}
        :key={turn.id}
        id={"turn-#{turn.id}"}
        scroll_anchor={turn.role == :user}
      >
        <.message align={if turn.role == :user, do: "end", else: "start"}>
          <.message_content>{turn.text}</.message_content>
        </.message>
      </.message_scroller_item>
      <.message_scroller_item :if={@answer} id="answer">
        <.message>
          <.message_content>
            <p
              :for={{text, i} <- Enum.with_index(String.split(@answer, "\n\n"))}
              :key={i}
            >{text}</p>
          </.message_content>
        </.message>
      </.message_scroller_item>
    </.message_scroller_content>
  </.message_scroller_viewport>
  <.message_scroller_button />
</.message_scroller>
<p role="status" class="sr-only">
  {if @busy, do: "The assistant is answering.", else: "The answer is ready."}
</p>
<.prompt_input id="ask" on_submit="ask" on_stop="stop" busy={@busy} />
```

## Tuma kipya tu

Mambo matatu huweka mazungumzo marefu kuwa mepesi:

- `:key` kwenye kila orodha. Hapo LiveView hutuma kilichobadilika tu, si orodha yote.
- Jibu lililogawanywa katika aya, kila moja na `:key` yake. Neno jipya hutuma tena aya ya mwisho, si zote.
- Kipengele kinachotumia thamani zake tu. Kikitazama pia kitu kinachobadilika kwa kila neno, kama `@answer`, vyote hutumwa tena. Kokotoa thamani za namna hiyo jibu linapobadilika, si ndani ya `render`: kinachotengenezwa hapo huhesabiwa kuwa kimebadilika kila mara.

Modeli inaweza kutuma vipande mia kwa sekunde. Vikusanye kwa milisekunde 50 na uvitume pamoja: hakuna anayeona tofauti, na simu ina kazi kidogo.

Usiweke jibu kwenye `stream` ya LiveView. Stream husahau vitu vyake vikishatumwa, kwa hiyo kila neno lingetuma ujumbe wote.

## Kusimamisha

Weka `busy` jibu linapoandikwa, na uipe `prompt_input` `on_stop`. Kitufe cha kutuma huwa cha kusimamisha na hubaki na kitovu. Mtu anaweza kuandika swali linalofuata wakati huo; hutumwa jibu likiisha tu.

Tunza kilichoandikwa kabla ya kusimamisha. Mara nyingi watu huwa tayari wana wanachohitaji.

<!-- example: prompt_input/demo -->

## Tangaza kwa utulivu

Kisoma skrini kinachosikia kila neno linapokuja hakisikii kitu kingine. Kwa hiyo orodha iko kimya, kwa `announce={false}`, na mstari mmoja wenye `role="status"` husema mambo mawili: kwamba msaidizi anajibu, na kwamba jibu liko tayari. Kisha mtu hulisoma jibu kwa kasi yake.

Usihamishe kitovu jibu linapokuja. Kihamishe tu kitufe kilichokuwa nacho kikitoweka, kama baada ya [confirmation](/components/confirmation).

## Uliza kabla ya kutenda

Anachoruhusiwa msaidizi huamuliwa kwenye seva, si kwenye ukurasa. Jambo lisipoweza kutenduliwa, likigharimu pesa, au likiwafikia watu wengine, simama na uulize. Onyesha hasa kitakachotokea, na usubiri jibu ndani ya mchakato unaofanya kazi hiyo.

<!-- example: confirmation/demo -->

## Kabla ya kuchapisha

- Maandishi ya modeli ni maandishi tu. Yaandike kwa `{text}` na kamwe si kwa `raw/1`. Ukigeuza Markdown kuwa HTML, ondoa kisichomo kwenye orodha yako ya tagi.
- Ruhusu viungo vinavyoanza na `https://` tu.
- Weka kikomo cha urefu wa swali, cha maswali ya mtu mmoja, na cha majibu yanayoandikwa kwa wakati mmoja.
- Sema kwamba msaidizi anaweza kukosea, na uonyeshe jibu lake limetoka wapi.
