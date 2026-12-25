Sehemu ya kumwandikia msaidizi, yenye kitufe cha kutuma ambacho hugeuka kuwa cha kusimamisha.

HTML pamoja na hook iliyo ndani ya kijenzi (`phx-hook=".PromptInput"`), bila UI SDK. Ni fomu
inayozunguka `input_group`: maandishi, safu ya zana chini yake, na kitufe.

```heex
<.prompt_input id="ask" on_submit="ask" on_stop="stop" busy={@answering} />
```

`on_submit` hupokea fomu: `%{"prompt" => text}`, chini ya `name` ukiiweka. Maandishi ya nafasi
tupu hayatumwi.

Jibu likiwa njiani, weka `busy`. Pamoja na `on_stop`, kitufe cha kutuma huwa cha kusimamisha;
bila hiyo huzimwa. Mtu anaweza kuendelea kuandika: `Enter` haitumi kitu hadi `busy` iishe, na
maandishi hubaki.

Maandishi ni ya kivinjari. Sehemu husafishwa seva ikishayapokea, si kabla: muunganisho
ukikatika njiani, bado yapo. Sasisho la seva au muunganisho mpya haubadilishi kinachoandikwa.
`value` huweka maandishi kwenye sehemu, kama ujumbe wa awali wa kubadilisha, pale `value`
inapobadilika.

`tools` ni safu iliyo kando ya kitufe: kitufe cha kuongeza faili, menyu ya modeli. `header`
iko juu ya maandishi, kwa faili zilizoongezwa. Zote ziko ndani ya fomu, kwa hiyo
`live_file_input` hufanya kazi hapo; inahitaji `on_change`. Weka `allow_empty` kukiwa na faili,
ili zitumwe bila maandishi.

## Sifa

- `id`: Lazima usipoweka `field`. Ni id ya fomu; sehemu ya kuandika ni `<id>-text`.
- `field`: Uga wa fomu. Hutoa jina, thamani na hali ya makosa.
- `name`: Jina ambalo maandishi hutumwa nalo. `prompt`, au la uga.
- `value`: Huweka maandishi haya kwenye sehemu yanapobadilika. Baada ya hapo ni ya kivinjari.
- `placeholder`: Huonekana sehemu ikiwa tupu. Kwa kawaida ni "Andika ujumbe…".
- `label`: Jina la sehemu kwa kisoma skrini. Kwa kawaida ni "Ujumbe".
- `on_submit`: Jina la tukio au `%JS{}`, kama `phx-submit`; hupokea fomu.
- `on_change`: Jina la tukio au `%JS{}`, kama `phx-change`. `live_file_input` iliyo ndani inaihitaji.
- `on_stop`: Jina la tukio au `%JS{}` la kusimamisha jibu. Bila hiyo hakuna kitufe cha kusimamisha.
- `target`: `phx-target` ya matukio.
- `busy`: Msaidizi anafanya kazi: hakuna kinachoweza kutumwa.
- `disabled`: Hakuna kinachoweza kuandikwa wala kutumwa.
- `allow_empty`: Huruhusu kutuma bila maandishi, kama kukiwa na faili.
- `rows`: Mistari ya kuanzia. Hukua pamoja na maandishi.
- `send_label`: Jina la kitufe cha kutuma. Kwa kawaida ni "Tuma".
- `stop_label`: Jina la kitufe cha kusimamisha. Kwa kawaida ni "Simamisha".
- `class`: Huunganishwa kwenye fremu, yaani `input_group`.
- `rest`: Huwekwa kwenye `<form>`.
- `header`: Juu ya maandishi, kama faili zilizoongezwa.
- `tools`: Kando ya kitufe: `input_group_button` na menyu.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Enter` | Hutuma maandishi. Kwenye kibodi ya skrini ya kugusa ni mstari mpya |
| `Shift+Enter` | Mstari mpya |
| `Tab` | Husogea hadi kwenye zana na kitufe |
