## Usage

```heex
<.trace label="What the assistant did">
  <.trace_step id="find" title="Looked for the invoice page" open>
    <ul class="flex flex-wrap gap-1.5">
      <li><.badge variant="secondary">invoice_live.ex</.badge></li>
    </ul>
  </.trace_step>
  <.trace_step title="Changing the total" status="running" />
</.trace>
```

Add a step when it begins, not before. For steps that are known beforehand, see [plan](/components/plan).

## Composition

```text
trace
└── trace_step (one for each part of the work)
    └── badge (one for each file)
```

## Accessibility

The files are a list. When a file can be opened, make it a link and not a badge.
