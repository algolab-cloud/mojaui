defmodule MojaUI.Examples.Trace.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "What an assistant did")

  def description,
    do:
      dgettext(
        "examples",
        "An assistant's steps, with their status and time, some of them nested."
      )

  # The running step counts on the server.
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "What the assistant did")}>
        <.trace_step
          id="trace-thought"
          title={dgettext("examples", "Thought about the question")}
          duration={seconds("4")}
        >
          {dgettext(
            "examples",
            "The question is about opening hours, so the notes and the calendar should have the answer."
          )}
        </.trace_step>
        <.trace_step
          id="trace-search"
          title={dgettext("examples", "Searched the workspace")}
          duration={seconds("1.2")}
          open
        >
          <.trace>
            <.trace_step title={dgettext("examples", "Read the notes")} duration={seconds("0.3")} />
            <.trace_step
              id="trace-calendar"
              title={dgettext("examples", "Open the calendar")}
              status="error"
              duration={seconds("0.9")}
            >
              {dgettext("examples", "The calendar did not answer. The assistant went on without it.")}
            </.trace_step>
          </.trace>
        </.trace_step>
        <.trace_step
          id="trace-write"
          title={dgettext("examples", "Write the answer")}
          status="running"
          duration={seconds(@tick)}
        />
        <.trace_step title={dgettext("examples", "Check the answer")} status="pending" />
      </.trace>
    </div>
    """
  end

  defp seconds(number), do: dgettext("examples", "%{number} s", number: number)
end
