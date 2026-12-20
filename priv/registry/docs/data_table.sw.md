Jedwali linalopanga, kuchagua na kugawa safu zake kwa kurasa, na linalokuwa kadi kwenye skrini nyembamba.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Seva inamiliki mpangilio, ukurasa na uchaguzi katika `MojaUI.TableQuery` moja; vichwa, visanduku na vitufe vya kurasa vinatuma matukio ambayo inayajibu:

```heex
<.data_table id="invoices" label="Invoices" rows={@invoices} query={@query}
  on_sort="sort" on_page="page" on_select="select">
  <:col :let={i} label="Invoice" sort_key="number">{i.number}</:col>
  <:col :let={i} label="Amount" sort_key="amount" align="end">{i.amount}</:col>
  <:bulk :let={ids}>
    <.button size="sm" phx-click="archive" phx-value-count={length(ids)}>Archive</.button>
  </:bulk>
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
```

**Safu.** `rows` ni orodha, si stream. Toa safu zote na jedwali litazipanga na kuzigawa kwa kurasa. Kwa orodha ndefu toa ukurasa mmoja uliokwisha kupangwa, pamoja na `total`: angalia `MojaUI.TableQuery.page_info/2`.

**Mpangilio na ukurasa kwenye URL.** Ukitumia `patch`, yaani function inayopokea query na kurudisha njia, vichwa na vitufe vya kurasa vinakuwa viungo, na `on_sort` na `on_page` hazitumiki.

**Uchaguzi.** `on_select` inaongeza kisanduku kwa kila safu na kimoja kwenye kichwa kwa safu za ukurasa huo. Uchaguzi unabaki ukihama ukurasa. Safu zikiwa zimechaguliwa, upau wenye idadi, vitendo vya `:bulk` na "Ondoa uchaguzi" unakaa chini ya jedwali. Safu iliyochaguliwa ina `data-state="selected"`, na kisanduku chake ndicho kinachomwambia msomaji wa skrini; safu haina `aria-selected`, ambayo ni ya grid.

Upau huondoka pamoja na uchaguzi, na fokasi pia. Kitendo kinachoondoa uchaguzi kihamishe fokasi, kwa mfano kwenye kisanduku cha kichwa: `JS.push("archive") |> JS.focus(to: "#invoices-select-all")`.

**Hali nne.** Jedwali linaonyesha safu zake, `loading`, `error` au, bila safu, `:empty`, zikichorwa na `list_state`. Vitufe vya kurasa na upau hufichwa katika hali tatu za mwisho.

**Skrini nyembamba.** Chini ya 640 px kila safu ni kadi: safu wima ya kwanza ni kichwa chake (au ile yenye `mobile="title"`), nyingine kila moja ni mstari wenye jina lake, na `mobile="hidden"` inaondoa safu wima. Vitufe vya kupanga na kisanduku cha "chagua zote" vinabaki juu ya kadi.

## Sifa

- `id`: id ya jedwali. Inahitajika; id za sehemu zinatokana nayo.
- `label`: jina la jedwali kwa teknolojia saidizi.
- `rows`: safu zote, au ukurasa mmoja pamoja na `total`.
- `query`: mpangilio, ukurasa na uchaguzi, kutoka `MojaUI.TableQuery.new/1`.
- `total`: idadi ya safu zote, pale `rows` ni ukurasa mmoja tu uliokwisha kupangwa.
- `row_key`: function inayotoa ufunguo wa kipekee wa safu. Kawaida ni `id` ya safu.
- `row_click`: function inayotoa `%JS{}` ya kubofya seli za safu. Ni ya kipanya tu: wape wanaotumia kibodi kiungo ndani ya seli.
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
| `Tab` | Huhama kati ya vitufe vya kupanga, visanduku, vidhibiti vya ndani ya seli na vitufe vya kurasa |
| `Enter`, `Space` | Kwenye kitufe cha kupanga, hupanga kwa safu wima hiyo, kisha hubadilisha mwelekeo |
| `Space` | Kwenye kisanduku, huchagua safu au safu zote za ukurasa |
