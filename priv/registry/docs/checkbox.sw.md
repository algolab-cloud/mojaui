Kisanduku kinachowashwa au kuzimwa, au hali ya kati (indeterminate).

HTML tu, hakuna JavaScript. Kinatoa `<input type="checkbox">` asilia, kwa hiyo `Space` kinakibadilisha, fomu inakituma, na kisoma-skrini kinakitangaza bila msaada wowote. Alama ya tiki ni aikoni ya Lucide `check` ambayo CSS inaionyesha kisanduku kikiwa `:checked` (`peer-checked:`).

Umbo ni la shadcn: `size-4 rounded-xs border border-input shadow-xs`, na `bg-primary` pamoja na tiki kikiwa kimewashwa.

`size` ni `sm` (px 14), `default` (px 16) au `lg` (px 20). `mark` ni alama ya ndani, `check` au `x`; inachorwa kama mstari kisanduku kinapoteuliwa. `tone` ni rangi kikiteuliwa: `primary`, `success` kwa jambo lililokamilika, au `destructive` kwa kitu kitakachofutwa.

Ukiweka `field={@form[:terms]}`, id, jina na hali vinatoka kwenye uga wa fomu. Uga wa kweli/siyo kweli hutuma `"false"` kutoka kwa input iliyofichwa kwanza, kwa hiyo kisanduku ambacho hakijateuliwa bado kinamfikia seva, kama `<.input type="checkbox">` ya Phoenix. Ndani ya `<.field>` lebo, maelezo na maandishi ya kosa vinaunganishwa kwa ajili yako:

```heex
<.field :let={c} field={@form[:terms]} label="Kubali masharti" orientation="horizontal">
  <.checkbox {c} />
</.field>
```

## Hali

`checked` ndiyo hali. Isipowekwa, `value` inasomwa kama thamani ya fomu: `true` na `"true"` vinakiteua kisanduku. `value` yoyote nyingine ni maandishi ambayo kisanduku kinatuma kikiwa kimeteuliwa, kwa kundi la visanduku vyenye jina moja (`name="roles[]" value="admin"`); weka `checked` kwa hivyo, au acha thamani ya orodha ya `field` iamue. Kisanduku cha kundi hakitumi `"false"` iliyofichwa.

## Hali ya kati

`indeterminate` inaonyesha kistari badala ya tiki na inaweka `data-indeterminate="true"`. HTML haina sifa kwa hali hii, ina mali ya skripti tu, na `aria-checked="mixed"` ya ARIA hairuhusiwi kwenye kisanduku asilia ambacho mali yake ya skripti haijawekwa (axe inaripoti). Kwa hiyo kisoma-skrini kinaambiwa kupitia maelezo ya kisanduku: "Imechaguliwa kwa sehemu" (`dgettext`), yaliyounganishwa na `aria-describedby` ya kisanduku chenyewe. `id` inahitajika kwa hilo. Seva ndiyo inayoimiliki hali hii: ichore kutoka kwa data yako (kisanduku cha "chagua vyote" juu ya safu kadhaa zilizochaguliwa) na iisasishe kutoka `phx-click` au `phx-change`. Baada ya kubofya kivinjari tayari kimekibadilisha kisanduku, kwa hiyo kisanduku kinachobaki katika hali ya kati hadi seva ijibu kinaweza kuonyesha kistari cha zamani kwa muda mfupi.

Kisanduku kisicho na maandishi yanayoonekana karibu nacho kinahitaji jina: `<.label for={id}>`, `<.field>`, au `aria-label` kwenye sifa.

## Sifa

- `id`: id ya kisanduku. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: thamani ya fomu (`true` au `"true"` inakiteua kisanduku), au maandishi ambayo kisanduku cha kundi kinatuma kikiteuliwa. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:terms]`. Unatoa id, jina, hali na `aria-invalid`.
- `checked`: hali. Ikiwa `nil`, inasomwa kutoka `value`, au kutoka kwenye orodha ya uga kwa kundi.
- `indeterminate`: inaonyesha kistari na kinaelezwa kama "Imechaguliwa kwa sehemu". Inahitaji `id`. Seva inamiliki hali hii.
- `hidden_input`: kama kutuma `"false"` kutoka kwa input iliyofichwa kisanduku kikiwa hakijateuliwa. Kwa kawaida inatumwa kwa kisanduku kimoja chenye jina, na haitumwi kwa kundi.
- `size`: px 16 (`default`), px 14 (`sm`) au px 20 (`lg`).
- `mark`: alama kwenye kisanduku kilichoteuliwa: `check` au `x`.
- `tone`: rangi ya kisanduku kilichoteuliwa: `primary`, `success` au `destructive`.
- `disabled`: kinazima kisanduku.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwenye `input`.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `aria-*` (kama `aria-label`), `phx-*`.

## Kibodi

Mtindo: Checkbox

| Kitufe | Kitendo |
| --- | --- |
| `Space` | Hukibadilisha kisanduku |
