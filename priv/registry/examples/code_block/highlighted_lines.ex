defmodule MojaUI.Examples.CodeBlock.HighlightedLines do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Highlighted lines")

  def description,
    do:
      dgettext(
        "examples",
        "The lines that matter are marked, and the numbers start where the file does."
      )

  defp code do
    String.trim_trailing("""
    def mount(_params, _session, socket) do
      {:ok, assign(socket, :count, 0)}
    end
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-marked"
        code={code()}
        title="counter.ex"
        line_numbers
        start_line={12}
        highlight_lines={[13]}
      />
    </div>
    """
  end
end
