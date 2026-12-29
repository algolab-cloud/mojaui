Kitufe kinachofanya kazi baada tu ya kushikiliwa, kwa jambo ambalo ni gumu kulirudisha.

```heex
<.hold_button id="delete-order" on_confirm="delete">Shikilia kufuta</.hold_button>
```

Rangi inajaza kitufe kinaposhikiliwa, kwa kidole, kipanya, `Enter` au `Space`. Ukiachia kabla ya mwisho inarudi, na hakuna kinachotokea. Maandishi yaseme kwamba kinashikiliwa.

Mtu asiyeweza kushikilia hajafungiwa nje: teknolojia saidizi inayotuma mbofyo wa kawaida (kisoma skrini, udhibiti wa sauti) inapata hatua ya pili. Mbofyo wa kwanza unasema "Bonyeza tena kuthibitisha", na wa pili ndani ya sekunde tano unathibitisha.

Ni kinga dhidi ya kuteleza, si swali. Pale mtu anapohitaji kusoma kitakachopotea, tumia `alert_dialog`.

Ujazo unaonyesha muda uliobaki, kwa hiyo unabaki hata chini ya `prefers-reduced-motion`.

## Sifa

- `id`: inahitajika na hook.
- `on_confirm`: jina la tukio au `%JS{}`, hutekelezwa mara moja kinaposhikiliwa hadi mwisho.
- `target`: `phx-target` ya `on_confirm`.
- `duration`: muda wa kushikilia, kwa milisekunde. Kawaida ni 1200.
- `variant`, `size`: kama kwenye `button`.
- `tone`: rangi ya kujaza: `destructive` au `primary`.
- `again_text`: husemwa baada ya mbofyo wa kawaida.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `button`.
- `inner_block`: maandishi, kama "Shikilia kufuta".

## Kibodi

Mtindo: Button

| Kitufe | Kitendo |
|---|---|
| `Enter` | Kikishikiliwa hadi mwisho, kinathibitisha |
| `Space` | Kikishikiliwa hadi mwisho, kinathibitisha |
| `Escape` | Kinarudisha ushikiliaji ulioanza |
