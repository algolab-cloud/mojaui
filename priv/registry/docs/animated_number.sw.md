Nambari ambayo tarakimu zake zinazunguka hadi thamani mpya inapobadilika.

HTML na CSS tu, hakuna JavaScript. Seva inachora thamani mpya, na tarakimu zilizobadilika zinazunguka; zisizobadilika zinabaki mahali pake.

```heex
<.animated_number id="orders" value={@orders} />
<.animated_number id="total" value={@total} class="text-3xl font-semibold" />
<.animated_number id="rate" value="98.4%" />
```

`value` ni nambari au maandishi ya kuonyesha. Nambari kamili inapata koma kati ya maelfu. Nambari yenye desimali itoe kama maandishi, kama unavyotaka isomwe. Tarakimu 0 hadi 9 pekee ndizo zinazozunguka; sarafu, koma au alama inabaki tuli.

Kisoma skrini kinasikia nambari nzima, si tarakimu moja moja. Badiliko halitangazwi: weka nambari ndani ya eneo la `role="status"` pale inapohitajika.

Tarakimu zinahesabiwa kutoka kulia, kwa hiyo `id` inahitajika. Mwendo unachukua `--motion-slow` na unasimama chini ya `prefers-reduced-motion`; hapo nambari inabadilika tu.

## Sifa

- `id`: inahitajika. Vitambulisho vya tarakimu vinatokana nayo.
- `value`: nambari kamili, au maandishi ya kuonyesha kama `98.4%`. `nil` inaonyesha kistari.
- `class`: ukubwa na uzito wa maandishi.
- `rest`: sifa nyingine zinazopelekwa kwenye `span`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
