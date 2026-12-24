defmodule MojaUI.Examples.Textarea.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Textarea")

  def description,
    do: dgettext("examples", "A field for several lines.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-message"}>{dgettext("examples", "Your message")}</.label>
        <.textarea
          id={"#{@id}-message"}
          name="message"
          placeholder={dgettext("examples", "Type your message here.")}
        />
      </div>
      <.textarea
        id={"#{@id}-bare"}
        name="bare"
        rows="3"
        aria-label={dgettext("examples", "Notes")}
        placeholder={dgettext("examples", "Notes")}
      />
    </div>
    """
  end
end
