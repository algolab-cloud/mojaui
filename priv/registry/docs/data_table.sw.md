Jedwali linalopanga, kuchagua na kugawa safu zake kwa kurasa, na linalokuwa kadi kwenye skrini nyembamba.

Seva inamiliki mpangilio, ukurasa na uchaguzi katika `MojaUI.TableQuery` moja; vichwa, visanduku na vitufe vya kurasa vinatuma matukio ambayo inayajibu. Hayo hayahitaji JavaScript; kuandika kwenye seli, kuburuta safu au safu wima, kitufe cha "Mwonekano wa jedwali" na kupakia ukisogeza vinaleta hook moja ya jedwali lenyewe:

```heex
<.data_table id="invoices" label="Invoices" rows={@invoices} query={@query}
  on_sort="sort" on_page="page" on_select="select">
  <:col :let={i} label="Invoice" sort_key="number">{i.number}</:col>
  <:col :let={i} label="Amount" sort_key="amount" align="end">{i.amount}</:col>
  <:bulk><.button size="sm" phx-click="archive">Archive</.button></:bulk>
  <:empty title="No invoices yet" />
</.data_table>
```

```elixir
def handle_event("sort", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.sort(&1, params))}

def handle_event("page", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.paginate(&1, params))}

def handle_event("select", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.select(&1, params))}

# `keep` kwanza, kila mara: angalia "Uchaguzi"
def handle_event("archive", _params, socket) do
  %{query: query, invoices: invoices} = socket.assigns
  query = MojaUI.TableQuery.keep(query, Enum.map(invoices, & &1.id))
  archive(MojaUI.TableQuery.selected(query))
  …
end
```

**Safu.** Toa safu zote kwenye orodha na jedwali litazipanga na kuzigawa kwa kurasa. Kwa orodha ndefu toa ukurasa mmoja uliokwisha kupangwa, pamoja na `total`: angalia `MojaUI.TableQuery.page_info/2`. Bila `query` jedwali ni la kawaida: safu kama zilivyo, bila kupanga, kuchagua wala vitufe vya kurasa.

Sifa za ziada za safu, kama safu iliyofunguliwa au hali, zinatoka kwa `row_attrs`, function inayopokea safu na kurudisha map: `&%{"data-open": &1.open}`. `class` ndani yake inaunganishwa. `row_id` inatoa id ya DOM ya safu; kawaida inatengenezwa kutoka kwa ufunguo wake.

**Kufungua safu.** Ukitoa `row_link`, function kutoka safu hadi njia, seli ya kichwa inapata kiungo. Ukitoa `row_click`, function kutoka safu hadi `%JS{}`, inapata kitufe. Vyote ni vidhibiti halisi: `Tab` inavifikia na `Enter` inaviendesha, hata kwenye mpangilio wa kadi. Kubofya seli nyingine ya safu kunafanya vivyo hivyo, mara moja. Safu ambayo function inarudisha `nil` haifunguki. Toa kimoja kati ya hivyo viwili, si vyote.

Safu wima ya kichwa iwe maandishi tu: kidhibiti ndani yake kingekaa ndani ya kiungo. Weka vidhibiti vya safu kwenye `:action`, ambako kubofya hakufungui safu kamwe. Kwenye safu wima nyingine, kidhibiti kisicho na `phx-click` yake hufungua safu pia, na kuchagua maandishi kwa kipanya hufanya hivyo pia.

**Safu kutoka kwenye stream.** `rows` inaweza kuwa stream ya LiveView (`phx-update="stream"`), kwa orodha inayoongezwa na kuondolewa safu moja moja. Jedwali haliwezi kusoma stream, kwa hiyo kinachohitaji safu zote hakifanyi kazi nayo, na hivi vinatoa `ArgumentError`: `on_select` (uchaguzi) na `row_id` (id ya safu ni ya stream); na `query` bila `total`, kwa sababu jedwali lingehitaji kupanga na kugawa safu. Ukitoa `total`, wewe unapanga, unagawa na kuweka stream upya, na vichwa na vitufe vya kurasa vinatuma matukio tu. Hali ya tupu bado inaonekana: safu yake imefichwa na CSS kukiwa na safu yoyote. `loading` na `error` zinaficha safu za stream. Safu ya stream inachorwa inapowekwa, kwa hiyo `row_attrs`, `row_click` na `row_link` haziyaoni mabadiliko ya baadaye ya assigns zako: weka safu tena kwa `stream_insert/3`.

