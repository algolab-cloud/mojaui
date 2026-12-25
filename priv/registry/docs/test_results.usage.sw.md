## Matumizi

```heex
<.trace>
  <.trace_step id="tests" status="error" title="Majaribio 3: 1 limefaulu, 1 limeshindwa, 1 limerukwa" open>
    <.trace>
      <.trace_step title="hujumlisha mistari" />
      <.trace_step id="failure" status="error" title="huondoa punguzo" open>
        <.code_block id="failure-message" code={@failure} variant="destructive" />
      </.trace_step>
      <.trace_step status="skipped" title="huchapisha risiti" />
    </.trace>
  </.trace_step>
</.trace>
```

Fungua njia ya kuelekea kila lililoshindwa na uache mengine yamefungwa. Idadi ziko kwenye kichwa, kwa hiyo huonekana bila kufungua chochote.

## Muundo

```text
trace
└── trace_step (uendeshaji)
    └── trace
        └── trace_step (moja kwa kila faili)
            └── trace
                └── trace_step (moja kwa kila jaribio)
                    └── code_block (kushindwa)
```

## Ufikikaji

Yaliyofaulu, yaliyoshindwa na yaliyorukwa hutofautiana kwa ikoni na kwa neno la visoma skrini, si kwa rangi tu.
