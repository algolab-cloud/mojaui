defmodule MojaUI.Examples.CodeBlock.LineNumbers do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Line numbers and unsafe text")

  def description,
    do: dgettext("examples", "`title` names the file and `line_numbers` counts the lines.")

  @code """
  <script>alert("not run")</script>
  <p class="note">
    Tom & Jerry
  </p>

  <!-- a very long line that is wider than the block, so the code scrolls sideways instead of wrapping around -->
  """

  def render(assigns) do
    assigns = assign(assigns, :code, String.trim_trailing(@code))

    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.code_block
        id={"#{@id}-block"}
        code={@code}
        language="html"
        title={dgettext("examples", "Markup is shown, never run")}
        line_numbers
      />
    </div>
    """
  end
end
