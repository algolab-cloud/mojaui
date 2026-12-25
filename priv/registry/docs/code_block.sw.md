Kizuizi cha msimbo chenye kichwa hiari, namba za mistari na kitufe cha kunakili.

Daraja B: HTML pamoja na hook iliyowekwa pamoja (`phx-hook=".CodeBlock"`) kwa vitufe vya kunakili na "Onyesha zaidi", hakuna UI SDK.

```heex
<.code_block id="install" code={@code} language="elixir" title="mix.exs" line_numbers />
```

Msimbo huonyeshwa kama maandishi kila wakati, kamwe si kama HTML, ukiwa na uangaziaji au bila. Rangi hutengenezwa kwenye seva, kwa hiyo hakuna JavaScript ya uangaziaji inayoongezwa: pitisha mistari iliyo tayari kama `lines`, au kazi inayoitengeneza kama `highlight`. Kazi hiyo inapokea msimbo na lugha, na hurudisha mistari, kila moja ikiwa orodha ya `{class, text}`. Maandishi ya kila tokeni pia huonyeshwa kama maandishi tu.

Kitufe cha kunakili hunakili `code`, bila namba wala kichwa. Kisha huonyesha alama ya tiki kwa sekunde mbili, na eneo lililofichwa la `role="status"` husema "Msimbo umenakiliwa" ili kisoma skrini kitangaze. Msimbo ukiwa mpana kuliko kizuizi, husogea upande, na eneo hilo hupokea kitovu.

## Sifa

- `id`: `id` ya kizuizi. Lazima.
- `code`: msimbo, kama maandishi ya kawaida. Lazima.
- `language`: huonyeshwa kando ya kichwa na hupewa `highlight`.
- `title`: jina la kizuizi, kama jina la faili. `icon` ni aikoni ya Lucide kabla yake.
- `line_numbers`: huweka namba kwenye mistari, kuanzia `start_line`. Hazinakiliwi.
- `highlight_lines`: mistari ya kuwekea alama, kwa namba inayoonekana: `[2, 6..10]`.
- `diff`: husoma `+`, `-` au nafasi mwanzoni mwa kila mstari: umeongezwa, umeondolewa au hakuna.
- `wrap`: hukunja mistari mirefu badala ya kusogea upande.
- `max_lines`: urefu, kwa mistari. Iliyobaki husogea. Kwa `expandable`, kitufe cha "Onyesha zaidi" huufungua.
- `streaming`: maandishi bado yanaingia: kielekezi mwishoni, `aria-busy`, na mwisho hubaki ukionekana.
- `size`: `sm` kwa paneli ya pembeni. `variant`: `destructive` kwa hitilafu.
- `lines`: mistari iliyo tayari yenye rangi: `[[{class | nil, text}]]`.
- `highlight`: `fn code, language -> [[{class | nil, text}]] end`. Hufanya kazi kwenye seva.
- `copy`: huonyesha kitufe cha kunakili. `copy_label`, `copied_text`, `failed_text`, `more_label`, `less_label`: maneno yake.
- `actions`: vitufe kabla ya kitufe cha kunakili. `footer`: maudhui chini ya msimbo.
- `class`, `rest`: madarasa na sifa nyingine.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. `Tab` hufikia kitufe cha kunakili kisha msimbo (husogea kwa vitufe vya mishale), kisha "Onyesha zaidi"; `Enter` au `Space` hubonyeza kitufe.
