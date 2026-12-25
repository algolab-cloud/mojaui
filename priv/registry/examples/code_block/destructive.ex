defmodule MojaUI.Examples.CodeBlock.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Destructive")

  def description,
    do: dgettext("examples", "Red, for an error or output that failed.")

  defp code do
    String.trim_trailing("""
    ** (DBConnection.ConnectionError) connection refused
        (db_connection) lib/db_connection.ex:1141
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-destructive"
        code={code()}
        title={dgettext("examples", "The server did not start")}
        icon="terminal"
        variant="destructive"
        wrap
      />
    </div>
    """
  end
end
