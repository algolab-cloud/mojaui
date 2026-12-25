defmodule MojaUI.Examples.Subagent.Several do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Several helpers")

  def description,
    do: dgettext("examples", "Each with its task and the tools it may use. One is still at work.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "Helpers")}>
        <.trace_step
          id={"#{@id}-prices"}
          icon="bot"
          title={dgettext("examples", "Price helper")}
          duration="21 s"
        >
          {dgettext("examples", "Two of the eleven prices are below cost.")}
        </.trace_step>
        <.trace_step
          id={"#{@id}-text"}
          icon="bot"
          status="running"
          title={dgettext("examples", "Text helper")}
          open
        >
          <div class="mb-3 flex flex-wrap gap-1.5">
            <.badge variant="secondary">{dgettext("examples", "Reads files")}</.badge>
            <.badge variant="outline">{dgettext("examples", "Cannot send")}</.badge>
          </div>
          <p class="mb-3">
            {dgettext("examples", "Write a short text about each product, in both languages.")}
          </p>
          <.trace>
            <.trace_step title={dgettext("examples", "Read the product list")} />
            <.trace_step title={dgettext("examples", "Writing text 4 of 11")} status="running" />
          </.trace>
        </.trace_step>
        <.trace_step icon="bot" status="pending" title={dgettext("examples", "Picture helper")} />
      </.trace>
    </div>
    """
  end
end
