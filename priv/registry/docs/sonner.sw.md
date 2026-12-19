Arifa fupi zinazotokea kwenye kona ya skrini na kujificha zenyewe.

Daraja B: maandishi ya HTML pamoja na hook iliyo ndani ya faili la kijenzi (`phx-hook=".Sonner"`), bila UI SDK. Weka `toaster` moja kwenye mpangilio wa programu, mahali ambapo flash ilikuwa:

```heex
<.toaster id="toaster" flash={@flash} />
```

Arifa zinatoka sehemu mbili:

- **Flash.** `put_flash(socket, :info, "Imehifadhiwa")`, na `:error`, `:success` na `:warning` vivyo hivyo. Seva inaandika ujumbe na hook inauonyesha, kisha inafuta flash kwa `lv:clear-flash`, ili arifa iliyokwisha onyeshwa isionyeshwe tena baada ya kuhamia ukurasa mwingine. Flash iliyowekwa kabla tu ya `push_navigate/2` inaonekana kwenye ukurasa unaofuata.
- **Tukio.** `MojaUI.Toast.push(socket, "Imehifadhiwa", description: "…", variant: "success")`, au tukio lenyewe: `push_event(socket, "moja:toast", %{title: "Imehifadhiwa", variant: "success"})`. Data ya tukio inapokea `title`, `description`, `variant` (`default`, `success`, `info`, `warning`, `error`, `loading`), `duration` (milisekunde, au `"infinity"`), `id` na `action` (`%{label: "Tendua", event: "undo"}`, pamoja na `target`, kichaguzi cha CSS ndani ya live component, kwa `phx-target`). Kitufe cha kitendo kinatuma `event` yake pamoja na `%{"id" => toast_id}` na kufunga arifa. Arifa yenye `id` ya arifa iliyokwisha onyeshwa inaibadilisha papo hapo, kwa hiyo arifa ya `loading` inaweza kugeuka kuwa arifa ya `success`.

Arifa inajificha baada ya `duration` yake (sekunde 4 isipowekwa; arifa ya `loading` inabaki hadi ibadilishwe). Saa inasimama wakati kiashiria cha kipanya kiko juu ya arifa au focus iko ndani yake. Arifa `visible` (3) tu zinaonekana kwa wakati mmoja; nyingine zinasubiri na kuonekana zile za kwanza zikifungwa. Eneo lina `aria-live="polite"`, na `assertive` wakati arifa ya hitilafu inaonyeshwa. Mwendo unazimwa mtu akiomba mwendo mdogo.

Mwonekano ni wa `sonner` ya shadcn/ui new-york v4: kadi ya px 356, `rounded-lg`, `bg-popover`, `shadow-lg`, px 14 kati ya arifa, aikoni ya Lucide kwa kila aina. Kila arifa ina pia kitufe cha kufunga.

## Sifa

- `id`: kitambulisho cha eneo. Toaster moja kwa kila ukurasa.
- `flash`: `@flash` ya LiveView. `info`, `success`, `warning` na `error` zinakuwa arifa.
- `position`: kona au ukingo. `start` na `end` hufuata mwelekeo wa maandishi.
- `duration`: muda arifa inakaa, kwa milisekunde, isipowekwa `duration` kwenye data yake.
- `visible`: idadi ya arifa zinazoonekana kwa wakati mmoja. Nyingine zinasubiri.
- `label`: jina la eneo kwa teknolojia saidizi. Kwa kawaida ni "Arifa".
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye eneo.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `Alt + T` | Huhamisha focus kwenye arifa mpya zaidi |
| `Tab` | Huhama kati ya arifa na vitufe vyake |
| `Escape` | Hufunga arifa yenye focus na kuhamisha focus kwenye inayofuata, au kurudi ilipokuwa |
| `Enter`, `Space` | Kwenye kitufe cha kufunga, hufunga arifa; kwenye kitufe cha kitendo, hutuma kitendo |
