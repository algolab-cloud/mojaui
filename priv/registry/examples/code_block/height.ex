defmodule MojaUI.Examples.CodeBlock.Height do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Maximum height")

  def description,
    do: dgettext("examples", "A long file scrolls inside a fixed height.")

  defp code do
    Enum.map_join(1..30, "\n", &"get \"/pages/#{&1}\", PageController, :show")
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-height"
        code={code()}
        title="routes.ex"
        line_numbers
        class="[&_pre]:max-h-48 [&_pre]:overflow-auto"
      />
    </div>
    """
  end
end
