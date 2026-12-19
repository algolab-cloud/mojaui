Maandishi yenye mtindo: vichwa, aya, nukuu, orodha, msimbo ndani ya mstari na mitindo ya maandishi madogo ya makala.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Ukurasa wa typography wa shadcn/ui ni mkusanyiko wa madarasa, si kijenzi, kwa hiyo MojaUI inageuza kila moja kuwa kijenzi cha kazi cha moduli hii moja, vyote vikiitwa `typography_*`:

```heex
<.typography_h1>Maelezo ya toleo</.typography_h1>
<.typography_lead>Kilichobadilika mwezi huu.</.typography_lead>
<.typography_p>Fungua ukurasa wa <.typography_code>settings</.typography_code>.</.typography_p>
<.typography_list>
  <li>Utafutaji wa haraka</li>
  <li>Kubofya kidogo</li>
</.typography_list>
```

| Kazi | Kipengele | Matumizi |
|---|---|---|
| `typography_h1` hadi `typography_h4` | `h1` hadi `h4` | Vichwa. Kiwango ni kipengele, kwa hiyo kichague kwa muundo wa ukurasa, si kwa ukubwa: badilisha ukubwa kwa `class` |
| `typography_p` | `p` | Aya, yenye nafasi juu isipokuwa ikiwa ya kwanza |
| `typography_blockquote` | `blockquote` | Nukuu, yenye mstari upande wa mwanzo |
| `typography_list` | `ul` | Orodha ya vitone; andika vipengee vya `li` mwenyewe |
| `typography_code` | `code` | Msimbo ndani ya mstari |
| `typography_lead` | `p` | Aya ya kwanza, kubwa na hafifu |
| `typography_large` | `div` | Mstari mkubwa wenye uzito wa kati |
| `typography_small` | `small` | Maandishi madogo ya masharti |
| `typography_muted` | `p` | Maelezo ya msaada yaliyofifishwa |

Kipengele ni cha kudumu kwa kila kazi, kwa sababu kipengele kinabeba maana. Kila kazi inapokea `class`, inayounganishwa ili yako ishinde, na `rest`.

## Sifa

- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele.
- `inner_block`: maandishi.

### typography_list

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vipengee vya `li`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