**Mpangilio na ukurasa kwenye URL.** Ukitumia `patch`, yaani function inayopokea query na kurudisha njia, vichwa na vitufe vya kurasa vinakuwa viungo, na `on_sort` na `on_page` hazitumiki.

**Uchaguzi.** `on_select` inaongeza kisanduku kwa kila safu na kimoja kwenye kichwa kwa safu za ukurasa huo. Uchaguzi unabaki ukihama ukurasa. Safu zikiwa zimechaguliwa, upau wenye idadi, vitendo vya `:bulk` na "Ondoa uchaguzi" unakaa chini ya jedwali. Safu iliyochaguliwa ina `data-state="selected"`, na kisanduku chake ndicho kinachomwambia msomaji wa skrini; safu haina `aria-selected`, ambayo ni ya grid.

Uchaguzi unaweza kushika safu ambayo haipo tena, iliyofutwa au kuchujwa. Safu zote zikiwa kwenye `rows`, upau unaziacha nje, lakini `selected/1` kwenye kidhibiti chako cha tukio haiziachi: bila `MojaUI.TableQuery.keep/2` upau unasema safu 1 na kitendo kinachukua 2. Ukitumia `total` jedwali linaona ukurasa mmoja tu, kwa hiyo upau nao unazihesabu. Hapo ita `keep/2` kila safu zinapopakiwa, ukiipa funguo zilizochaguliwa ambazo bado zimo kwenye orodha: angalia "Rows that are gone" katika `MojaUI.TableQuery`.

Upau huondoka pamoja na uchaguzi, na fokasi pia. Kitendo kinachoondoa uchaguzi kihamishe fokasi, kwa mfano kwenye kisanduku cha kichwa: `JS.push("archive") |> JS.focus(to: "#invoices-select-all")`.

**Maelezo chini ya safu.** `:detail` inaongeza kitufe kwenye kila safu kinachofungua mstari chini yake, kwa yale yasiyotosha kwenye safu wima. Seva inashika kilicho wazi kwenye query ileile, kwa `on_expand`:

```elixir
def handle_event("expand", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.expand(&1, params))}
```

Maelezo yaliyo wazi tu ndiyo yanachorwa. Safu ya stream haiwezi kuwa nayo.

**Makundi.** `group_by` inaweka safu chini ya safu ya kila kundi, pamoja na idadi yake, na `subtotal` kwenye safu wima inaipa safu hiyo seli, kutoka safu za kundi:

```heex
<.data_table … group_by={:region} on_group="group">
  <:group :let={g}>{region_name(g.key)}</:group>
  <:col :let={s} label="Income" subtotal={&sum_of_income/1}>{s.income}</:col>
</.data_table>
```

Jibu `on_group` kwa `MojaUI.TableQuery.toggle_group/2`. Kundi lililofungwa linabaki na safu yake, idadi na jumla. Makundi yanafuata mpangilio yanavyoonekana kwanza kwenye `rows`; kupanga kunapanga safu ndani ya kila kundi. Ukurasa unahesabu safu, zilizo wazi au la, na kundi linaloendelea lina safu yake tena kwenye ukurasa unaofuata. Kisanduku cha kundi kinachagua safu zake zote, hata za ukurasa mwingine. Kwa `group_sticky` na `scroll_class` safu yake inabaki chini ya kichwa. Ukitumia `total` jedwali linaona ukurasa mmoja tu: toa `group_count`, na `subtotal` inayopokea ufunguo wa kundi kama hoja ya pili.

**Safu chini ya safu.** `children` inataja safu zilizo chini ya safu, kwa kina chochote, kwenye safu wima zilezile. `rows` hapo ni zile za juu, na ukurasa unahesabu hizo. Jibu `on_branch` kwa `MojaUI.TableQuery.toggle_branch/2`. Kitufe cha kichwa cha kwanza kinafungua au kinafunga matawi yote. Kupanga kunapanga kila ngazi peke yake. Kichujio kinaangalia safu za juu tu. Ukiwa na `on_select`, safu yenye safu chini yake inazichagua zote, na inakuwa nusu pale baadhi tu zimechaguliwa. Uchaguzi unashika safu za mwisho wa matawi tu.

