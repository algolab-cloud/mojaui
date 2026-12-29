Gridi ya seli za kuandika, kunakili, kubandika, kujaza na kutendua, kama kwenye lahajedwali.

Seva inamiliki kila thamani. Seli zinachorwa kutoka safu zako na kutoka rasimu zilizo kwenye `MojaUI.TableQuery`; hook ndogo inasogea kati ya seli, inachagua eneo na kutuma tukio moja lenye seli zote ambazo mtu amebadilisha:

```heex
<.spreadsheet id="stock" label="Stock" rows={@goods} query={@query}
  on_edit="edit" on_undo="undo" on_save="save" on_discard="discard">
  <:col label="Item" key="name" kind="text" width={200} />
  <:col label="In stock" key="stock" kind="number" />
  <:col :let={g} label="Status">{status(g)}</:col>
</.spreadsheet>
```

```elixir
def handle_event("edit", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.edit(&1, params, fn id, column, text -> check(id, column, text) end))}

def handle_event("undo", params, socket),
  do: {:noreply, update(socket, :query, &MojaUI.TableQuery.undo(&1, params, fn id, column, text -> check(id, column, text) end))}
```

Ni gridi, kwa hiyo ni kituo kimoja cha `Tab`: vitufe vya mishale vinasogea ndani yake. Kwa jedwali linalosomwa kwanza na kubadilishwa mara chache, tumia `data_table` yenye `editable`.

## Seli

Safu wima yenye `kind` inaweza kubadilishwa: `text`, `number`, `select` yenye `options`, au `switch`. Bila hiyo inasomwa tu, na kubandika kunaipita. Ukaguzi unaoipa `MojaUI.TableQuery.edit/3` unaweza kukataa seli mojamoja za ulichobandika: kila moja inabaki na maandishi yake, inawekwa alama, na ujumbe wake unasimama chini ya gridi. `:col` inaweza kuchora seli yenyewe; bila maudhui inaonyesha thamani.

## Nakili na bandika

Eneo linanakiliwa kama maandishi yenye tab, ambayo kila lahajedwali linasoma, na linabandikwa kutoka humo. Thamani moja iliyonakiliwa inajaza eneo lote. Kisichoenea kwenye gridi kinaachwa, na msomaji wa skrini anasikia seli ngapi zimebandikwa. Thamani zinanakiliwa jinsi zilivyohifadhiwa, si jinsi `:col` inavyozichora.

## Kutendua

`Undo` inarudi hatua moja, seli iliyoandikwa au ulichobandika chote, na inauliza ukaguzi uleule tena. Hatua ziko kwenye query. Kuhifadhi hakuziondoi.

## Kugusa

Mguso mmoja unachagua seli na wa pili unaifungua. Eneo, kunakili na kujaza vinahitaji kibodi: kuburuta kwa kidole kunasogeza gridi.

## Sifa

- `label`: jina la gridi kwa teknolojia saidizi.
- `rows`: safu, kwa mpangilio zinavyoonekana.
- `query`: `MojaUI.TableQuery` inayoshika ambacho hakijahifadhiwa.
- `row_key`: function inayotoa ufunguo wa kipekee wa safu. Kawaida ni `id` ya safu.
- `on_edit`: jina la tukio au `%JS{}`. Inatuma `cells`, orodha.
- `on_undo`: jina la tukio au `%JS{}`. Inatuma `way`: `undo` au `redo`.
- `on_save`: jina la tukio au `%JS{}` ya "Hifadhi".
- `on_discard`: jina la tukio au `%JS{}` ya "Acha mabadiliko".
- `target`: `phx-target` ya kila tukio.
- `scroll_class`: urefu wa kisanduku ambamo safu zinasogea, chini ya kichwa kinachobaki.
- `class`: madarasa ya ziada. Yanaunganishwa, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.
- `col`: safu wima. `:let` inatoa safu pamoja na kilichoandikwa ndani yake.

## Kibodi

Mtindo: Grid

| Kitufe | Kitendo |
|---|---|
| `Tab` | Huingia kwenye gridi na kutoka. Unapoandika, huweka thamani na kwenda seli inayofuata |
| `ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight` | Huenda seli inayofuata; kwa `Shift` hupanua eneo; kwa `Control` huenda ukingoni |
| `Home`, `End` | Huenda seli ya kwanza au ya mwisho ya safu; kwa `Control` ya gridi |
| `PageUp`, `PageDown` | Husogea safu kumi |
| `Enter`, `F2` | Hufungua seli kwa kuandika. Unapoandika, `Enter` huweka thamani na kushuka |
| Herufi au tarakimu | Huanza kuandika mahali pa thamani |
| `Escape` | Huacha kinachoandikwa, au eneo |
| `Space` | Hubadilisha swichi |
| `Delete`, `Backspace` | Hufuta thamani za eneo |
| `Control+A` | Huchagua kila seli |
| `Control+C`, `Control+X`, `Control+V` | Hunakili, hukata na kubandika eneo |
| `Control+D` | Hujaza eneo kwenda chini kutoka safu yake ya kwanza |
| `Control+Z`, `Control+Y` | Hutendua na kutenda tena, pia `Control+Shift+Z` |

Kwenye Mac, `Command` ni `Control`.
