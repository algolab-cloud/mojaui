defmodule MojaUI.Examples.CodeBlock.Wrap do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Wrapping lines")

  def description,
    do: dgettext("examples", "Long lines wrap instead of scrolling sideways.")

  defp code do
    String.trim_trailing("""
    The visit is booked for Tuesday morning. Please have someone at home between 9 and 11, and keep the meter box unlocked so that the technician can reach it.
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-wrap"
        code={code()}
        title="request.txt"
        class="[&_pre]:whitespace-pre-wrap [&_pre]:break-words"
      />
    </div>
    """
  end
end
