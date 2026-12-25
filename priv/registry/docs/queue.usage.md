## Usage

```heex
<.trace label="The assistant's list">
  <.trace_step id="todo" status="pending" title="To do" duration="2" open>
    <.trace>
      <.trace_step :for={item <- @todo} title={item} status="pending" />
    </.trace>
  </.trace_step>
  <.trace_step id="done" title="Done" duration="1">
    <.trace>
      <.trace_step :for={item <- @done} title={item} />
    </.trace>
  </.trace_step>
</.trace>
```

Give the lists an `id`. They then stay open or closed when an item moves from one to the other.

## Composition

```text
trace
└── trace_step (one for each list)
    └── trace
        └── trace_step (one for each item)
```

## Accessibility

The number of items is text beside the title, so it is read with it.
