## Matumizi

```heex
<.trace label="Orodha ya msaidizi">
  <.trace_step id="todo" status="pending" title="Za kufanya" duration="2" open>
    <.trace>
      <.trace_step :for={item <- @todo} title={item} status="pending" />
    </.trace>
  </.trace_step>
  <.trace_step id="done" title="Zilizokamilika" duration="1">
    <.trace>
      <.trace_step :for={item <- @done} title={item} />
    </.trace>
  </.trace_step>
</.trace>
```

Zipe orodha `id`. Hapo hubaki wazi au zimefungwa kitu kinapohama kutoka moja kwenda nyingine.

## Muundo

```text
trace
└── trace_step (moja kwa kila orodha)
    └── trace
        └── trace_step (moja kwa kila kitu)
```

## Ufikikaji

Idadi ya vitu ni maandishi kando ya kichwa, kwa hiyo husomwa pamoja nacho.
