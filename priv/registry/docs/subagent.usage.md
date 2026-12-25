## Usage

```heex
<.trace>
  <.trace_step id="stock-helper" icon="bot" title="The stock helper finished" duration="48 s">
    <.trace>
      <.trace_step title="Counted the boxes" />
      <.trace_step title="Compared them with the orders" />
    </.trace>
    <p class="mt-3 text-foreground">Six boxes are missing.</p>
  </.trace_step>
</.trace>
```

Several helpers are several steps in one `trace`. Each has its own `id`, so each stays open or closed by itself.

## Composition

```text
trace
└── trace_step (the helper)
    ├── trace
    │   └── trace_step (one for each step)
    └── what it found
```

## Accessibility

Put what the helper found last, in the normal text colour: it is what people look for.
