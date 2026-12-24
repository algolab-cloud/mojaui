defmodule MojaUI.Examples.CodeBlock.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Destructive")

  def description,
    do: dgettext("examples", "A red border for a command that removes data.")

  defp code do
    String.trim_trailing("""
    mix ecto.drop
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-destructive"
        code={code()}
        title={dgettext("examples", "Deletes every record")}
        class="border-destructive/50"
      />
    </div>
    """
  end
end
