defmodule MojaUI.Examples.CodeBlock.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext("examples", "The frame follows the page and the code itself stays left to right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xl p-6">
      <p class="mb-2 text-sm">{dgettext("examples", "Run this command:")}</p>
      <.code_block
        id="code-block-rtl"
        code="mix phx.server"
        title={dgettext("examples", "Terminal")}
        icon="terminal"
      />
    </div>
    """
  end
end
