defmodule MojaUI.Examples.Confirmation.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Item
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Ask before it acts")

  def description,
    do:
      dgettext(
        "examples",
        "The assistant waits for a yes or a no. The answer takes the place of the question and gets the focus."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, answer: nil)}

  @impl true
  def handle_event("answer", %{"answer" => answer}, socket) when answer in ~w(yes no),
    do: {:noreply, assign(socket, answer: answer)}

  def handle_event("again", _params, socket), do: {:noreply, assign(socket, answer: nil)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-44 w-full max-w-lg flex-col justify-center gap-4">
      <.item :if={!@answer} variant="outline" size="sm" role="group" aria-labelledby={"#{@id}-what"}>
        <.item_media variant="icon"><.icon name="mail" /></.item_media>
        <.item_content class="basis-52">
          <.item_title id={"#{@id}-what"}>
            {dgettext("examples", "Send 14 reminders by e-mail?")}
          </.item_title>
          <.item_description>
            {dgettext("examples", "To customers with an invoice older than 30 days.")}
          </.item_description>
        </.item_content>
        <.item_actions class="ms-auto">
          <.button
            variant="outline"
            size="sm"
            phx-click="answer"
            phx-value-answer="no"
            phx-target={@myself}
          >
            {dgettext("examples", "Refuse")}
          </.button>
          <.button size="sm" phx-click="answer" phx-value-answer="yes" phx-target={@myself}>
            {dgettext("examples", "Allow")}
          </.button>
        </.item_actions>
      </.item>

      <div
        :if={@answer}
        id={"#{@id}-answer"}
        tabindex="-1"
        phx-mounted={JS.focus()}
        class="w-fit rounded-md"
      >
        <.trace>
          <.trace_step
            icon="mail"
            status={if @answer == "yes", do: "done", else: "skipped"}
            title={
              if @answer == "yes",
                do: dgettext("examples", "Sent 14 reminders"),
                else: dgettext("examples", "Refused: nothing was sent")
            }
          />
        </.trace>
      </div>
      <.button
        :if={@answer}
        variant="ghost"
        size="sm"
        class="self-start"
        phx-click="again"
        phx-target={@myself}
      >
        {dgettext("examples", "Ask again")}
      </.button>
    </div>
    """
  end
end
