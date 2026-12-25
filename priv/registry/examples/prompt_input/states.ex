defmodule MojaUI.Examples.PromptInput.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Busy and disabled")

  def description,
    do: dgettext("examples", "Busy with a stop button, busy without one, and closed for writing.")

  @impl true
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-4">
      <.prompt_input
        id={"#{@id}-stop"}
        on_submit="ask"
        on_stop="stop"
        target={@myself}
        busy
        label={dgettext("examples", "Message, can be stopped")}
      />
      <.prompt_input
        id={"#{@id}-wait"}
        on_submit="ask"
        target={@myself}
        busy
        label={dgettext("examples", "Message, must wait")}
      />
      <.prompt_input
        id={"#{@id}-closed"}
        on_submit="ask"
        target={@myself}
        disabled
        label={dgettext("examples", "Message, closed")}
        placeholder={dgettext("examples", "This conversation is closed")}
      />
    </div>
    """
  end
end