**Safu zilizobandikwa.** `row_pinned`, function kutoka safu hadi `"top"` au `"bottom"`, inaweka safu juu au chini ya nyingine kwenye kila ukurasa; kwa `scroll_class` zinabaki zikionekana. Kwa chaguo la mtu mwenyewe weka kitufe kwenye `:action` na ukijibu kwa `MojaUI.TableQuery.pin/2`. Vitufe vya kurasa vinahesabu nyingine, na vinasema ngapi zimebandikwa.

**Mtu achague kuona nini.** `on_view` inaongeza kitufe cha "Mwonekano wa jedwali" mwishoni mwa `:toolbar`: safu wima zipi zionekane na kwa mpangilio gani, urefu wa safu, mistari na milia. Safu wima inahitaji `key` (au `sort_key`), na `always` inazuia isifichwe. Jibu kwa `MojaUI.TableQuery.view/2`. Kilichochaguliwa kinatangulia sifa za jedwali, na kimo ndani ya `MojaUI.TableQuery.to_params/1`: jibu kwa `push_patch/2` ili kiwe kwenye anwani. Kwa `resizable` ukingo wa kichwa unaburutwa, na unapokea vitufe vya mishale. `Enter` au kubofya mara mbili kunaifanya safu wima itoshee yaliyomo. Upana unabaki baada ya patch, na kwa `on_view` seva inautunza.

**Vichujio.** `on_filter` inaongeza safu ya sehemu za kuandika chini ya vichwa, kwa kila safu wima yenye `filter`: `"text"`, au orodha ya chaguo. Jibu kwa `MojaUI.TableQuery.filter/2`. Jedwali linachuja safu lililopewa; ukitumia `total` soma `query.filters` kwenye swali la hifadhidata yako. `:filters` ni nafasi juu ya jedwali kwa vichujio vya aina nyingine. Kwenye kitendo cha `:bulk`, kata uchaguzi kwa `MojaUI.TableQuery.matching/3` kabla ya `MojaUI.TableQuery.keep/2`.

**Kuandika kwenye seli.** Safu wima yenye `editable` na `key` inageuza seli zake kuwa sehemu za kuandika: `"text"`, `"number"`, `"select"` yenye `options`, au `"switch"`. Seva hukagua kila thamani na kuishika kama rasimu, au kuikataa kwa ujumbe; maandishi yaliyokataliwa yanabaki.

```heex
<.data_table … on_edit="edit" on_save="save" on_discard="discard">
  <:col :let={g} label="In stock" key="stock" editable="number">{g.stock}</:col>
</.data_table>
```

`MojaUI.TableQuery.edit/3` inajibu `on_edit`, na inaonyesha jinsi ya kuhifadhi. Safu zinapangwa kwa kilichohifadhiwa, kwa hiyo safu hairuki wakati unaandika. Kitu kikiwa hakijahifadhiwa safu ina mstari mwanzoni mwake, na kwa `on_save` upau unatoa "Hifadhi" na "Acha mabadiliko". "Hifadhi" inasubiri hadi pasiwe na thamani iliyokataliwa. Safu ya stream haiwezi kuhaririwa.

**Safu zaidi ukisogeza.** `more="ready"` inaweka kitufe cha "Pakia zaidi" baada ya safu ya mwisho, kinachojibonyeza kinapoonekana, ndani ya `scroll_class` na kwenye ukurasa. Bila JavaScript bado ni kitufe. Weka `more` kuwa `"loading"` wakati unasubiri, `"end"` pasipo na zaidi na `"error"` ikishindikana; msomaji wa skrini anasikia kila moja.

**Orodha ndefu.** `on_window` ni kwa safu elfu kumi na zaidi, ndani ya `scroll_class`: ukurasa una safu zilizo karibu na zinazoonekana tu, na jedwali linaomba nyingine mtu anaposogeza. Query inashika ni zipi, na nafasi tupu juu na chini yake inafanya upau wa kusogeza uwe wa kweli:

