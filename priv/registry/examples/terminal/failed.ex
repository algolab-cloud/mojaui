defmodule MojaUI.Examples.Terminal.Failed do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Trace

  @output "** (Mix) The database for Shop.Repo couldn't be created: connection refused"

  def title, do: dgettext("examples", "A command that failed")

  def description,
    do: dgettext("examples", "Open from the start, because this is what people need to read.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :output, @output)

    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.trace>
        <.trace_step
          icon="terminal"
          title={dgettext("examples", "Ran %{command}", command: "mix deps.get")}
        />
        <.trace_step
          id={"#{@id}-run"}
          icon="terminal"
          status="error"
          title={dgettext("examples", "%{command} stopped with an error", command: "mix ecto.create")}
          open
        >
          <.code_block
            id={"#{@id}-output"}
            title="mix ecto.create"
            icon="terminal"
            code={@output}
            variant="destructive"
            wrap
          />
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
