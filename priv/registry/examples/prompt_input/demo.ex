defmodule MojaUI.Examples.PromptInput.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Send and stop")

  def description,
    do:
      dgettext(
        "examples",
        "Press Enter to send. While the answer is on its way the button stops it, and you can go on writing."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, busy: false, turn: 0, said: nil, web: false)}

  # The answer is there, unless it was stopped or another one is on its way.
  @impl true
  def update(%{answered: turn}, %{assigns: %{turn: turn, busy: true}} = socket),
    do: {:ok, assign(socket, busy: false, said: dgettext("examples", "The answer is ready."))}

  def update(%{answered: _late}, socket), do: {:ok, socket}
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("ask", %{"prompt" => text}, socket) do
    turn = socket.assigns.turn + 1
    send_update_after(socket.assigns.myself, [answered: turn], 4000)
    said = dgettext("examples", "Sent: %{text}", text: text)
    {:noreply, assign(socket, busy: true, turn: turn, said: said)}
  end

  def handle_event("web", _params, socket), do: {:noreply, update(socket, :web, &(!&1))}

  def handle_event("stop", _params, socket),
    do:
      {:noreply,
       assign(socket, busy: false, said: dgettext("examples", "The answer was stopped."))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-3">
      <.prompt_input
        id={"#{@id}-ask"}
        on_submit="ask"
        on_stop="stop"
        target={@myself}
        busy={@busy}
        placeholder={dgettext("examples", "Ask for a report, a letter, a list…")}
      >
        <:tools>
          <.input_group_button
            size="sm"
            class="aria-pressed:bg-accent aria-pressed:text-accent-foreground"
            aria-pressed={to_string(@web)}
            phx-click="web"
            phx-target={@myself}
          >
            <.icon name="globe" />{dgettext("examples", "Search the web")}
          </.input_group_button>
        </:tools>
      </.prompt_input>
      <p role="status" class="min-h-5 text-sm wrap-break-word text-muted-foreground">{@said}</p>
    </div>
    """
  end
end
