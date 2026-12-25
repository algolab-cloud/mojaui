## Usage

```heex
<.trace label="What the assistant did">
  <.trace_step id="work" title="Looked into it in 2 steps" status="done">
    <.trace>
      <.trace_step title="Read the delivery notes" />
      <.trace_step title="Compared the routes" />
    </.trace>
  </.trace_step>
</.trace>
```

The outer step holds the inner list. Give it an `id`, so that it stays as the person left it while steps are added.

Write the title in the present tense while it runs and in the past tense when it is done.

## Composition

```text
trace
└── trace_step (the summary)
    └── trace
        └── trace_step (one for each step)
```

## Accessibility

The summary is a button that opens and closes. New steps are not spoken: say that the answer is ready in a `role="status"`.
