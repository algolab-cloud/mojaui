Slaidi unazozisogeza kwa kutelezesha kidole, kwa vitufe vya mshale au kwa vitufe vya iliyotangulia na inayofuata.

Daraja B: maandishi ya HTML pamoja na kiunganishi cha ndani ya faili (`phx-hook=".Carousel"`), bila UI SDK. Slaidi ziko kwenye safu (au safu wima) inayosogea kwa CSS scroll-snap, kwa hiyo kutelezesha kidole, gurudumu na padi ya kugusa vyote hufanya kazi na kila mara husimama kwenye slaidi. Kiunganishi hufanya tu kile CSS haiwezi: husogeza slaidi moja kwa vitufe na vitufe vya mshale, huzima vitufe kwenye ncha, na huipa kila slaidi jina kama "1 kati ya 5".

```heex
<.carousel id="photos" label="Picha" class="mx-12 w-full max-w-xs">
  <.carousel_content>
    <.carousel_item :for={photo <- @photos}>…</.carousel_item>
  </.carousel_content>
  <.carousel_previous />
  <.carousel_next />
</.carousel>
```

Weka `orientation="vertical"` kwa safu wima (mpe `carousel_content` urefu, kwa mfano `class="h-[200px]"`). Weka `basis-1/2` au `basis-1/3` kwenye `carousel_item` ili kuonyesha slaidi kadhaa kwa pamoja. Vitufe viko nje ya karoseli, kama shadcn, kwa hiyo acha nafasi (`mx-12`). `dir="rtl"` hufanya kazi kama kwenye kipengele chochote: slaidi zinakwenda kutoka kulia kwenda kushoto, "iliyotangulia" iko kulia na vitufe vya mshale vinabadilishana.

Mzizi ni `role="region"` wenye `aria-roledescription="carousel"`, na kila slaidi ni `role="group"` yenye `aria-roledescription="slide"` na `aria-label` kama "2 kati ya 5". Mpe karoseli `label` ili iwe na jina. Slaidi yenye `label` yake huiweka.

Safu inayosogea ni mahali pa kitovu (`tabindex="0"`), kwa sababu inaweza kusogea na mtumiaji wa kibodi lazima aifikie. Vitufe vya mshale ndani ya karoseli husogeza slaidi moja, isipokuwa kwenye sehemu ya kuandika.

Pengo kati ya slaidi ni `--carousel-gap` (1rem). Libadilishe kwenye karoseli, si kwenye sehemu zake: `<.carousel class="[--carousel-gap:0.25rem]">`.

## Sifa

### carousel

- `id`: Inahitajika: kiunganishi hupata slaidi na vitufe vyake kwa kitambulisho hiki.
- `orientation`: `horizontal` (kawaida) au `vertical`. `vertical` huweka slaidi kwenye safu wima.
- `value`: Slaidi ya kuonyesha, kuanzia 0. Ikibadilishwa, karoseli husogea, na hakuna tukio linalorudi.
- `per_view`: Slaidi ngapi zionekane kwa pamoja, 1 hadi 6. Kwa skrini nyingine: `class="md:[--per-view:3]"`.
- `align`: `start` (kawaida), au `center` ili slaidi itulie katikati.
- `loop`: Baada ya slaidi ya mwisho huja ya kwanza.
- `autoplay`: Husogea yenyewe baada ya milisekunde hizo. Husubiri chini ya kipanya, kitovu kikiwa ndani na ukurasa ukiwa umefichwa, na haianzi kwa mtu aliyeomba mwendo mdogo. Weka `carousel_play` ndani.
- `on_change`: Jina la tukio au `%JS{}`, hutumwa slaidi inayoonekana ikibadilika: `%{"id" => id, "value" => index}`. `target` ni `phx-target` yake.
- `label`: Jina la eneo (`aria-label`), kwa mfano "Picha".
- `class`: Madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: Sifa nyingine zinazowekwa kwenye mzizi: `dir`, `aria-labelledby` (badala ya `label`), `data-*`.
- `inner_block`: `carousel_content`, `carousel_previous` na `carousel_next`.

### carousel_content

- `class`: Madarasa ya ziada kwenye safu ya ndani, kwa mfano urefu wa karoseli wima.
- `rest`: Sifa nyingine zinazowekwa kwenye safu ya ndani.
- `inner_block`: Slaidi (`carousel_item`).

### carousel_item

- `label`: Hubadilisha jina "1 kati ya 5" la slaidi hii.
- `class`: Madarasa ya ziada, kwa mfano `basis-1/2`.
- `rest`: Sifa nyingine.
- `inner_block`: Maudhui ya slaidi.

### carousel_previous

- `label`: Jina la kitufe. Kawaida ni "Slaidi iliyotangulia" kwa lugha ya ukurasa.
- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine.

### carousel_next

- `label`: Jina la kitufe. Kawaida ni "Slaidi inayofuata" kwa lugha ya ukurasa.
- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine.

### carousel_play

Husimamisha slaidi zinazosogea zenyewe, na kuziendesha tena.

- `stop_label`: Jina lake slaidi zikisogea. Kawaida ni "Simamisha slaidi".
- `play_label`: Jina lake zikiwa zimesimama. Kawaida ni "Endesha slaidi".
- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine.

## Kibodi

Mtindo: Carousel

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamisha kitovu kati ya safu ya slaidi na vitufe |
| `Enter` | Huwasha kitufe chenye kitovu: iliyotangulia, inayofuata, au endesha na simamisha |
| `Space` | Huwasha kitufe chenye kitovu: iliyotangulia, inayofuata, au endesha na simamisha |
| `ArrowRight` | Huonyesha slaidi inayofuata (iliyotangulia kwa `dir="rtl"`); wima: `ArrowDown` |
| `ArrowLeft` | Huonyesha slaidi iliyotangulia (inayofuata kwa `dir="rtl"`); wima: `ArrowUp` |
