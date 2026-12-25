defmodule MojaUI.Examples.Tool.InputOutput do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "What went in and what came out")

  def description,
    do:
      dgettext(
        "examples",
        "For people who build with it: the call as it was sent, and its answer."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace>
        <.trace_step
          id={"#{@id}-call"}
          icon="search"
          title={dgettext("examples", "Looked up the weather")}
          duration="0.4 s"
          open
        >
          <div class="grid gap-3">
            <.code_block
              id={"#{@id}-input"}
              title={dgettext("examples", "What it was given")}
              language="json"
              highlight={&MojaUIDocs.Highlight.lines/2}
              code={~s({"place": "Mbeya", "days": 1})}
            />
            <.code_block
              id={"#{@id}-output"}
              title={dgettext("examples", "What it gave back")}
              language="json"
              highlight={&MojaUIDocs.Highlight.lines/2}
              code={~s({\n  "rain_mm": 14,\n  "high": 21,\n  "low": 12\n})}
            />
          </div>
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
