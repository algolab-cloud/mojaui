defmodule MojaUI.Examples.Suggestion.FollowUp do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "After an answer")

  def description,
    do: dgettext("examples", "What people often ask next, under the last answer.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, sent: nil)}

  @impl true
  def handle_event("ask", %{"prompt" => text}, socket), do: {:noreply, assign(socket, sent: text)}

  defp questions do
    [
      dgettext("examples", "And compared with last year?"),
      dgettext("examples", "Which day was the best?"),
      dgettext("examples", "Put it in a table")
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4 text-sm">
      <p class="leading-relaxed">
        {dgettext(
          "examples",
          "The market stall sold 312 baskets in May, more than in any month before."
        )}
      </p>
      <ul aria-label={dgettext("examples", "Ask next")} class="divide-y border-y">
        <li :for={text <- questions()}>
          <.button
            variant="ghost"
            class="w-full justify-between rounded-none px-1 font-normal"
            phx-click="ask"
            phx-value-prompt={text}
            phx-target={@myself}
          >
            {text}
            <.icon name="arrow-up" class="text-muted-foreground" />
          </.button>
        </li>
      </ul>
      <p role="status" class="min-h-5 text-muted-foreground">
        {@sent && dgettext("examples", "Sent: %{text}", text: @sent)}
      </p>
    </div>
    """
  end
end
