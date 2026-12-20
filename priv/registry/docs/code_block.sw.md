Kizuizi cha msimbo chenye kichwa hiari, namba za mistari na kitufe cha kunakili.

Daraja B: HTML pamoja na hook iliyowekwa pamoja (`phx-hook=".CodeBlock"`) kwa kitufe cha kunakili, hakuna UI SDK.

```heex
<.code_block id="install" code={@code} language="elixir" title="mix.exs" line_numbers />
```

Msimbo huonyeshwa kama maandishi kila wakati, kamwe si kama HTML, ukiwa na uangaziaji au bila. `highlight` ni kazi hiari ambayo mwenyeji huipitisha, kwa hiyo uangaziaji hufanyika kwenye seva na hakuna JavaScript ya uangaziaji inayoongezwa. Inapokea msimbo na lugha, na hurudisha mistari, kila moja ikiwa orodha ya `{class, text}`. Maandishi ya kila tokeni pia huonyeshwa kama maandishi tu.

Kitufe cha kunakili hunakili `code` kamili, bila namba wala kichwa. Kisha huonyesha alama ya tiki kwa sekunde mbili, na eneo lililofichwa la `role="status"` husema "Msimbo umenakiliwa" ili kisoma skrini kitangaze. Msimbo ukiwa mpana kuliko kizuizi, husogea upande, na eneo hilo hupokea kitovu.

## Sifa

- `code_block`: `id` (lazima), `code` (lazima), `language`, `title`, `line_numbers` (uongo kawaida), `highlight`, `copy` (kweli kawaida), `copy_label`, `copied_text`, `failed_text`, `class`, `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. `Tab` hufikia kitufe cha kunakili kisha msimbo (husogea kwa vitufe vya mishale); `Enter` au `Space` hunakili.