```elixir
TableQuery.new(window: 40)

def handle_event("window", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.window(&1, params))}
```

```heex
<.data_table … query={@query} on_window="window" scroll_class="h-96">
```

Ukiweka safu zote kwenye `rows` jedwali linazipanga, linazichuja na kuzikata. Kwa orodha ya hifadhidata toa safu za dirisha na `total`, kwa `offset` na `page_size` ya `MojaUI.TableQuery.page_info/2`, kama kwa ukurasa. Mistari ya kijivu inasimama mahali ambapo safu bado hazijafika, na hakuna kinachoruka zinapofika. Safu yenye fokasi ikisogezwa mbali, fokasi inakaa kwenye kisanduku cha kusogeza na kurudi safu inaporudi. Msomaji wa skrini anasikia namba ya kila safu na idadi ya zote.

Kila safu iwe ya mstari mmoja, ili zote ziwe na urefu mmoja; jedwali linaupima. Upana wa safu wima ni ule wa safu za kwanza: toa `width` kwa ile yenye maandishi marefu baadaye. Kisanduku cha kichwa kinachagua orodha nzima, kwa hiyo jibu `on_select` kwa `MojaUI.TableQuery.select/3`. Makundi, `children` na `:detail` haviendi na dirisha, na kivinjari hakichori zaidi ya safu 400,000 hivi kwa njia hii.

**Mpangilio mwingine.** `on_order` inaongeza kishikio kwa kila safu. Mtu anaiburuta, au anabonyeza `Space` na kutumia vitufe vya mishale, na kuiachia kunatuma tukio mara moja:

```elixir
def handle_event("order", params, socket),
  do: {:noreply, update(socket, :tasks, &MojaUI.TableQuery.reorder(&1, params))}
```

Toa safu kwa mpangilio huo. Safu inabaki ilipoachwa hadi seva ijibu, na inarudi jibu likiwa bado na mpangilio wa zamani; kwa hiyo kukataa ni kutofanya kitu. `MojaUI.TableQuery.reorder/3` inaeleza kinachotumwa. Safu inahama kati ya safu za kando yake: chini ya mzazi yuleyule kwa `children`, katika kundi lilelile kwa `group_by`, kwenye ukurasa uleule. Safu wima ikiwa imepangwa, safu hazina mpangilio wake na vishikio havionekani; kwa `TableQuery.new(unsort: true)` kubonyeza kichwa mara ya tatu kunaondoa mpangilio huo.

`columns_movable` inaongeza kishikio kwa kila kichwa. Inatuma `on_view`, kama kitufe cha "Mwonekano wa jedwali", kwa hiyo vyote vina mpangilio mmoja na jibu moja. Safu wima yenye `pinned` inabaki ya kwanza.

**Mwonekano.** `variant="frame"` inaweka safu juu ya paneli iliyoinuka ndani ya sinia tulivu, `:toolbar` ikiwa juu na vitufe vya kurasa chini. `size="sm"` inafupisha safu, `striped` inatia kivuli kila safu ya pili, na `lines` inachora mistari kati ya seli pia (`cells`) au haichori kabisa (`none`).

Kwa `scroll_class="max-h-96"` safu husogea chini ya kichwa kinachobaki. Safu wima yenye `pinned` hubaki ikionekana nyingine zikisogea kando. `foot` kwenye safu wima ni seli yake katika safu ya mwisho, kwa jumla; ikokotoe kutoka safu zote na si ukurasa tu.

**Hali nne.** Jedwali linaonyesha safu zake, `loading`, `error` au, bila safu, `:empty`, zikichorwa na `list_state`. Vitufe vya kurasa na upau hufichwa katika hali tatu za mwisho.

**Skrini nyembamba.** Chini ya 640 px kila safu ni kadi: safu wima ya kwanza ni kichwa chake (au ile yenye `mobile="title"`), nyingine kila moja ni mstari wenye jina lake, na `mobile="hidden"` inaondoa safu wima. Vitufe vya kupanga na kisanduku cha "chagua zote" vinabaki juu ya kadi.

## Sifa

