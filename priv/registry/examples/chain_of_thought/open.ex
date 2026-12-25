defmodule MojaUI.Examples.ChainOfThought.Open do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Open while it works")

  def description,
    do:
      dgettext(
        "examples",
        "Start it open when people like to follow. A step that holds text opens too."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "What the assistant is doing")}>
        <.trace_step
          id={"#{@id}-work"}
          title={dgettext("examples", "Planning the week's menu")}
          status="running"
          open
        >
          <.trace>
            <.trace_step
              id={"#{@id}-stock"}
              title={dgettext("examples", "Checked what is in the store room")}
              duration="2 s"
            >
              {dgettext("examples", "Rice, beans and onions are enough for the week. Oil is not.")}
            </.trace_step>
            <.trace_step
              title={dgettext("examples", "Looking at last week's sales")}
              status="running"
            />
            <.trace_step title={dgettext("examples", "Write the menu")} status="pending" />
          </.trace>
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
