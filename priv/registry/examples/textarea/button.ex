defmodule MojaUI.Examples.Textarea.Button do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "With a button")

  def description,
    do: dgettext("examples", "A message box with its send button under it.")

  @impl true
  def render(assigns) do
    ~H"""
    <form id={@id} class="grid w-full max-w-sm gap-2" onsubmit="return false">
      <.textarea
        name="message"
        aria-label={dgettext("examples", "Message")}
        placeholder={dgettext("examples", "Write your message…")}
      />
      <.button type="submit">{dgettext("examples", "Send message")}</.button>
    </form>
    """
  end
end
