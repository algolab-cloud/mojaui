defmodule MojaUIDocsWeb.ShowcaseChatTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.PretendChat

  defp ask(view, text), do: view |> form("#page-chat-ask", prompt: text) |> render_submit()

  # The id of the conversation the page went to.
  defp chat_id(view) do
    "/examples/chat?chat=" <> id = assert_patch(view)
    id
  end

  # The conversation, once it is in `state`.
  defp soon(check, tries \\ 50) do
    check.() || (tries > 0 && Process.sleep(20) == :ok && soon(check, tries - 1))
  end

  defp wait_for(id, state, tries \\ 200) do
    chat = PretendChat.read(id)

    cond do
      chat.state == state -> chat
      tries == 0 -> flunk("the chat is #{chat.state}, not #{state}")
      true -> Process.sleep(50) && wait_for(id, state, tries - 1)
    end
  end

  test "it says that it pretends, before anything is asked", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/chat?locale=en")
    assert has_element?(view, "#page-chat header", "Its answers were written in advance")
    refute has_element?(view, "#page-chat [data-slot=message]")
  end

  test "an answer goes on without the page, and stops where it is stopped", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/chat?locale=en")
    ask(view, "Anything at all <b>")
    id = chat_id(view)
    assert has_element?(view, "#page-chat-ask-send[data-state=stop]")
    assert has_element?(view, "[data-slot=bubble]", "Anything at all <b>")

    GenServer.stop(view.pid)
    before = List.last(PretendChat.read(id).turns).text
    Process.sleep(200)
    assert String.length(List.last(PretendChat.read(id).turns).text) > String.length(before)

    {:ok, view, html} = live(conn, "/examples/chat?locale=en&chat=#{id}")
    assert html =~ "I only pretend"
    view |> element("#page-chat-ask-send") |> render_click()
    assert PretendChat.read(id).state == :stopped
    text = List.last(PretendChat.read(id).turns).text
    Process.sleep(150)
    assert List.last(PretendChat.read(id).turns).text == text
    assert render(view) =~ "You stopped the answer here."
    assert has_element?(view, "#page-chat-ask-send[data-state=send]")
  end

  test "a stopped step does not come back to life", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/chat?locale=en")
    ask(view, "Why are the Tuesday orders late?")
    id = chat_id(view)
    PretendChat.stop(id)
    assert [%{status: "skipped"}] = List.last(PretendChat.read(id).turns).steps
    Process.sleep(1500)
    assert %{state: :stopped} = chat = PretendChat.read(id)
    assert [%{status: "skipped"}] = List.last(chat.turns).steps
  end

  for {answer, status, said} <- [
        {"yes", "done", "Done."},
        {"no", "skipped", "I have sent nothing."}
      ] do
    test "it waits for an answer before it acts: #{answer}", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/examples/chat?locale=en")
      ask(view, "Remind the customers who have not paid")
      id = chat_id(view)
      wait_for(id, :waiting)
      # The page hears of it a moment after the chat has it.
      assert soon(fn -> has_element?(view, "[role=group] button", "Allow") end)
      assert has_element?(view, "[role=status]", "waits for your yes or no")

      PretendChat.allow(id, unquote(answer) == "yes")
      turn = List.last(wait_for(id, :ready).turns)
      assert List.last(turn.steps).status == unquote(status)
      assert turn.text =~ unquote(said)
      refute has_element?(view, "[role=group] button", "Allow")
    end
  end

  test "a conversation that has ended says so, and the next question begins another", %{
    conn: conn
  } do
    {:ok, view, _html} = live(conn, "/examples/chat?locale=en&chat=gone")
    assert render(view) =~ "That conversation has ended."
    ask(view, "Hello")
    assert chat_id(view) != "gone"
    refute render(view) =~ "That conversation has ended."
  end

  test "blank, too long and too many", %{conn: _conn} do
    {:ok, id} = PretendChat.start()
    assert PretendChat.ask(id, "   ").turns == []
    chat = PretendChat.ask(id, String.duplicate("a", 900))
    assert String.length(hd(chat.turns).text) == 500
    # Nothing is asked while an answer is written.
    assert length(PretendChat.ask(id, "again").turns) == 2

    full =
      Enum.reduce_while(1..30, nil, fn _, _ ->
        PretendChat.stop(id)
        chat = PretendChat.ask(id, "more")
        if PretendChat.full?(chat), do: {:halt, chat}, else: {:cont, chat}
      end)

    assert PretendChat.full?(full)
    PretendChat.stop(id)
    assert length(PretendChat.ask(id, "one more").turns) == length(full.turns)
  end
end
