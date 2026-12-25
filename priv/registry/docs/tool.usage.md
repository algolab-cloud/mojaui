## Usage

```heex
<.trace label="What the assistant did">
  <.trace_step id="call-1" icon="search" title="Searched the orders" duration="0.4 s">
    <.code_block id="call-1-result" code={@result} />
  </.trace_step>
  <.trace_step icon="globe" title="Reading the page" status="running" />
</.trace>
```

`icon` says what kind of tool it is. While the call runs, the turning circle takes its place.

Say in the title what was done, in words people use, and not the name of the function. Ask first with a [confirmation](/components/confirmation) when the call changes something.

## Composition

```text
trace
└── trace_step (one for each call)
    └── code_block
```

## Accessibility

With an `icon` the status is drawn no more, but still read. When a call fails, let the title say so.
