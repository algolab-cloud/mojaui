## Matumizi

```heex
<.trace>
  <.trace_step id="error" status="error" title="mix run ilisimama kwa hitilafu" open>
    <p class="mb-3 font-mono text-xs">{@message}</p>
    <.trace label="Sehemu za msimbo">
      <.trace_step id="frame-1" icon="file-code" title="lib/shop/welcome.ex:8" open>
        <.code_block id="frame-1-code" code={@code} />
      </.trace_step>
      <.trace_step icon="file-code" title="priv/repo/seeds.exs:21" />
    </.trace>
  </.trace_step>
</.trace>
```

Weka kwanza sehemu za msimbo wako, na ufungue iliyo karibu zaidi na hitilafu. Kunja sehemu za maktaba ndani ya hatua moja.

## Muundo

```text
trace
└── trace_step (hitilafu)
    └── trace
        └── trace_step (moja kwa kila sehemu ya msimbo)
            └── code_block
```

## Ufikikaji

Msimbo na njia za faili husomwa kutoka kushoto kwenda kulia kwa kila lugha: weka `dir="ltr"` kwa zilizo nje ya `code_block`.
