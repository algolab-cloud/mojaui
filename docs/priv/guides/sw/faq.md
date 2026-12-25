# Maswali na majibu

## Je, iko tayari kutumika?

Bado. Hakuna kilichochapishwa kwenye Hex, na majina yanaweza kubadilika kabla ya toleo la kwanza. Vijenzi vimepimwa, lakini jiandae kwa mabadiliko.

## Inagharimu kiasi gani?

Hakuna. Leseni ni MIT, kwa maktaba na kwa nakala zilizo ndani ya programu yako. UI SDK na aikoni za Lucide zina leseni zake zilizo wazi, zilizoorodheshwa ndani ya `THIRD_PARTY_NOTICES.md` kwenye kifurushi.

## Je, imetengenezwa na watu wa shadcn/ui?

Hapana. Inafuata mwonekano na majina ya shadcn/ui, na imeandikwa kwa LiveView. Miradi hii miwili haina uhusiano.

## Nahitaji Node?

Hapana. esbuild na Tailwind za Phoenix zinatosha. Maktaba ya chati ya hiari pekee ndiyo inatoka npm.

## Naweza kuitumia pamoja na daisyUI au CoreComponents?

Ndiyo. Zote zinaweza kukaa kwenye ukurasa mmoja na MojaUI, jambo linalosaidia unapohamisha programu skrini moja baada ya nyingine. [Usakinishaji](/docs/installation) unaonyesha jinsi ya kugawana majina.

## Naweza kuitumia bila LiveView?

Ndiyo, kwa kurasa zinazotengenezwa na controller ya Phoenix. Vijenzi vinafanya kazi katika template yoyote ya HEEx, na menyu na dialog zinafunguka huko pia. Kinachohitaji LiveView ni kila kinachozungumza na seva ukurasa ukiwa umebaki: `on_change`, kupanga jedwali, toast kutoka kwenye seva.

## Naruhusiwa kuhariri faili?

Ndiyo, ndilo wazo lenyewe. Kisakinishi kinaona mabadiliko yako na hakiandiki juu yake kamwe bila `--force`. Angalia [Kusasisha](/docs/updating).

## Naondoaje kijenzi?

Futa faili yake, `import` yake ndani ya `ui.ex` na kipengee chake ndani ya `moja_ui.json`. Kama ilikuwa wijeti, futa mstari wake ndani ya `assets/js/moja_ui.js` pia. `mix moja_ui.doctor` inakuambia kitu kikiendelea kuielekeza.

## Ujenzi unasema haukuweza kupata "moja_ui/dialog"

esbuild inatafuta vifurushi ndani ya `deps/`. Kwa kitegemezi cha njia (path), tengeneza kiungo: `ln -s ../../moja_ui deps/moja_ui`. Kwa kitegemezi kutoka Hex au Git, endesha `mix deps.get`.

## Ukurasa unatoa kosa "the table identifier does not refer to an existing ETS table"

Kama mistari inayofuata inataja `TwMerge`, basi `TwMerge.Cache` haiendeshwi. Mahali pake ni kwanza ndani ya `children` ya `application.ex` yako. `init` inaiweka hapo, na inachapisha mstari iliposhindwa.

## Menyu inafunguka, lakini seva haisikii chochote

Kagua kuwa `app.js` inaishia na `window.liveSocket = liveSocket`, na kuwa kijenzi kina `on_change`, `on_select` au `on_open_change`.

## Chaguo za select yangu hazibadiliki

Zinabadilika ukizipitisha kama `options`. Chaguo zilizoandikwa kama `select_item` ndani ya template zinachorwa mara moja. Ipe select `id` nyingine zinapobadilika.

## Fomu haitumi select yangu

Select inahitaji `name`, au `field`. Kama hakuna kilichochaguliwa, haitumi chochote, kama radio group. Ndani ya test, tumia `MojaUI.Test.change_value/4`, kwa sababu `form/3` haiioni.

## Kuna aikoni zipi?

`<.icon name="chevron-down" />` inachora aikoni za Lucide zinazotumiwa na vijenzi. Jina linaloanza na `hero-` linakwenda kwenye Heroicons za programu yako ya Phoenix. Kwa nyingine yoyote, ongeza mistari yake kwenye nakala yako ya `icon.ex`.

## Naweza kubadilisha lugha ya kijenzi kimoja?

Maandishi mengi yana sifa yake, kama `close_label` ya `dialog_content`. Kwa yote kwa mara moja, angalia [Lugha](/docs/languages).
