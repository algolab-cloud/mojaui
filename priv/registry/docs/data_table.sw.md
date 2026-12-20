Jedwali linalopanga, kuchagua na kugawa safu zake kwa kurasa, na linalokuwa kadi kwenye skrini nyembamba.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Seva inamiliki mpangilio, ukurasa na uchaguzi katika `MojaUI.TableQuery` moja; vichwa, visanduku na vitufe vya kurasa vinatuma matukio ambayo inayajibu:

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
- `loading`: inaonyesha safu za muda.
- `error`: ujumbe unaoonyeshwa mahali pa safu, au `true` kwa ujumbe wa kawaida uliotafsiriwa.
- `on_retry`: jina la tukio au `%JS{}` ya kitufe cha "Jaribu tena" cha `error`.
- `target`: `phx-target` ya matukio yote ya jedwali.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.
- `col`: safu wima. `:let` inatoa safu. Sifa zake: `label`, `sort_key`, `field`, `align`, `mobile` na `class`.
- `action`: vidhibiti vya safu, katika safu wima ya mwisho. `:let` inatoa safu.
- `bulk`: vitendo kwa safu zilizochaguliwa. `:let` inatoa funguo zake.
- `empty`: cha kuonyesha bila safu: `title`, `description`, `icon`, na kitendo ndani yake.

## Kibodi

Mtindo: Table

| Kitufe | Kitendo |
|---|---|
| `Tab` | Huhama kati ya vitufe vya kupanga, visanduku, kiungo au kitufe cha seli ya kichwa, vidhibiti vya ndani ya seli na vitufe vya kurasa |
| `Enter` | Kwenye kiungo au kitufe cha seli ya kichwa, hufungua safu |
| `Enter`, `Space` | Kwenye kitufe cha kupanga, hupanga kwa safu wima hiyo, kisha hubadilisha mwelekeo |
| `Space` | Kwenye kisanduku, huchagua safu au safu zote za ukurasa |