- `id`: id ya jedwali. Inahitajika; id za sehemu zinatokana nayo.
- `label`: jina la jedwali kwa teknolojia saidizi.
- `rows`: orodha ya safu zote, au ya ukurasa mmoja pamoja na `total`; au stream.
- `query`: mpangilio, ukurasa na uchaguzi, kutoka `MojaUI.TableQuery.new/1`. Bila hiyo jedwali ni la kawaida.
- `total`: idadi ya safu zote, pale `rows` ni ukurasa mmoja tu uliokwisha kupangwa. Uchaguzi hapo unahitaji `MojaUI.TableQuery.keep/2`.
- `row_key`: function inayotoa ufunguo wa kipekee wa safu. Kawaida ni `id` ya safu.
- `row_id`: function inayotoa id ya DOM ya safu. Kawaida inatengenezwa kutoka kwa ufunguo wake.
- `row_attrs`: function inayotoa map ya sifa za `<tr>` ya safu. `class` inaunganishwa.
- `row_click`: function inayotoa `%JS{}`. Seli ya kichwa ina kitufe kinachoiendesha, na kubofya seli nyingine pia. `nil` kwa safu isiyofunguka.
- `row_link`: function inayotoa njia. Seli ya kichwa ina kiungo kinachoenda huko, na kubofya seli nyingine pia. `nil` kwa safu isiyofunguka.
- `patch`: function inayotoa njia kutoka kwa query. Vichwa na vitufe vya kurasa vinakuwa viungo.
- `on_sort`: jina la tukio au `%JS{}`. Inatuma `key`.
- `on_page`: jina la tukio au `%JS{}`. Inatuma `page`.
- `on_select`: jina la tukio au `%JS{}`. Inatuma `id`, `ids` au `none`. Inaongeza visanduku.
- `on_expand`: jina la tukio au `%JS{}` ya kitufe kinachofungua `:detail` ya safu. Inatuma `id`.
- `group_by`: ufunguo au function kutoka safu hadi kundi lake.
- `on_group`: jina la tukio au `%JS{}` ya kitufe kinachofungua na kufunga kundi. Inatuma `group` au `all`.
- `group_count`: function kutoka ufunguo wa kundi hadi idadi ya safu zake, kwa jedwali lenye `total`.
- `group_sticky`: pamoja na `scroll_class`, safu ya kundi inabaki ikionekana safu zake zikisogea.
- `children`: ufunguo au function kutoka safu hadi safu zilizo chini yake.
- `on_branch`: jina la tukio au `%JS{}` ya kitufe kinachofungua na kufunga safu zilizo chini ya safu. Inatuma `id` au `all`. Bila hiyo zinaonekana daima.
- `guides`: inachora mstari kwenye kila tawi lililo wazi.
- `row_pinned`: function kutoka safu hadi `"top"`, `"bottom"` au `nil`. Kawaida ni zilizobandikwa kwenye `query`.
- `on_view`: jina la tukio au `%JS{}`. Inaongeza kitufe cha "Mwonekano wa jedwali".
- `on_filter`: jina la tukio au `%JS{}` ya safu ya vichujio chini ya vichwa. Inatuma `filter`.
- `on_edit`: jina la tukio au `%JS{}` ya safu wima zenye `editable`. Inatuma `id`, `column`, `value` na `was`.
- `on_save`: jina la tukio au `%JS{}` ya "Hifadhi" kwenye upau unaoonekana thamani ikiwa haijahifadhiwa.
- `on_discard`: jina la tukio au `%JS{}` ya "Acha mabadiliko" kwenye upau huo.
- `resizable`: upana wa safu wima unabadilika kwa kuburuta ukingo wa kichwa chake, au kwa vitufe vya mishale.
- `on_window`: jina la tukio au `%JS{}` kwa orodha ndefu: safu zilizo karibu na zinazoonekana tu zimo kwenye ukurasa. Inatuma `first` na `count`. Inahitaji `scroll_class` na `query` yenye `:window`.
- `on_order`: jina la tukio au `%JS{}`. Inaongeza kishikio kwa kila safu, kuiweka mahali pengine. Inatuma `item`, `index`, `parent`, `before` na `after`. Jibu kwa `MojaUI.TableQuery.reorder/3`.
- `columns_movable`: inaongeza kishikio kwa kila kichwa, kuiweka safu wima mahali pengine. Inahitaji `on_view`.
- `more`: safu baada ya ya mwisho: `ready`, `loading`, `end` au `error`.
- `on_more`: jina la tukio au `%JS{}` inayoleta safu zaidi.
- `variant`: `default` au `frame`: safu juu ya paneli iliyoinuka ndani ya sinia tulivu.
- `size`: `sm` ina safu fupi.
- `striped`: inatia kivuli kila safu ya pili.
- `lines`: mistari kati ya safu (`rows`), pia kati ya safu wima (`cells`), au bila (`none`).
- `scroll_class`: urefu, kama `max-h-96`: safu husogea ndani yake chini ya kichwa kinachobaki.
- `loading`: inaonyesha safu za muda.
- `error`: ujumbe unaoonyeshwa mahali pa safu, au `true` kwa ujumbe wa kawaida uliotafsiriwa.
- `on_retry`: jina la tukio au `%JS{}` ya kitufe cha "Jaribu tena" cha `error`.
- `target`: `phx-target` ya matukio yote ya jedwali.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.
- `col`: safu wima. `:let` inatoa safu. Sifa zake: `label`, `key`, `sort_key`, `field`, `align`, `mobile`, `foot`, `pinned`, `always`, `subtotal`, `filter`, `editable`, `options`, `width` na `class`.
- `group`: kichwa cha kundi. `:let` inatoa `%{key:, count:, rows:}`.
- `filters`: nafasi kati ya `toolbar` na jedwali kwa vichujio vyako mwenyewe.
- `toolbar`: kilicho juu ya jedwali: kichwa, utafutaji, kitufe.
- `detail`: mstari unaofunguka chini ya safu. `:let` inatoa safu. Inahitaji `on_expand`.
- `action`: vidhibiti vya safu, katika safu wima ya mwisho. `:let` inatoa safu.
- `bulk`: vitendo kwa safu zilizochaguliwa. `:let` inatoa funguo zake.
- `empty`: cha kuonyesha bila safu: `title`, `description`, `icon`, na kitendo ndani yake.

