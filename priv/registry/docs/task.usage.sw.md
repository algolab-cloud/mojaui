## Matumizi

```heex
<.trace label="Alichofanya msaidizi">
  <.trace_step id="find" title="Alitafuta ukurasa wa ankara" open>
    <ul class="flex flex-wrap gap-1.5">
      <li><.badge variant="secondary">invoice_live.ex</.badge></li>
    </ul>
  </.trace_step>
  <.trace_step title="Anabadilisha jumla" status="running" />
</.trace>
```

Ongeza hatua inapoanza, si kabla. Kwa hatua zinazojulikana mapema, angalia [plan](/components/plan).

## Muundo

```text
trace
└── trace_step (moja kwa kila sehemu ya kazi)
    └── badge (moja kwa kila faili)
```

## Ufikikaji

Faili ni orodha. Kama faili inaweza kufunguliwa, ifanye kiungo, si badge.
