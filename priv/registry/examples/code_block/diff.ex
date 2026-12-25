defmodule MojaUI.Examples.CodeBlock.Diff do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Added and removed lines")

  def description,
    do:
      dgettext("examples", "A highlighter for a diff colours the lines by their first character.")

  defp code do
    String.trim_trailing("""
     defp deps do
       [
    -    {:phoenix, "~> 1.7"},
    +    {:phoenix, "~> 1.8"},
       ]
     end
    """)
  end

  def diff(code, _language) do
    for line <- String.split(code, "\n") do
      case line do
        "+" <> _ -> [{"bg-success/15", line}]
        "-" <> _ -> [{"bg-destructive/15", line}]
        _ -> [{nil, line}]
      end
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block id="code-block-diff" code={code()} title="mix.exs" highlight={&diff/2} />
    </div>
    """
  end
end
