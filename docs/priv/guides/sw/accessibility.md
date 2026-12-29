# Ufikivu

Vijenzi vinafuata mitindo ya ARIA Authoring Practices ya W3C, na ukurasa wa kila kimoja unataja upi na kuorodhesha vitufe. Hiyo ni nusu ya skrini inayofikika. Nusu nyingine ni yako, na ukurasa huu unasema ni ipi.

## Unachopata

- **Kibodi.** Kila kitu kinaweza kufikiwa na kutumiwa bila kipanya. Menyu na orodha zinakwenda kwa vitufe vya mishale, herufi zinarukia kipengee, `Escape` inafunga kilicho wazi.
- **Fokasi inakwenda mahali panapofaa.** Dialog inaichukua, inaishika ndani, na kuirudisha kwenye kitufe kilichoifungua.
- **Unaweza kuiona fokasi.** Mstari wake una rangi kamili ya `--ring`, si iliyofifishwa nusu.
- **Lebo zimeunganishwa na uga wake.** `<.field>` inaunganisha lebo, maelezo na kosa, na kosa jipya linasomwa kwa sauti.
- **Majina yanadaiwa.** Kitufe cha aikoni bila `label` kinatoa kosa mara ya kwanza kinapochorwa, kwa hiyo unakutana nalo kabla ya watumiaji wako.
- **Maneno yanayosikika yametafsiriwa**, kama yale yanayoonekana. Angalia [Lugha](/docs/languages).
- **Mwendo mdogo.** Uhuishaji unasimama kwa watu walioomba hivyo kwenye mfumo wao.
- **Utofauti wa rangi.** Maandishi katika mandhari ya kawaida yana angalau 4.5:1, na kingo za checkbox, radio na switch 3:1.

## Kilichobaki kwako

### Sema kitu ni nini

`label` ndiyo inayosemwa na msomaji wa skrini. "Oda" ni nzuri, "Jedwali" si nzuri.

```heex
<.data_table id="orders" label="Orders" rows={@orders}>
  <:col :let={o} label="Customer">{o.customer}</:col>
</.data_table>

<.button size="icon" variant="ghost" label="Delete order 1024" phx-click="delete">
  <.icon name="hero-trash" />
</.button>
```

Katika orodha ya safu ishirini, "Futa" mara ishirini haimsaidii mtu. Sema kinachofutwa.

### Ipe dialog kichwa chake

Kila `dialog_content` inahitaji `dialog_title`: ndilo jina la dirisha. Kama kisionekane, kifiche kwa macho tu, kwa `class="sr-only"`.

### Weka vichwa kwa mpangilio

Ukurasa una `h1` moja, kisha `h2`, kisha `h3`. `card_title` si kichwa cha ukurasa yenyewe, kwa kuwa kadi haiwezi kujua ilipo. Ifanye iwe kimoja kama kadi inaanzisha sehemu ya ukurasa:

```heex
<.card_title role="heading" aria-level="2">Payments</.card_title>
```

### Usiipoteze fokasi

Kitufe kinapojiondoa, au safu kilimo, fokasi inarudi juu ya ukurasa. Ipeleke mahali fulani:

```heex
<.button phx-click={JS.push("delete") |> JS.focus(to: "#orders-select-all")}>Delete</.button>
```

### Usiseme kwa rangi peke yake

Nyekundu na kijani zinafanana kwa watu wengi. Andika "Imelipwa" kando ya nukta ya kijani. Kwenye chati, taja majina ya mistari.

### Kagua rangi zako

`--primary` mpya inahitaji `--primary-foreground` inayosomeka juu yake. [Mandhari](/docs/theming) ina jozi zote.

## Ipime

1. Weka kipanya kando na ufanye kazi nzima kwa kibodi. Je, unaona ulipo kila wakati?
2. Washa msomaji wa skrini: VoiceOver kwenye Mac au iPhone, TalkBack kwenye Android, NVDA kwenye Windows. Sikiliza fomu moja na jedwali moja.
3. Kuza hadi asilimia 200. Kitu kisikatwe.
4. Endesha axe au Lighthouse. Zinapata majina yanayokosekana na rangi hafifu, lakini ni sehemu tu ya matatizo yote. Hatua ya 1 na 2 zinapata yaliyobaki.

Kijenzi kikifanya kitu vibaya, hilo ni kosa la mojaui, si la skrini yako.
