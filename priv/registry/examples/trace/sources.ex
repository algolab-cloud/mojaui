defmodule MojaUI.Examples.Trace.Sources do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "With links to sources")

  def description,
    do: dgettext("examples", "A step's content can be anything, such as a list of links.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "Research")}>
        <.trace_step id={"#{@id}-sources"} title={dgettext("examples", "Read two pages")} open>
          <ul class="grid gap-1">
            <li>
              <a class="underline underline-offset-4" href="#hours">{dgettext(
                "examples",
                "Opening hours"
              )}</a>
            </li>
            <li>
              <a class="underline underline-offset-4" href="#returns">{dgettext("examples", "Returns")}</a>
            </li>
          </ul>
        </.trace_step>
        <.trace_step title={dgettext("examples", "Wrote the answer")} />
      </.trace>
    </div>
    """
  end
end
