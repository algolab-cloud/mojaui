# Utangulizi

mojaui ni seti ya vijenzi vya Phoenix LiveView, vyenye mwonekano wa shadcn/ui. Unanakili vijenzi unavyotaka kwenye programu yako, na kuanzia hapo ni msimbo wako. Kifurushi kidogo kinabaki nyuma yao kwa sehemu ambazo lazima ziwe rahisi kusasisha.

mojaui iko katika hatua za mwanzo (pre-alpha): unaweza kuisakinisha kutoka GitHub, lakini majina yanaweza kubadilika. [Mabadiliko](/docs/changelog) yanaeleza kilichokamilika.

## Kwa nini kunakili

Muundo haubaki kuwa sawa na wa maktaba. Mtu ataomba kitufe kidogo zaidi, mstari wa pili kwenye menyu, au mpangilio mwingine chini ya dialog. Ukiwa na maktaba ndani ya `deps/` unapambana na chaguo zake. Ukiwa na nakala unafungua faili na kuibadilisha.

- **Unaweza kuisoma.** Kijenzi ni faili moja ya Elixir yenye HTML yake, madarasa yake na maelezo yake.
- **Unaweza kuibadilisha.** Hakuna chaguo linalokosekana, kwa sababu msimbo uko kwenye programu yako.
- **Bado unaweza kuisasisha.** Kisakinishi kinakumbuka kilichoandika. Kinabadilisha nakala ambayo hukuigusa, na kinakuonyesha tofauti kwa ile uliyoihariri. Angalia [Kusasisha](/docs/updating).

## Kinachonakiliwa na kinachobaki

| Sehemu | Mahali ilipo | Nani anaibadilisha |
|---|---|---|
| Vijenzi na sehemu tayari | `lib/my_app_web/components/ui/` | Wewe |
| Rangi, pembe, hali ya giza | `assets/css/moja_ui.css` | Wewe |
| Maandishi ya vijenzi | `priv/gettext/<locale>/LC_MESSAGES/moja_ui.po` | Wewe |
| Orodha ya vilivyosakinishwa | `moja_ui.json` | Kisakinishi |
| Kuunganisha madarasa, maswali ya jedwali, toast, visaidizi vya test | Kifurushi `moja_ui` | Sisi |
| JavaScript ya menyu, dialog, select na wijeti nyingine | Kifurushi `moja_ui` | Sisi |

Kibodi na fokasi ni rahisi kukosea, na inachosha kuzirekebisha katika nakala nyingi. Ndiyo maana zinabaki kwenye kifurushi, na marekebisho yanakufikia kwa `mix deps.update`.

## Aina tatu za vijenzi

Ukurasa wa kijenzi unasema ni cha aina gani, na `mix moja_ui.list` inaiandika kama A, B au C.

- **HTML tu** (A). Hakuna JavaScript inayotumwa kwa ajili yake. Mifano ni button, card, table na data table.
- **HTML na skripti ndogo** (B). Skripti ni hook iliyoandikwa ndani ya faili ya kijenzi. Huongezi chochote kwenye `app.js`. Mifano ni toast, carousel na file upload.
- **HTML na UI SDK** (C). Ni wijeti yenye kushika fokasi, vitufe vya mishale au paneli inayoelea. Tabia yake inatoka UI SDK, iliyo ndani ya kifurushi. Mifano ni dialog, select, menyu na date picker.

## Imetengenezwa kwa LiveView

Seva inamiliki hali. Dialog ina `open`, select ina `value`, jedwali lina query, na zote tatu zinafuata assigns zako. Fomu zinatumia `Phoenix.HTML.Form` na makosa yake. Majedwali yanapokea streams. Wijeti iliyofunguliwa inabaki wazi seva inapobadilisha ukurasa unaoizunguka.

## Ulinganisho

| Swali | mojaui | Kifurushi cha vijenzi ndani ya deps | shadcn/ui |
|---|---|---|---|
| Kwa | Phoenix LiveView | Phoenix LiveView | React |
| Msimbo uko kwenye programu yako | Ndiyo | Hapana | Ndiyo |
| Kubadilisha mwonekano | Hariri faili au tokeni | Chaguo zinazotolewa | Hariri faili au tokeni |
| Masasisho | Amri moja, mabadiliko yako yanabaki | Amri moja | Kwa mkono au kwa zana yake |
| Inahitaji Node | Hapana, ila kwa maktaba ya chati ya hiari | Inategemea kifurushi | Ndiyo |

Kifurushi ndani ya `deps/` ni chaguo bora kama hutaki kamwe kumiliki HTML. mojaui ni ya timu zitakazoibadilisha.

## Kinachofuata

Anza na [Usakinishaji](/docs/installation). Kuona vilivyopo, fungua vijenzi kwenye menyu.
