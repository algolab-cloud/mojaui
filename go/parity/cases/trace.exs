defmodule Parity.Cases.Trace do
  use Parity.Cases
  import MojaUI.Components.Trace

  def cases do
    assigns = %{}

    [
      {"statuses",
       ~H"""
       <.trace label="Run" class="gap-3">
         <.trace_step title="Wait" status="pending" />
         <.trace_step title="Work" status="running" icon="terminal" duration="2 s" />
         <.trace_step title="Finished" status="done" duration="0.4 s" />
         <.trace_step title="Broke" status="error" />
         <.trace_step title="Left out" status="skipped" />
       </.trace>
       """},
      {"custom icon",
       ~H"""
       <.trace>
         <.trace_step title="Shell" icon="terminal" class="ps-2" />
       </.trace>
       """},
      {"collapsible",
       ~H"""
       <.trace label="Nested">
         <.trace_step id="s1" title="Closed">One</.trace_step>
         <.trace_step id="s2" title="Open" open>Two</.trace_step>
       </.trace>
       """}
    ]
  end
end
