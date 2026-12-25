## Matumizi

```heex
<div class="grid items-start gap-4 sm:grid-cols-[13rem_minmax(0,1fr)]">
  <.tree id="files" label="Faili zilizobadilika" items={@files} value={@file} on_change="file" />
  <.code_block id="code" title={@file} code={@diff} diff />
</div>
```

Tumia njia nzima kama thamani ya kila faili, na uitafute faili kwa hiyo kwenye seva. Usisome kamwe njia iliyotoka kwenye kivinjari moja kwa moja kwenye diski.

## Muundo

```text
tree
code_block
```

## Ufikikaji

Mti huongozwa kwa vitufe vya mishale na ni kituo kimoja cha `Tab`. Upe `label`.
