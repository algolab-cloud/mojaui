defmodule MojaUI.Examples.Textarea.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A textarea that cannot be changed.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.textarea
        id={"#{@id}-bare"}
        disabled
        aria-label={dgettext("examples", "Message")}
        placeholder={dgettext("examples", "Type your message here.")}
      />
      <div class="group grid gap-2" data-disabled="true">
        <.label for={"#{@id}-labelled"}>
          {dgettext("examples", "Message, dimmed with its textarea")}
        </.label>
        <.textarea
          id={"#{@id}-labelled"}
          disabled
          value={dgettext("examples", "This note is locked.")}
        />
      </div>
    </div>
    """
  end
end
