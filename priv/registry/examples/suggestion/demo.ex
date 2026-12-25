defmodule MojaUI.Examples.Suggestion.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Above the field")

  def description,
    do: dgettext("examples", "One press sends it. A row that is too long scrolls to the side.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, sent: nil)}

  @impl true
  def handle_event("ask", %{"prompt" => text}, socket), do: {:noreply, assign(socket, sent: text)}

  defp suggestions do
    [
      dgettext("examples", "Who has not paid yet?"),
      dgettext("examples", "Best seller this month"),
      dgettext("examples", "Draft an offer for a school"),
      dgettext("examples", "What runs out next week?")
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-3">
      <ul
        aria-label={dgettext("examples", "Suggestions")}
        class="-m-1 flex gap-2 overflow-x-auto p-1 [scrollbar-width:none]"
      >
        <li :for={text <- suggestions()} class="shrink-0">
          <.button
            variant="outline"
            size="sm"
            phx-click="ask"
            phx-value-prompt={text}
            phx-target={@myself}
          >
            {text}
          </.button>
        </li>
      </ul>
      <.prompt_input id={"#{@id}-ask"} on_submit="ask" target={@myself} />
      <p role="status" class="min-h-5 text-sm text-muted-foreground">
        {@sent && dgettext("examples", "Sent: %{text}", text: @sent)}
      </p>
    </div>
    """
  end
end
