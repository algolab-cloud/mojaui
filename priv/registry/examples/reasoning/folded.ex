defmodule MojaUI.Examples.Reasoning.Folded do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "In an old conversation")

  def description,
    do: dgettext("examples", "A finished thought is one step of a trace, folded, with its time.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace>
        <.trace_step id={"#{@id}-thought"} title={dgettext("examples", "Thought")} duration="12 s">
          {dgettext(
            "examples",
            "Two suppliers have the part. One is cheaper, the other delivers this week. The machine stands still, so days cost more than the part."
          )}
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
