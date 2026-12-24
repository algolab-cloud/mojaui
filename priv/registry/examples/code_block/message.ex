defmodule MojaUI.Examples.CodeBlock.Message do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "In a message")

  def description,
    do: dgettext("examples", "A snippet sent as part of a conversation.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-2 p-6">
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "Run this and tell me what it prints.")}
        </.bubble_content>
      </.bubble>
      <.code_block id="code-block-message" code="mix test --failed" title="shell" />
    </div>
    """
  end
end
