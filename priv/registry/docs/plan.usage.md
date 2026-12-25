## Usage

```heex
<.trace>
  <.trace_step id="plan" icon="route" status="pending" title="Plan" duration="1 of 3" open>
    <.trace>
      <.trace_step title="Copy the customer list" status="done" />
      <.trace_step title="Join the doubles" status="running" />
      <.trace_step title="Send it to the team" status="pending" />
    </.trace>
  </.trace_step>
</.trace>
```

Show the steps before the work begins, with a button to start it. `duration` can hold any short text, here how many steps are done.

## Composition

```text
trace
└── trace_step (the title)
    └── trace
        └── trace_step (one for each step)
```

## Accessibility

Each step says its status in words. Say in a `role="status"` when the whole plan is done, not at every step.
