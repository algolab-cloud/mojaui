## Matumizi

```heex
<.trace label="Alichofanya msaidizi">
  <.trace_step id="work" title="Alichunguza kwa hatua 2" status="done">
    <.trace>
      <.trace_step title="Alisoma hati za usafirishaji" />
      <.trace_step title="Alilinganisha njia" />
    </.trace>
  </.trace_step>
</.trace>
```

Hatua ya nje hubeba orodha ya ndani. Ipe `id`, ili ibaki jinsi mtu alivyoiacha wakati hatua zinaongezwa.

Andika kichwa kwa wakati uliopo inapoendelea, na kwa wakati uliopita inapokamilika.

## Muundo

```text
trace
└── trace_step (muhtasari)
    └── trace
        └── trace_step (moja kwa kila hatua)
```

## Ufikikaji

Muhtasari ni kitufe kinachofungua na kufunga. Hatua mpya hazitangazwi: sema kwamba jibu liko tayari katika `role="status"`.
