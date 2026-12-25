defmodule MojaUI.Examples.TestResults.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Trace

  @failure "Assertion with == failed\nleft:  1500\nright: 1350\n\ntest/orders_test.exs:42"

  def title, do: dgettext("examples", "Files, tests and a failure")

  def description,
    do: dgettext("examples", "What failed is open, down to the message. What passed is folded.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :failure, @failure)

    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.trace>
        <.trace_step
          id={"#{@id}-run"}
          icon="flask-conical"
          status="error"
          title={dgettext("examples", "6 tests: 4 passed, 1 failed, 1 skipped")}
          open
        >
          <.trace>
            <.trace_step
              id={"#{@id}-stock"}
              icon="file-code"
              title={dgettext("examples", "%{file}, 2 tests", file: "stock_test.exs")}
            >
              <.trace>
                <.trace_step title={dgettext("examples", "counts what was sold")} />
                <.trace_step title={dgettext("examples", "never goes below zero")} />
              </.trace>
            </.trace_step>
            <.trace_step
              id={"#{@id}-orders"}
              icon="file-code"
              status="error"
              title={dgettext("examples", "%{file}, 4 tests", file: "orders_test.exs")}
              open
            >
              <.trace>
                <.trace_step title={dgettext("examples", "adds up the lines")} />
                <.trace_step title={dgettext("examples", "an empty order is refused")} />
                <.trace_step
                  id={"#{@id}-failure"}
                  status="error"
                  title={dgettext("examples", "takes the discount off")}
                  open
                >
                  <.code_block id={"#{@id}-message"} code={@failure} variant="destructive" wrap />
                </.trace_step>
                <.trace_step status="skipped" title={dgettext("examples", "prints the receipt")} />
              </.trace>
            </.trace_step>
          </.trace>
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
