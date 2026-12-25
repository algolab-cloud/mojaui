defmodule MojaUI.Examples.Chat.Start do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Before the first question")

  def description,
    do:
      dgettext(
        "examples",
        "An empty conversation says what the assistant can do. A suggestion goes into the field, to be changed or sent."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, text: nil, sent: nil)}

  @impl true
  def handle_event("suggest", %{"text" => text}, socket),
    do: {:noreply, assign(socket, text: text)}

  def handle_event("ask", %{"prompt" => text}, socket),
    do: {:noreply, assign(socket, text: nil, sent: text)}

  defp suggestions do
    [
      dgettext("examples", "Write a reminder for unpaid invoices"),
      dgettext("examples", "Sum up this week's sales"),
      dgettext("examples", "Plan the Saturday shift")
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-4">
      <.empty class="p-6 md:p-6">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="bot" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "What shall we do first?")}</.empty_title>
          <.empty_description>
            {dgettext(
              "examples",
              "The assistant reads your orders and invoices. It changes nothing without asking."
            )}
          </.empty_description>
        </.empty_header>
      </.empty>
      <ul class="flex flex-wrap justify-center gap-2">
        <li :for={text <- suggestions()} class="max-w-full">
          <.button
            variant="outline"
            size="sm"
            class="h-auto min-h-8 whitespace-normal"
            phx-click="suggest"
            phx-value-text={text}
            phx-target={@myself}
          >
            {text}
          </.button>
        </li>
      </ul>
      <.prompt_input id={"#{@id}-ask"} on_submit="ask" target={@myself} value={@text} />
      <p role="status" class="min-h-5 text-center text-sm text-muted-foreground">
        {@sent && dgettext("examples", "Sent: %{text}", text: @sent)}
      </p>
    </div>
    """
  end
end
