## Matumizi

Function sita ndogo, moja kwa kila aina. Chukua zile ambazo jedwali lako linahitaji.

```heex
<.data_table id="campaigns" label="Kampeni" rows={@campaigns}>
  <:col :let={c} label="Kampeni">{c.name}</:col>
  <:col :let={c} label="Matembezi"><.cell_line points={c.visits} label="Matembezi" /></:col>
  <:col :let={c} label="Bajeti iliyotumika"><.cell_bar value={c.spent} max={c.budget} target={c.plan} good="under" /></:col>
  <:col :let={c} label="Imekamilika"><.cell_ring value={c.done} /></:col>
  <:col :let={c} label="Badiliko"><.cell_change value={c.change} /></:col>
  <:col :let={c} label="Ubora"><.cell_score value={c.quality} /></:col>
  <:col :let={c} label="Mauzo"><.cell_heat value={c.sales} max={@most} /></:col>
</.data_table>
```

Zinafanya kazi kwenye seli yoyote au mstari wa maandishi, hata bila `data_table`.

## `max` moja kwa safu wima nzima

Ipe kila `cell_heat` ya safu wima `max` ileile, yaani thamani kubwa kuliko zote. Kila safu ikiwa na `max` yake, rangi haziwezi kulinganishwa. `max` ya 0 inatoa kosa kwa `cell_bar` na `cell_ring`.

## Sema upande upi ni mzuri

Gharama inayopanda si habari njema: tumia `good="down"` kwenye `cell_change`, na `good="under"` kwenye `cell_bar` yenye `target`. Thamani isiyopo ni `nil`, si 0: inaonyesha kistari.
