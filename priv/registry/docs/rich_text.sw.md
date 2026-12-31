Kihariri cha maandishi chenye vichwa, orodha, viungo, picha na jedwali, na sehemu inayoonyesha kilichoandikwa.

Thamani ni hati ambayo `MojaUI.RichText` inaisoma, si HTML. Ndani ya fomu kihariri ni sehemu kama nyingine yoyote na kinatuma hati kama JSON:

```heex
<.form for={@form} phx-change="validate" phx-submit="save">
  <.rich_text field={@form[:body]} label="Ujumbe" />
</.form>

<.rich_text_content value={@note.body} />
```

```elixir
def handle_event("save", %{"note" => params}, socket) do
  body = MojaUI.RichText.cast(params["body"])
  …
end
```

`cast/1` inabakiza tu sehemu ambazo kihariri kinazo, kwa hiyo hifadhi jibu lake na si maandishi ya kivinjari. Safu wima ya aina `:map` inatosha. Kihariri kitupu kinatuma maandishi matupu.

Ndani yake kuna Tiptap (MIT), karibu kB 160 ikibanwa. `mix moja_ui.add` inaandika import yake. Acha esbuild igawe faili yako (`--splitting --format=esm`), na itapakuliwa kihariri cha kwanza kinapokuwa kwenye ukurasa. Kabla ya hapo, na bila JavaScript, maandishi yanaonekana lakini hayabadiliki.

## Zana

`tools` ni orodha ya kilichomo kwenye upau wa zana, kwa mpangilio wako, na `"|"` kati ya makundi:

```heex
<.rich_text … tools={~w(bold italic link | bullets numbers)} />
```

Majina: `undo`, `redo`, `block` (maandishi au kichwa), `bold`, `italic`, `underline`, `strike`, `highlight`, `code`, `link`, `image`, `table`, `bullets`, `numbers`, `tasks`, `quote`, `code_block`, `rule`, `start`, `center` na `end`. Kisichokuwa kwenye orodha hakiwezi kuandikwa wala kubandikwa.

`toolbar` ni `top`, `floating` (juu ya ulichochagua) au `none`. Kuandika kunafanya kazi kwa zote tatu: `# ` huanza kichwa, `- ` orodha, `[] ` kazi, `> ` nukuu, na `**nzito**` ni nzito. `/` mwanzoni mwa mstari hufungua orodha ya sehemu, isipokuwa `slash={false}`.

## Watu

Ukiwa na `mentions`, orodha ya `%{id: …, label: …}` (na `description` ukipenda), `@` hufungua orodha yao. Kwa watu wengi jibu `on_mention`: inatuma `query`, nawe unaweka waliopatikana. `MojaUI.RichText.mentions/1` inatoa id za waliotajwa.

## Picha

`image` inauliza anwani. Ukiwa na `upload` ya LiveView, mtu anaweza pia kuchagua faili, kubandika picha au kuiburuta. Unahifadhi faili na kusema ilipo:

```elixir
{:noreply, MojaUI.RichText.put_image(socket, "note_body", url, entry.client_name)}
```

## Thamani

Kile seva inachoweka baadaye kinachukua nafasi ya kilichomo. Jibu la `phx-change` linalorudia kilichoandikwa halibadilishi kitu, kwa hiyo hakuna kinachoruka mtu anapoandika. Kuweka maandishi kwa hali yoyote, kama kwenye fomu isiyofuata mabadiliko:

```elixir
{:noreply, MojaUI.RichText.put(socket, "comment_body", nil)}
```

## Sifa

- `id`: inahitajika bila `field`. Maandishi yenyewe yana id `ID-text`.
- `name`: jina kwenye fomu. Kwa `field`, linatoka kwake.
- `value`: hati: map, au maandishi ya JSON. Kwa `field`, inatoka kwake.
- `field`: sehemu ya fomu, kama `@form[:body]`. Inatoa id, jina, thamani na `aria-invalid`.
- `label`: jina la kisoma skrini. Ndani ya `<.field>` lebo inayoonekana inatosha: iache.
- `placeholder`: huonekana kabla ya kitu kuandikwa.
- `tools`: kilichomo kwenye upau wa zana na maandishi yanachoweza kuwa nacho, kwa mpangilio huu; `"|"` huanza kundi.
- `toolbar`: `top`, `floating` au `none`.
- `slash`: `/` mwanzoni mwa mstari hufungua orodha ya sehemu.
- `mentions`: watu ambao `@` inawatoa: map zenye `id`, `label` na, ukipenda, `description`.
- `on_mention`: jina la tukio au `%JS{}`. Inatuma `query` mtu anapoandika baada ya `@`; weka `mentions`.
- `upload`: `@uploads.name`, kwa picha kutoka kwenye faili, ubao wa kunakili au kuburuta.
- `limit`: maandishi yanaweza kuwa na herufi ngapi.
- `counter`: inaonyesha idadi ya herufi chini ya maandishi.
- `variant`: mwonekano: `outline`, `filled` au `plain`.
- `disabled`: imezimwa.
- `debounce`: `phx-debounce` ya sehemu.
- `target`: `phx-target` ya `on_mention`.
- `class`: madarasa ya ziada.
- `content_class`: kwa maandishi: `min-h-60`, au `max-h-80 overflow-y-auto` ili yasogee ndani.
- `rest`: `aria-describedby` inaenda kwenye maandishi, na nyingine zote kwenye mzizi.
- `actions`: vitufe mwishoni mwa mstari wa chini, kama "Tuma".

### rich_text_content

- `value`: hati: map, au maandishi ya JSON.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine za HTML.
- `inner_block`: badala ya maandishi matupu.

## Kibodi

Mtindo: Toolbar

| Kitufe | Kitendo |
|---|---|
| `Tab` | Huhama kutoka upau wa zana hadi kwenye maandishi na sehemu inayofuata. Kwenye orodha husogeza kipengee ndani, kwenye jedwali huenda kisanduku kinachofuata |
| `ArrowLeft`, `ArrowRight` | Kwenye upau wa zana, huhama kati ya zana |
| `Home`, `End` | Kwenye upau wa zana, huenda zana ya kwanza au ya mwisho |
| `Control+B`, `Control+I`, `Control+U` | Nzito, mlazo, mstari chini |
| `Control+K` | Hufungua sehemu ya kiungo |
| `Control+Z`, `Control+Shift+Z` | Tendua na tenda tena |
| `Alt+F10` | Huhama kutoka maandishi hadi upau wa zana |
| `/`, `@` | Hufungua orodha ya sehemu, na ya watu |
| `ArrowUp`, `ArrowDown`, `Enter` | Kwenye orodha hiyo, huhama na kuchagua |
| `Escape` | Hufunga orodha au sehemu ya kiungo; kwenye upau wa zana hurudi kwenye maandishi. Kwenye orodha au jedwali, `Tab` inayofuata hutoka kwenye kihariri |
