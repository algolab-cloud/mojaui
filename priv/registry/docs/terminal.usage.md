## Usage

```heex
<.trace>
  <.trace_step id="run" icon="terminal" status="running" title="Running mix test" open>
    <.code_block
      id="run-output"
      title="mix test"
      icon="terminal"
      code={@output}
      streaming={@running}
      max_lines={12}
    />
  </.trace_step>
</.trace>
```

Send the output in pieces, about ten times a second at most, and not at every line. Keep the last few hundred lines on the page.

Colours that a command writes come as codes. Remove them, or the codes are shown as text.

## Composition

```text
trace
└── trace_step
    └── code_block
```

## Accessibility

The output is not spoken as it comes. The title says whether the command runs, is done or failed.
