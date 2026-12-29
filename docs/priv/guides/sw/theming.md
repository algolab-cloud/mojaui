# Mandhari

Rangi, pembe, nafasi, vivuli na fonti ni vigeu vya CSS katika faili moja, `assets/css/moja_ui.css`. Badilisha thamani hapo na kila kijenzi kinafuata. Majina ni yale ya shadcn/ui, kwa hiyo seti ya rangi iliyotengenezwa kwa ajili yake inafaa hapa.

Mwonekano tunaotoa ni mtindo "Tulivu": mistari hafifu, karibu hakuna kivuli, pembe laini. Kwa mistari, vivuli na pembe za shadcn/ui, chagua "Kawaida" kwenye [kitengeneza mandhari](/themes), au endesha `mix moja_ui.theme a1HvWXNBcL`.

## Inavyofanya kazi

Kijenzi hakitaji rangi moja kwa moja. Kinasema `bg-primary` au `text-muted-foreground`, na mandhari inasema hiyo ni nini, mara moja kwa mwanga na mara moja kwa giza:

```css
:root {
  --primary: oklch(0.205 0 0);
  --primary-foreground: oklch(0.985 0 0);
}

.dark,
[data-theme="dark"] {
  --primary: oklch(0.922 0 0);
  --primary-foreground: oklch(0.205 0 0);
}
```

Jina lenye `-foreground` ni rangi ya maandishi na aikoni juu ya rangi iliyotangulia. Zibadilishe zote mbili pamoja.

**Badilisha thamani, si majina kamwe.** Vijenzi vinatafuta majina haya. `mix moja_ui.doctor` inakuambia moja likikosekana.

## Weka rangi za chapa yako

Chapa nyingi zinahitaji jozi mbili. Hii hapa ya kijani:

```css
:root {
  --primary: oklch(0.45 0.12 155);
  --primary-foreground: oklch(0.985 0 0);
  --ring: oklch(0.55 0.12 155);
}

.dark,
[data-theme="dark"] {
  --primary: oklch(0.75 0.14 155);
  --primary-foreground: oklch(0.2 0.03 155);
  --ring: oklch(0.6 0.12 155);
}
```

Hariri mistari pale ilipo ndani ya `moja_ui.css`. Rangi yoyote ya CSS inafaa: `oklch()`, `hsl()`, `#0a7d4f`. Tunatumia `oklch` kwa sababu namba sawa za mwanga zinaonekana na mwanga sawa, jambo linalorahisisha kupata rangi ya giza inayolingana na ya mwanga.

## Vigeu

### Nyuso na maandishi

| Kigeu | Matumizi |
|---|---|
| `--background`, `--foreground` | Ukurasa na maandishi yake |
| `--card`, `--card-foreground` | Kadi na paneli |
| `--popover`, `--popover-foreground` | Menyu, orodha, popover na toast |
| `--muted`, `--muted-foreground` | Maeneo tulivu, na maandishi ya pili popote |
| `--accent`, `--accent-foreground` | Safu iliyo chini ya kipanya au vitufe vya mishale |

### Vitendo

| Kigeu | Matumizi |
|---|---|
| `--primary`, `--primary-foreground` | Kitufe kikuu, kisanduku kilichochaguliwa, swichi iliyowashwa |
| `--secondary`, `--secondary-foreground` | Kitufe cha pili, beji tulivu |
| `--destructive` | Vitufe vya kufuta na makosa |
| `--link` | Viungo ndani ya maandishi. Ni `--primary` hadi uibadilishe |

### Mistari na fokasi

| Kigeu | Matumizi |
|---|---|
| `--border` | Mistari na fremu |
| `--input` | Fremu ya uga |
| `--ring` | Mstari unaozunguka chenye fokasi ya kibodi |
| `--radius` | Mviringo wa pembe |

### Nafasi, mistari na vivuli

| Kigeu | Matumizi |
|---|---|
| `--density` | Hatua moja ya nafasi. Kila kimo, nafasi ya ndani na pengo hutokana nayo: `h-9` ni hatua tisa |
| `--border-width` | Unene wa mistari na fremu |
| `--elevation-1` hadi `--elevation-4` | Vivuli: vidhibiti, kadi, menyu, dialog. Kuviondoa, andika `0 0 0 0 transparent` |

### Mwendo

| Kigeu | Matumizi |
|---|---|
| `--motion` | Muda ambao vitu huchukua kusogea. `1` kama ilivyobuniwa, `0.5` mara mbili haraka zaidi, `0` hakuna mwendo. Huwa `0` yenyewe kwa mtu aliyeomba mfumo wake upunguze mwendo |

Vitufe, tabs, menyu, dialog, pau na toast huifuata. Sheet na drawer husogea na kidole na zina mwendo wake: hutulia kwa mtu aliyeomba mwendo mdogo, lakini hazifuati nambari hii. Iweke kwenye `:root`, au chagua Mwendo kwenye [kitengeneza mandhari](/themes).

