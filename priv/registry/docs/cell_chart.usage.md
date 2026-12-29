## Usage

Six small functions, one for each kind. Take the ones your table needs.

```heex
<.data_table id="campaigns" label="Campaigns" rows={@campaigns}>
  <:col :let={c} label="Campaign">{c.name}</:col>
  <:col :let={c} label="Visits"><.cell_line points={c.visits} label="Visits" /></:col>
  <:col :let={c} label="Budget used"><.cell_bar value={c.spent} max={c.budget} target={c.plan} good="under" /></:col>
  <:col :let={c} label="Done"><.cell_ring value={c.done} /></:col>
  <:col :let={c} label="Change"><.cell_change value={c.change} /></:col>
  <:col :let={c} label="Quality"><.cell_score value={c.quality} /></:col>
  <:col :let={c} label="Sales"><.cell_heat value={c.sales} max={@most} /></:col>
</.data_table>
```

They work in any cell or line of text, also without `data_table`.

## One `max` for the whole column

Give every `cell_heat` of a column the same `max`, the largest value of all rows. With a `max` of its own for each row, the grounds cannot be compared. A `max` of 0 raises for `cell_bar` and `cell_ring`.

## Say which side is good

A cost that rises is not good news: use `good="down"` on `cell_change`, and `good="under"` on `cell_bar` with a `target`. A missing value is `nil`, not 0: it shows a dash.
