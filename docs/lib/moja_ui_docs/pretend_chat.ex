defmodule MojaUIDocs.PretendChat do
  @moduledoc """
  The conversation of `/examples/chat`: a process that writes answers which were
  written in advance, one word at a time. No model and no outside service.

  The process is not the page. It goes on when the page is reloaded or loses its
  connection, and any page with the conversation's id can read it and listen to
  it. The id cannot be guessed. A conversation ends ten minutes after the last
  thing that happened in it, and there are never more than 200.
  """
  use GenServer, restart: :temporary
  use Gettext, backend: MojaUIDocs.Gettext

  @idle :timer.minutes(10)
  @most_turns 40
  @longest 500
  @word 45

  @type id :: String.t()

  @doc "The processes this needs, for the application's supervisor."
  def children do
    [
      {Registry, keys: :unique, name: __MODULE__.Names},
      {DynamicSupervisor, name: __MODULE__.Chats, strategy: :one_for_one, max_children: 200}
    ]
  end

  @doc "A new conversation, unless too many are open."
  @spec start() :: {:ok, id} | {:error, :full}
  def start do
    id = Base.url_encode64(:crypto.strong_rand_bytes(16), padding: false)

    case DynamicSupervisor.start_child(__MODULE__.Chats, {__MODULE__, id}) do
      {:ok, _pid} -> {:ok, id}
      {:error, :max_children} -> {:error, :full}
    end
  end

  @doc "Sends `{:chat, chat}` to the caller after every change."
  def listen(id), do: Phoenix.PubSub.subscribe(MojaUIDocs.PubSub, topic(id))
  def leave(id), do: Phoenix.PubSub.unsubscribe(MojaUIDocs.PubSub, topic(id))

  @doc "The conversation as it is now, or nil when it has ended."
  def read(id), do: call(id, :read)

  @doc "Asks something. Nothing happens while an answer is being written."
  def ask(id, text) do
    call(
      id,
      {:ask, String.slice(String.trim(text), 0, @longest), Gettext.get_locale(MojaUIDocs.Gettext)}
    )
  end

  @doc "Stops the answer where it is."
  def stop(id), do: call(id, :stop)

  @doc "Allows or refuses what the assistant asked for."
  def allow(id, allowed?) when is_boolean(allowed?), do: call(id, {:allow, allowed?})

  @doc "Whether the conversation is so long that nothing more can be asked."
  def full?(chat), do: length(chat.turns) >= @most_turns

  @doc false
  def other_reply do
    dgettext(
      "pages",
      "I only pretend: there is no model behind this page, and what you write goes nowhere. I have an answer to three questions, which you find above the field.\n\nBut everything around me is real. Stop me in the middle, reload the page or turn off your connection while I write: the answer goes on, and you see all of it when you are back."
    )
  end

  defp call(id, message) do
    GenServer.call({:via, Registry, {__MODULE__.Names, id}}, message)
  catch
    :exit, _ended -> nil
  end

  defp topic(id), do: "pretend-chat:" <> id

  def start_link(id),
    do: GenServer.start_link(__MODULE__, id, name: {:via, Registry, {__MODULE__.Names, id}})

  @impl true
  def init(id),
    do: {:ok, %{chat: %{id: id, turns: [], state: :ready}, script: [], ref: nil}, @idle}

  @impl true
  def handle_call(:read, _from, state), do: {:reply, state.chat, state, @idle}

  def handle_call({:ask, text, locale}, _from, %{chat: %{state: ready} = chat} = state)
      when ready in [:ready, :stopped] and text != "" and length(chat.turns) < @most_turns do
    Gettext.put_locale(MojaUIDocs.Gettext, locale)
    n = length(chat.turns)
    question = %{id: n + 1, role: :user, text: text}
    answer = %{id: n + 2, role: :assistant, text: "", steps: [], sources: [], request: nil}

    %{state | script: script(text)}
    |> put(%{turns: chat.turns ++ [question, answer], state: :answering})
    |> next()
    |> reply()
  end

  def handle_call(:stop, _from, %{chat: %{state: busy}} = state)
      when busy in [:answering, :waiting] do
    %{state | script: [], ref: nil}
    |> change(fn turn ->
      steps =
        for s <- turn.steps, do: if(s.status == "running", do: %{s | status: "skipped"}, else: s)

      %{turn | steps: steps, request: nil}
    end)
    |> put(%{state: :stopped})
    |> reply()
  end

  def handle_call({:allow, allowed?}, _from, %{chat: %{state: :waiting}} = state) do
    [{:ask, request} | _] = state.script

    %{state | script: if(allowed?, do: request.yes, else: request.no)}
    |> change(&%{&1 | request: nil})
    |> put(%{state: :answering})
    |> next()
    |> reply()
  end

  def handle_call(_too_late, _from, state), do: {:reply, state.chat, state, @idle}

  @impl true
  def handle_info({:next, ref}, %{ref: ref} = state), do: {:noreply, next(state), @idle}
  def handle_info({:next, _stopped}, state), do: {:noreply, state, @idle}
  def handle_info(:timeout, state), do: {:stop, :normal, state}

  defp reply(state), do: {:reply, state.chat, state, @idle}

  # `ref` is the step that is awaited: one that comes after a stop has another.
  # Does the first thing of the script, tells who listens, and comes back later
  # for the rest.
  defp next(%{script: []} = state), do: put(state, %{state: :ready})

  defp next(%{script: [{:step, icon, during, _done, _detail, wait} | _]} = state) do
    step = %{icon: icon, title: during, status: "running", detail: nil}

    %{state | script: [:finish_step | state.script]}
    |> change(&%{&1 | steps: &1.steps ++ [step]})
    |> later(wait)
  end

  defp next(%{script: [:finish_step, {:step, icon, _during, done, detail, _wait} | rest]} = state) do
    step = %{icon: icon, title: done, status: "done", detail: detail}

    %{state | script: rest}
    |> change(&%{&1 | steps: List.replace_at(&1.steps, -1, step)})
    |> later(300)
  end

  defp next(%{script: [{:add_step, step} | rest]} = state) do
    %{state | script: rest} |> change(&%{&1 | steps: &1.steps ++ [step]}) |> later(300)
  end

  defp next(%{script: [{:sources, sources} | rest]} = state),
    do: %{state | script: rest} |> change(&%{&1 | sources: sources}) |> later(100)

  defp next(%{script: [{:ask, request} | _]} = state) do
    state
    |> change(&%{&1 | request: Map.take(request, [:title, :description])})
    |> put(%{state: :waiting})
  end

  defp next(%{script: [{:write, text} | rest]} = state),
    do: next(%{state | script: Enum.map(Regex.scan(~r/\S+\s*/, text), &{:word, hd(&1)}) ++ rest})

  defp next(%{script: [{:word, word} | rest]} = state),
    do: %{state | script: rest} |> change(&%{&1 | text: &1.text <> word}) |> later(@word)

  defp later(state, ms) do
    ref = make_ref()
    Process.send_after(self(), {:next, ref}, ms)
    %{state | ref: ref}
  end

  # Changes the answer, which is the last turn.
  defp change(state, fun),
    do: put(state, %{turns: List.update_at(state.chat.turns, -1, fun)})

  defp put(state, changes) do
    chat = Map.merge(state.chat, changes)
    Phoenix.PubSub.broadcast(MojaUIDocs.PubSub, topic(chat.id), {:chat, chat})
    %{state | chat: chat}
  end

  @doc "The questions it has an answer to, in the caller's language."
  def questions do
    [
      {:late, dgettext("pages", "Why are the Tuesday orders late?")},
      {:remind, dgettext("pages", "Remind the customers who have not paid")},
      {:coffee, dgettext("pages", "How do I keep coffee beans dry?")}
    ]
  end

  defp script(text) do
    case Enum.find(questions(), fn {_, question} -> question == text end) do
      {name, _} -> answer(name)
      nil -> answer(:other)
    end
  end

  defp answer(:late) do
    [
      {:step, "search", dgettext("pages", "Looking through the orders"),
       dgettext("pages", "Looked through 214 orders"),
       dgettext("pages", "38 of the 41 late ones were due on a Tuesday."), 1400},
      {:step, "scroll-text", dgettext("pages", "Reading the delivery notes"),
       dgettext("pages", "Read 26 delivery notes"),
       dgettext("pages", "The second van left between 10:10 and 10:40. The first left at 09:00."),
       1600},
      {:write,
       dgettext(
         "pages",
         "The second van leaves an hour after the first, because the same person packs both. On other days there is one van, so nothing waits.\n\nPack the second van on Monday evening. Then both leave at 09:00, and 38 of the 41 late orders would have been on time.\n\nIf nobody can stay on Monday, send the farthest streets with the first van."
       )}
    ]
  end

  defp answer(:remind) do
    [
      {:step, "search", dgettext("pages", "Looking for unpaid invoices"),
       dgettext("pages", "Found 14 unpaid invoices"),
       dgettext("pages", "Together TZS 2,460,000. The oldest is 47 days old."), 1400},
      {:write,
       dgettext(
         "pages",
         "14 customers have an invoice older than 30 days. I have a short, friendly reminder ready for each of them."
       ) <> "\n\n"},
      {:ask,
       %{
         title: dgettext("pages", "Send 14 reminders by e-mail?"),
         description: dgettext("pages", "Only pretend: no e-mail is sent."),
         yes: [
           {:step, "mail", dgettext("pages", "Sending 14 reminders"),
            dgettext("pages", "Sent 14 reminders, in this story"), nil, 1200},
           {:write,
            dgettext(
              "pages",
              "Done. I will look again in a week, and tell you who has still not paid."
            )}
         ],
         no: [
           {:add_step,
            %{
              icon: "mail",
              title: dgettext("pages", "Refused: nothing was sent"),
              status: "skipped",
              detail: nil
            }},
           {:write, dgettext("pages", "I have sent nothing. The reminders stay as drafts.")}
         ]
       }}
    ]
  end

  defp answer(:coffee) do
    [
      {:step, "globe", dgettext("pages", "Searching"), dgettext("pages", "Read 2 pages"), nil,
       1400},
      {:sources,
       [
         %{title: dgettext("pages", "Drying coffee on raised beds"), site: "farm.example"},
         %{title: dgettext("pages", "Moisture before storage"), site: "beans.example"}
       ]},
      {:write,
       dgettext(
         "pages",
         "Spread them in a thin layer on a raised bed and turn them every hour in the first three days. Cover them at noon, in rain and at night.\n\nStore them when the meter says 11 to 12%. With more they mould, with less they crack.\n\nKeep the sacks off the floor and away from the wall, so that air can pass."
       )}
    ]
  end

  defp answer(:other), do: [{:write, __MODULE__.other_reply()}]
end