## Kibodi

Mtindo: Table

| Kitufe | Kitendo |
|---|---|
| `Tab` | Huhama kati ya vitufe vya kupanga, visanduku, vitufe vya maelezo, kiungo au kitufe cha seli ya kichwa, vidhibiti vya ndani ya seli na vitufe vya kurasa. Kwenye seli unayoandika, huweka thamani na kufungua inayofuata |
| `Enter` | Kwenye kiungo au kitufe cha seli ya kichwa, hufungua safu |
| `Enter`, `Space` | Kwenye kitufe cha kupanga, hupanga kwa safu wima hiyo, kisha hubadilisha mwelekeo |
| `Enter`, `Space` | Kwenye kitufe cha maelezo, hufungua au hufunga mstari chini ya safu |
| `Space` | Kwenye kisanduku, huchagua safu au safu zote za ukurasa |
| `Enter`, `Space` | Kwenye kitufe cha kundi au cha safu yenye safu chini yake, huzifungua au huzifunga |
| `Enter`, `F2` | Kwenye seli inayoweza kubadilishwa, huifungua kwa kuandika |
| `Enter` | Unapoandika kwenye seli, huweka thamani na kuifunga |
| `Escape` | Unapoandika kwenye seli, huacha badiliko; kwenye "Mwonekano wa jedwali", huifunga |
| `ArrowLeft`, `ArrowRight` | Kwenye ukingo wa kichwa, hupunguza au huongeza upana wa safu wima; kwa `Shift` hatua kubwa zaidi |
| `Home` | Kwenye ukingo wa kichwa, hufanya safu wima iwe nyembamba kabisa |
| `Space`, `Enter` | Kwenye kishikio, huchukua safu au safu wima; tena, huiweka chini |
| `ArrowUp`, `ArrowDown` | Huhamisha safu iliyoshikwa juu au chini |
| `ArrowLeft`, `ArrowRight` | Huhamisha safu wima iliyoshikwa kando |
| `Home`, `End` | Huhamisha kilichoshikwa hadi nafasi ya kwanza au ya mwisho |
| `Escape`, `Tab` | Hurudisha kilichoshikwa mahali pake |
