defmodule MojaUI.Examples.CodeBlock.HighlightedLines do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Highlighted lines")

  def description,
    do: dgettext("examples", "The highlighter marks the lines that matter with a class.")

  defp code do
    String.trim_trailing("""
    def mount(_params, _session, socket) do
      {:ok, assign(socket, :count, 0)}
    end
    """)
  end

  # Marks the second line: any class on a token becomes a span around it.
  def mark(code, _language) do
    for {line, n} <- Enum.with_index(String.split(code, "\n"), 1) do
      [{if(n == 2, do: "bg-info/15 font-semibold"), line}]
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-marked"
        code={code()}
        title="counter.ex"
        line_numbers
        highlight={&mark/2}
      />
    </div>
    """
  end
end
