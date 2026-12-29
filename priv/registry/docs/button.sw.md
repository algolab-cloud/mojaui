Kitufe, au kiungo kinachofanana na kitufe.

Maandishi ya HTML tu, hakuna JavaScript. Linatoa `<button>`, au kiungo ukiweka `navigate`, `patch` au `href`, na madarasa yale yale. Aina na ukubwa ni vya shadcn/ui new-york v4.

```heex
<.button>Hifadhi</.button>
<.button variant="outline" size="sm" phx-click="refresh">Onyesha upya</.button>
<.button variant="destructive" loading={@deleting}>Futa</.button>
<.button navigate="/payments">Angalia malipo</.button>
<.button size="icon" label="Funga"><.icon name="x" /></.button>
```

Kiungo kilichozimwa hakina `href` na kina `aria-disabled="true"`, kwa sababu kiungo hakina hali ya `disabled`. Ukiweka `loading`, kitufe kinazimwa, kinapata `aria-busy="true"`, na mbele ya maudhui kunaonekana kiashiria cha kuzunguka na neno "Inapakia" (kwa wasomaji wa skrini tu).

Kwa kazi inayofanywa na seva, `state` hukifanya kitufe kitoe taarifa. Maneno hubadilika papo hapo, kutoka yako hadi "Inapakia", kisha "Imekamilika" au "Imeshindwa", na upana wa kitufe hubaki ule wa neno refu zaidi. Seva ndiyo huweka hali, na huirudisha `idle` jibu likishasomwa:

```heex
<.button state={@save} loading_label="Inahifadhi" phx-click="save">Hifadhi mabadiliko</.button>
```

Kitufe hupungua kidogo kinapobonyezwa. `--motion: 0` kwenye mandhari, au mpangilio wa mtu wa kupunguza mwendo, huzima miendo yote miwili.

Ukubwa wa aikoni (`icon`, `icon-xs`, `icon-sm`, `icon-lg`) hauna maandishi yanayoonekana, kwa hiyo `label` inahitajika: inakuwa `aria-label`. Ukiisahau, kuonyesha kitufe kunatoa `ArgumentError`.

`button_variants/1` inarudisha madarasa yale yale kama maandishi, ili kijenzi kingine (kiungo cha kurasa, kitendo cha dirisha) kiyatumie.

`hover="nudge"` husogeza ikoni ya mwisho kidogo mbele kielekezi au kitovu cha kibodi kikiwa kwenye kitufe, kwa mshale wa kwenda mbele. `nudge-back` husogeza ya kwanza kurudi nyuma. Zote hugeuka kwenye maandishi ya kulia kwenda kushoto.

## Sifa

- `type`: aina ya `<button>`: `button` (kawaida), `submit` au `reset`. Haitumiki kitufe kikiwa kiungo.
- `variant`: mwonekano: `default`, `destructive`, `outline`, `secondary`, `ghost` au `link`.
- `size`: ukubwa: `default`, `xs`, `sm`, `lg`, `icon`, `icon-xs`, `icon-sm` au `icon-lg`. Ukubwa wa `icon` ni miraba na unahitaji `label`.
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `loading`: inazima kitufe, inaweka `aria-busy`, na inaonyesha kiashiria cha kuzunguka na neno la "Inapakia" lililofichwa mbele ya maudhui.
- `state`: hali ya kitufe kinachotoa taarifa: `idle`, `loading`, `success` au `error`. Maneno hubadilika papo hapo, na `loading` pia inazima kitufe. Seva ndiyo inayoimiliki.
- `loading_label`: maneno ya hali `loading`. Kawaida ni "Inapakia".
- `success_label`: maneno ya hali `success`. Kawaida ni "Imekamilika".
- `error_label`: maneno ya hali `error`. Kawaida ni "Imeshindwa".
- `disabled`: inazima kitufe. Kiungo kinakosa `href` na kinapata `aria-disabled="true"`.
- `label`: jina la kitufe kwa teknolojia saidizi (`aria-label`). Inahitajika kwa ukubwa wa aikoni.
- `hover`: `none`, `nudge` (ikoni ya mwisho inasogea mbele) au `nudge-back` (ya kwanza inarudi nyuma).
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `button` au kiungo: `phx-click`, `form`, `name`, `value`, `aria-*`.
- `inner_block`: maudhui ya kitufe.

## Kibodi

Mtindo: Button

| Key | Action |
| --- | --- |
| `Enter` | Huwasha kitufe, au hufuata kiungo |
| `Space` | Huwasha kitufe (kiungo hakiwashwi na Space) |
