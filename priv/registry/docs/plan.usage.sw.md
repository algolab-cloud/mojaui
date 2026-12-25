## Matumizi

```heex
<.trace>
  <.trace_step id="plan" icon="route" status="pending" title="Mpango" duration="1 kati ya 3" open>
    <.trace>
      <.trace_step title="Kunakili orodha ya wateja" status="done" />
      <.trace_step title="Kuunganisha waliojirudia" status="running" />
      <.trace_step title="Kuituma kwa timu" status="pending" />
    </.trace>
  </.trace_step>
</.trace>
```

Onyesha hatua kabla ya kazi kuanza, pamoja na kitufe cha kuianzisha. `duration` hubeba maandishi mafupi yoyote, hapa idadi ya hatua zilizokamilika.

## Muundo

```text
trace
└── trace_step (kichwa)
    └── trace
        └── trace_step (moja kwa kila hatua)
```

## Ufikikaji

Kila hatua husema hali yake kwa maneno. Sema katika `role="status"` mpango mzima unapokamilika, si kila hatua.
