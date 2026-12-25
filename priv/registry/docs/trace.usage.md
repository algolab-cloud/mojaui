## Usage

```heex
<.trace label="Order steps">
  <.trace_step title="Payment checked" status="done" duration="1 s" />
  <.trace_step title="Packing" status="running" />
</.trace>
```

A step with content needs an `id`.

## Composition

```text
trace
└── trace_step
    └── trace (nested)
```

## Accessibility

A change of status is not announced. When the person is waiting for the result, say it in a `role="status"` of your own.
