defmodule MojaUI.Examples.CodeBlock.Size do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Small text")

  def description,
    do: dgettext("examples", "A smaller size for a side panel.")

  defp code do
    String.trim_trailing("""
    curl -s https://example.com/health
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.code_block id="code-block-size" code={code()} class="[&_pre]:text-xs" />
    </div>
    """
  end
end