Kusogeza kitu chako mwenyewe mahali pake kinapofika, kipe class `animate-enter`. Hufanya kazi kila kitu hicho kinapowekwa kwenye ukurasa, kwa hiyo hata mara ya kwanza ukurasa unapofunguka.

### Fonti

| Kigeu | Matumizi |
|---|---|
| `--font-body` | Maandishi yote. Mwanzoni ni fonti ya programu yako mwenyewe |
| `--font-heading` | Vichwa vya habari, na vichwa vya kadi na dialog |

### Menyu

`--menu` na ndugu zake (`-foreground`, `-muted-foreground`, `-accent`, `-accent-foreground`, `-accent-muted`, `-destructive`, `-border`, `-backdrop`) zinapaka menyu na orodha za select na combobox. Zinafuata popover hadi uzibadilishe.

### Hali

| Kigeu | Matumizi |
|---|---|
| `--success`, `--success-foreground` | Imekamilika, imelipwa, yuko mtandaoni |
| `--warning`, `--warning-foreground` | Inahitaji kuangaliwa. Kwa maandishi na nukta |
| `--info`, `--info-foreground` | Vizuri kujua. Kwa maandishi na nukta |

### Chati

`--chart-1` hadi `--chart-5` ni mfululizo wa chati, kwa mpangilio. Tano tunazotoa zinatofautiana vya kutosha kutambuliwa na watu wanaoona rangi kwa namna tofauti.

### Upau wa pembeni

`--sidebar` na ndugu zake saba (`-foreground`, `-primary`, `-primary-foreground`, `-accent`, `-accent-foreground`, `-border`, `-ring`) zinapaka upau wa pembeni peke yake, kwa hiyo unaweza kuwa wa giza kando ya ukurasa wa mwanga.

## Pembe

Namba moja inaziweka zote. Kwa thamani ya kawaida ya `0.875rem`:

| Darasa | Ukubwa | Matumizi |
|---|---|---|
| `rounded-xs` | 5 px | Visanduku vya kuchagua, idadi ndogo kabisa |
| `rounded-sm` | 8 px | Beji, vichujio, lebo, safu za menyu na orodha |
| `rounded-md` | 11 px | Vitufe, uga, tooltip |
| `rounded-lg` | 14 px | Dialog, alert |
| `rounded-xl` | 20 px | Kadi |

Weka `--radius: 0.625rem` kwa pembe za shadcn/ui, au `0.375rem` kwa mwonekano mkali zaidi. Kwa `0`, kila pembe inakuwa mraba. Mbili ndogo zaidi zinaishia 5 px na 8 px, kwa hiyo kisanduku hakiwi duara kamwe, wala beji haiwi na ncha za duara.

Vitu vilivyo duara kwa asili tu ndivyo vinabaki duara daima: avatar, vitufe vya radio, switch, nukta, vishikio vya slider, njia za maendeleo na spinner.

## Rangi yako mwenyewe

Ipe jina, thamani kwa kila mandhari, na mstari unaoiambia Tailwind:

```css
/* app.css, after the imports */
:root {
  --brand: oklch(0.52 0.17 150);
  --brand-foreground: oklch(0.985 0 0);
}

.dark,
[data-theme="dark"] {
  --brand: oklch(0.72 0.17 150);
  --brand-foreground: oklch(0.2 0 0);
}

@theme inline {
  --color-brand: var(--brand);
  --color-brand-foreground: var(--brand-foreground);
}
```

Sasa `bg-brand` na `text-brand-foreground` zipo:

```heex
<.button class="bg-brand text-brand-foreground hover:bg-brand/90">Join</.button>
```

Ukiitumia mara nyingi, ongeza `variant` kwenye nakala yako ya `button.ex` badala yake.

## Mahali pamoja, madarasa mengine

Kila kijenzi kinapokea `class`, na unachopitisha kinashinda kilichopo:

```heex
<.button class="w-full">Save</.button>
<.card class="max-w-sm shadow-none">Plain</.card>
```

## Vidhibiti vidogo kila mahali

Urefu wa kawaida wa kitufe au uga ni 36 px. Kwa programu yenye vitu vingi, fanya ukubwa mdogo uwe wa kawaida:

```elixir
# config/config.exs
config :moja_ui, defaults: [size: "sm"]
```

Vitufe na uga vinakuwa 32 px, isipokuwa kimoja kiseme `size="default"`. Thamani hii inasomwa programu yako inapokusanywa.

## Kagua utofauti wa rangi

Baada ya kubadilisha rangi, angalia jozi. Maandishi yanahitaji angalau 4.5:1 dhidi ya kilicho nyuma yake, maandishi makubwa na mstari wa uga wenye fokasi 3:1. Rangi za kawaida zilichaguliwa kwa kuzingatia hilo. Rangi ya chapa yako inaweza kuhitaji kuwa nzito zaidi kwa maandishi kuliko kwa nembo.

Ukurasa wa [Mandhari](/themes) unakuwezesha kujaribu rangi na kunakili matokeo.
