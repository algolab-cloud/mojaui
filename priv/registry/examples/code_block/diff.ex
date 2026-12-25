defmodule MojaUI.Examples.CodeBlock.Diff do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Added and removed lines")

  def description,
    do:
      dgettext(
        "examples",
        "A plus or a minus at the start of a line marks it. Copy takes the new version."
      )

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

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block id="code-block-diff" code={code()} title="mix.exs" diff line_numbers />
    </div>
    """
  end
end
