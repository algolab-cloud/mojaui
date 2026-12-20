defmodule MojaUI.Examples.CodeBlock.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "A titled block")

  @code """
  defmodule Greeter do
    def hello(name), do: "Hello, \#{name}!"
  end
  """

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :code, String.trim_trailing(@code))

    ~H"""
    <div id={@id} class="flex w-full max-w-xl flex-col gap-6 p-6">
      <.code_block id={"#{@id}-titled"} code={@code} language="elixir" title="greeter.ex" />
      <.code_block id={"#{@id}-plain"} code="mix moja_ui.add button" />
    </div>
    """
  end
end
