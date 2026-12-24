defmodule MojaUI.Examples.CodeBlock.Header do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Header")

  def description,
    do: dgettext("examples", "A file name above the code.")

  defp code do
    String.trim_trailing("""
    config :my_app, :mailer,
      from: "hello@example.com",
      retries: 3
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block id="code-block-header" code={code()} title="config.exs" language="elixir" />
    </div>
    """
  end
end
