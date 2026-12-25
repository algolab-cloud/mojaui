defmodule MojaUI.Examples.PromptInput.Edit do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Message
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Change a message")

  def description,
    do: dgettext("examples", "`value` puts an earlier message back in the field.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, message: dgettext("examples", "Order 20 bags of cement"), editing: nil)}
  end

  @impl true
  def handle_event("edit", _params, socket),
    do: {:noreply, assign(socket, editing: socket.assigns.message)}

  def handle_event("ask", %{"prompt" => text}, socket),
    do: {:noreply, assign(socket, message: text, editing: nil)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-4">
      <.message align="end">
        <.message_content>
          <.bubble variant="muted">
            <.bubble_content id={"#{@id}-message"}>{@message}</.bubble_content>
          </.bubble>
          <.message_footer class="px-0">
            <.button
              variant="ghost"
              size="icon-sm"
              label={dgettext("examples", "Change this message")}
              phx-click={JS.push("edit") |> JS.focus(to: "##{@id}-ask-text")}
              phx-target={@myself}
            >
              <.icon name="pencil" />
            </.button>
          </.message_footer>
        </.message_content>
      </.message>
      <.prompt_input id={"#{@id}-ask"} on_submit="ask" target={@myself} value={@editing} />
    </div>
    """
  end
end
