## Matumizi

```heex
<.trace label="Alichofanya msaidizi">
  <.trace_step id="call-1" icon="search" title="Alitafuta kwenye oda" duration="sek. 0.4">
    <.code_block id="call-1-result" code={@result} />
  </.trace_step>
  <.trace_step icon="globe" title="Anasoma ukurasa" status="running" />
</.trace>
```

`icon` husema ni zana ya aina gani. Wito unapoendelea, duara linalozunguka huchukua nafasi yake.

Sema kwenye kichwa kilichofanyika, kwa maneno ya watu, si jina la kitendakazi. Uliza kwanza kwa [confirmation](/components/confirmation) wito ukibadilisha kitu.

## Muundo

```text
trace
└── trace_step (moja kwa kila wito)
    └── code_block
```

## Ufikikaji

Ukiweka `icon`, hali haichorwi tena lakini bado husomwa. Wito ukishindwa, kichwa kiseme hivyo.
