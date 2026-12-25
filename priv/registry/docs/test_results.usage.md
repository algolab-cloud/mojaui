## Usage

```heex
<.trace>
  <.trace_step id="tests" status="error" title="3 tests: 1 passed, 1 failed, 1 skipped" open>
    <.trace>
      <.trace_step title="adds up the lines" />
      <.trace_step id="failure" status="error" title="takes the discount off" open>
        <.code_block id="failure-message" code={@failure} variant="destructive" />
      </.trace_step>
      <.trace_step status="skipped" title="prints the receipt" />
    </.trace>
  </.trace_step>
</.trace>
```

Open the way to each failure and leave the rest closed. The numbers are in the title, so they are seen without opening anything.

## Composition

```text
trace
└── trace_step (the run)
    └── trace
        └── trace_step (one for each file)
            └── trace
                └── trace_step (one for each test)
                    └── code_block (the failure)
```

## Accessibility

Passed, failed and skipped differ by their icon and by a word for screen readers, not by colour alone.
