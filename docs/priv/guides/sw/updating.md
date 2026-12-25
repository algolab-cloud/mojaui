# Kusasisha

Kuna vitu viwili vya kusasisha: kifurushi, na nakala zako. Vinakwenda kila kimoja peke yake kwa makusudi. Kifurushi kinaweza kuwa kipya huku kijenzi kikibaki unavyokipenda.

## 1. Sasisha kifurushi

```sh
mix deps.update moja_ui
```

Kwa kitegemezi cha njia (path), sasisha nakala ya msimbo badala yake. Wijeti, `MojaUI.TableQuery`, toast na visaidizi vya test sasa ni vipya. Vijenzi vyako bado ni vya zamani, na hiyo ni sawa. Kimoja kisipolingana tena na kifurushi, ukusanyaji unakuonya na kutaja amri ya kuendesha.

## 2. Ona kilichobadilika

```sh
mix moja_ui.diff
```

```text
* button: up to date
* card: registry changed
    --- a/lib/my_app_web/components/ui/card.ex (your copy)
    +++ b/lib/my_app_web/components/ui/card.ex (registry, rewritten)
    ...
* select: registry changed and edited here

1 up to date, 1 registry changed, 1 registry changed and edited here
```

Mistari yenye `-` ni yako, yenye `+` ni ya rejista, ikiwa na majina ya moduli zako tayari. [Mabadiliko](/docs/changelog) yanasema kwa nini, na kuorodhesha chini ya "Nakili tena" vinavyofaa kuchukuliwa.

## 3. Ichukue

```sh
mix moja_ui.update
```

Kinachotokea kinategemea swali moja: je, uliihariri faili?

| Nakala yako | `update` inafanya nini |
|---|---|
| Haikuhaririwa | Inaibadilisha, pamoja na maandishi na wijeti zake mpya |
| Ilihaririwa, na rejista imebadilika | Inaiacha, inaandika mpya kando yake kama `select.ex.new`, na kuchapisha tofauti |
| Ilihaririwa, na rejista haikubadilika | Hakuna |
| Haipo | Hakuna. `mix moja_ui.add` inairudisha |

Hakuna kinachounganishwa kwa ajili yako. Muunganiko mbaya ndani ya HTML ni vigumu kuuona, na wewe unajua vizuri zaidi kwa nini uliibadilisha.

Baada ya hapo:

```sh
mix moja_ui.doctor
mix test
```

## Kuchukua faili ya .new

Fungua faili zote mbili kando kwa kando. Leta unachotaka kwenye yako, na ufute faili ya `.new`. Haikusanywi, kwa hiyo haidhuru unapoamua.

Kama ungependa toleo jipya na kufanya badiliko lako tena:

```sh
mv lib/my_app_web/components/ui/select.ex.new lib/my_app_web/components/ui/select.ex
```

Kisha endesha `mix moja_ui.add select`. Faili tayari ni ya rejista, kwa hiyo hakuna kinachoandikwa juu yake; kumbukumbu tu ndani ya `moja_ui.json` inarekebishwa. `mix moja_ui.add select --force` inafanya hatua zote mbili kwa mara moja.

## Mandhari

`assets/css/moja_ui.css` ni yako na haisasishwi kamwe. Toleo jipya likiwa na rangi mpya, `mix moja_ui.doctor` inataja kigeu kinachokosekana. Kinakili kutoka `deps/moja_ui/priv/registry/theme/moja_ui.css`.

## Fanya masasisho yawe rahisi

- **Fanya commit kabla ya kusasisha.** Hapo `git diff` inaonyesha hasa kilichoingia.
- **Badilisha kidogo iwezekanavyo ndani ya nakala.** Rangi tofauti ni ya mandhari, kitufe kipana ni cha `class`. Hariri faili pale HTML lazima ibadilike.
- **Zungushia badala ya kuhariri** unapohitaji kitu cha ziada. `price_button` ndani ya moduli yako, inayochorwa kwa `<.button>`, haigongani kamwe.
- **Weka `moja_ui.json` kwenye Git.** Ndivyo kisakinishi kinavyojua ulichohariri.
