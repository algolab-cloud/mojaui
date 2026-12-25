## Matumizi

```heex
<.trace>
  <.trace_step id="stock-helper" icon="bot" title="Msaidizi wa stoo amemaliza" duration="sek. 48">
    <.trace>
      <.trace_step title="Alihesabu maboksi" />
      <.trace_step title="Aliyalinganisha na oda" />
    </.trace>
    <p class="mt-3 text-foreground">Maboksi sita hayapo.</p>
  </.trace_step>
</.trace>
```

Wasaidizi kadhaa ni hatua kadhaa ndani ya `trace` moja. Kila mmoja ana `id` yake, kwa hiyo kila mmoja hubaki wazi au amefungwa peke yake.

## Muundo

```text
trace
└── trace_step (msaidizi mdogo)
    ├── trace
    │   └── trace_step (moja kwa kila hatua)
    └── alichogundua
```

## Ufikikaji

Weka mwishoni alichogundua msaidizi, kwa rangi ya kawaida ya maandishi: ndicho watu wanachotafuta.
