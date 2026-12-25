defmodule MojaUI.Examples.StackTrace.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Trace

  @error "** (KeyError) key :email not found in: %{name: \"Neema\"}"
  @code "def greet(customer) do\n  Mailer.send(customer.email, hello())\nend"

  def title, do: dgettext("examples", "An error and where it was")

  def description,
    do:
      dgettext(
        "examples",
        "Your own code comes first, and opens to its lines. The frames of libraries are folded together."
      )

  @library ~w(elixir/lib/enum.ex:2546 elixir/lib/code.ex:1491 mix/lib/mix/tasks/run.ex:151)

  @impl true
  def render(assigns) do
    assigns = assign(assigns, error: @error, code: @code, library: @library)

    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.trace>
        <.trace_step
          title={dgettext("examples", "Ran %{command}", command: "mix ecto.migrate")}
          icon="terminal"
        />
        <.trace_step
          id={"#{@id}-error"}
          icon="terminal"
          status="error"
          title={
            dgettext("examples", "%{command} stopped with an error", command: "mix run seeds.exs")
          }
          open
        >
          <.code_block
            id={"#{@id}-message"}
            code={@error}
            variant="destructive"
            size="sm"
            wrap
            class="mb-3"
          />
          <.trace label={dgettext("examples", "Frames")}>
            <.trace_step id={"#{@id}-frame"} icon="file-code" title="lib/shop/welcome.ex:8" open>
              <.code_block
                id={"#{@id}-code"}
                code={@code}
                language="elixir"
                highlight={&MojaUIDocs.Highlight.lines/2}
                line_numbers
                start_line={7}
                highlight_lines={[8]}
                copy={false}
              />
            </.trace_step>
            <.trace_step icon="file-code" title="priv/repo/seeds.exs:21" />
            <.trace_step
              id={"#{@id}-library"}
              icon="layers"
              title={dgettext("examples", "3 frames of libraries")}
            >
              <ul dir="ltr" class="grid gap-1 font-mono text-xs">
                <li :for={frame <- @library}>{frame}</li>
              </ul>
            </.trace_step>
          </.trace>
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
