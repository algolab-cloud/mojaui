# Amri

MojaUI ina kazi saba za Mix. Ziendeshe kutoka mzizi wa programu yako, au kutoka programu ya web ya umbrella. `mix help moja_ui.add` inachapisha maelezo kamili ya moja.

| Kazi | Inachofanya |
|---|---|
| `mix moja_ui.init` | Inaandaa MojaUI, mara moja |
| `mix moja_ui.add` | Inanakili vijenzi na sehemu tayari kwenye programu yako |
| `mix moja_ui.list` | Inaonyesha vilivyopo na ulivyonavyo |
| `mix moja_ui.diff` | Inalinganisha nakala zako na rejista |
| `mix moja_ui.update` | Inasasisha nakala zako na kuacha mabadiliko yako |
| `mix moja_ui.doctor` | Inakagua kuwa kila kitu kinalingana |
| `mix moja_ui.lint` | Inakagua faili za vijenzi kwa kanuni za muundo |

## init

```sh
mix moja_ui.init
```

Inaandika mandhari, faili za imports na `moja_ui.json`, na kusakinisha `icon`. [Usakinishaji](/docs/installation) unaorodhesha kila faili.

| Chaguo | Maana |
|---|---|
| `--namespace` | Mwanzo wa jina la moduli za vijenzi. Kawaida: `MyAppWeb.Components.UI` |
| `--path` | Folda ya vijenzi. Kawaida: `lib/my_app_web/components/ui` |
| `--no-gettext` | Maandishi ya Kiingereza tu, kwa programu isiyo na Gettext |
| `--yes` | Usiulize kabla ya kuandika |
| `--dry-run` | Chapisha kila kinachoandikwa, usiandike chochote |

Chagua namespace na njia mara ya kwanza. Zinahifadhiwa ndani ya `moja_ui.json`, na thamani tofauti baadaye inakataliwa.

## add

```sh
mix moja_ui.add select dialog
mix moja_ui.add sign-in-simple
mix moja_ui.add --all
```

Majina ni yale ya `mix moja_ui.list`. Kistari kinaweza kuchukua nafasi ya mstari wa chini. Kwa kila kijenzi, na kwanza kwa vile kinavyovihitaji, `add`:

- inanakili faili na kuiweka katika namespace yako
- inaileta ndani ya `ui.ex`, na wijeti yake ndani ya `assets/js/moja_ui.js`
- inaongeza maandishi yake kwenye faili zako za `.po`
- inaandika nakala hiyo ndani ya `moja_ui.json`
- inachapisha ukubwa wa JavaScript inayoletwa

| Chaguo | Maana |
|---|---|
| `--all` | Kila kijenzi na sehemu tayari |
| `--force` | Andika juu ya nakala ulizohariri, na faili ambazo `add` haikuziandika |
| `--yes` | Usiulize kabla ya kusakinisha kinachohitajika na kijenzi |
| `--dry-run` | Chapisha kila kinachoandikwa, usiandike chochote |
| `--namespace`, `--path` | Kama kwa `init`, unapoendesha `add` kwanza |
| `--registry` | Soma folda nyingine ya rejista. Angalia [Rejista](/docs/registry) |

Bila `--force` mabadiliko yako yako salama. `add` inasimama, inataja faili na haiandiki chochote kabisa:

```text
lib/my_app_web/components/ui/button.ex: edited since it was installed (its hash differs from moja_ui.json)
** (Mix) moja_ui.add: nothing was written. Use --force to overwrite, or mix moja_ui.diff to see the changes.
```

## list

```sh
mix moja_ui.list
```

Mstari mmoja kwa kila kijenzi: daraja lake, ukubwa wa JavaScript yake baada ya gzip, toleo ulilosakinisha, na `edited` au `missing` pale inapokuwa hivyo. Sehemu tayari zinakuja baada ya vijenzi.

## diff

```sh
mix moja_ui.diff
mix moja_ui.diff select
```

Kwa kila kijenzi kilichosakinishwa, au vile unavyovitaja, inasema mojawapo ya haya na kuonyesha mistari inayotofautiana:

| Inasema | Maana yake |
|---|---|
| `up to date` | Nakala yako ni sawa na ya rejista |
| `registry changed` | Kuna toleo jipya, na hukuhariri lako |
| `edited here` | Ulibadilisha nakala yako |
| `registry changed and edited here` | Vyote viwili |
| `missing here` | Faili haipo |
| `not in this registry` | Ilitoka rejista nyingine |

Kwa `--exit-code` inaisha na hali 1 kitu chochote kisipokuwa sawa na rejista. Kumbuka kuwa mabadiliko yako mwenyewe yanahesabiwa pia.

## update

```sh
mix moja_ui.update
mix moja_ui.update select --dry-run
```

Inabadilisha nakala ambazo hukuzihariri. Kando ya uliyoihariri inaandika toleo jipya kama `select.ex.new` na kuiacha yako. [Kusasisha](/docs/updating) kunaeleza hatua kwa hatua.

| Chaguo | Maana |
|---|---|
| `--dry-run` | Chapisha kila kinachoandikwa, usiandike chochote |

## doctor

```sh
mix moja_ui.doctor
```

Inakagua kuwa faili zilizoandikwa zipo, nakala zinalingana na toleo la kifurushi, kila wijeti imeletwa, hakuna rangi ya mandhari iliyobadilishwa jina, na kila lugha ina maandishi. Makosa yanatoa hali 1, maonyo hayatoi, kwa hiyo inafaa kwenye CI. Haiandiki chochote.

## lint

```sh
mix moja_ui.lint
mix moja_ui.lint lib/my_app_web/components
```

Inasoma faili za vijenzi vyako kama maandishi na kuripoti kinachovunja kanuni za muundo: rangi ya moja kwa moja kama `bg-red-500` badala ya tokeni, pembe iliyo nje ya kipimo, mstari wa fokasi uliofifia mno, au maandishi yasiyotafsiriwa. Bila njia inasoma folda ya vijenzi vyako.

| Chaguo | Maana |
|---|---|
| `--format json` | Orodha moja ya JSON ya makosa na si kingine, kwa ajili ya zana |
| `--registry` | Soma folda za `components` na `examples` za rejista, kwa wanaoiandika |

Kanuni ni za maktaba. Kama programu yako ina lugha moja tu, kanuni ya `bare-text` italalamikia maandishi yako, na unaweza kuiacha.
