## Usage

```heex
<.trace>
  <.trace_step id="error" status="error" title="mix run stopped with an error" open>
    <p class="mb-3 font-mono text-xs">{@message}</p>
    <.trace label="Frames">
      <.trace_step id="frame-1" icon="file-code" title="lib/shop/welcome.ex:8" open>
        <.code_block id="frame-1-code" code={@code} />
      </.trace_step>
      <.trace_step icon="file-code" title="priv/repo/seeds.exs:21" />
    </.trace>
  </.trace_step>
</.trace>
```

Put the frames of your own code first and open the one nearest to the error. Fold the frames of libraries into one step.

## Composition

```text
trace
└── trace_step (the error)
    └── trace
        └── trace_step (one for each frame)
            └── code_block
```

## Accessibility

Code and paths are read from left to right in every language: set `dir="ltr"` on those outside a `code_block`.
