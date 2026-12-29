# M5-06: what the data table can do

Written on 29 Dec 2026.

## Decision

`data_table` gets groups, rows under rows, pinned rows, a view a person chooses, a
filter row, typing in a cell, column widths and loading on scroll. Each is an option: a
table that sets none of them has the markup it had, and no hook.

**One state.** All of it lives in `MojaUI.TableQuery`, and each event has one function
that answers it. Filters and the look are in the URL; the selection, what is open and
what is not saved are not.

**It stays a table.** No `role="grid"` or `role="treegrid"`: those promise arrow keys
between cells, and take the reading keys of a screen reader away. So:

- a group is a `<tbody>` with a `<th scope="rowgroup">` and a button with `aria-expanded`;
- `aria-level` belongs to a treegrid, so the level of a row is said in hidden text;
- a cell that can be changed is a button that turns into a field.

**The selection of a tree holds the rows at the ends.** A parent is chosen when all of
them are. Keeping parents too would need every press to know the whole tree, and a
parent could stay chosen after one of its children was let go.

**A cell opens in the browser, not on the server.** The field is in the page from the
start, hidden, and the hook only shows it. So a letter typed right after `Tab` is never
lost, and a patch cannot take the field away: LiveView keeps the text of a field that has
the focus, and `JS.ignore_attributes` keeps the mark that shows it. The server still
owns every value: it checks each one and keeps it as a draft or refuses it.

**More rows ask with a button.** `phx-viewport-bottom` takes the nearest box that may
scroll, and the box of a table that scrolls sideways counts as one even where the page
scrolls, as on a phone. A "Load more" button that the hook presses when it comes into
view works in both, and without JavaScript. It works with a stream and with a list.

**The view is a `<details>`,** not the `popover` component, so a table does not bring a
UI SDK widget into every app that has one.

`cell_chart` is one component with six small functions, not one function with a `type`:
each kind needs other numbers, and an attribute that does nothing for the kind at hand
could not be told from a mistake. Its line is the `sparkline` of `stat`.

The component is now class B, for the hook.

## Limits

- A page of a database list cannot be counted or added up by group: `group_count` and a
  `subtotal` with two arguments give those, and a `subtotal` of the rows alone raises.
- A row of a stream is drawn once, so a stream has no groups, view, pins or editing.
- Closing a group or a branch turns the arrow but takes the rows away at once. Rows that
  leave by a sort or a page look the same to LiveView, and fading those would show two
  pages at a time.
- A filter looks at the top rows of a tree only.
- One pinned column, as before.

## Not done

- Editing a whole row at once. `Tab` goes from cell to cell and one bar saves them all.

## How to check it again

`test/moja_ui/table_query_test.exs`, `docs/test/components/{data_table,cell_chart,spreadsheet}_test.exs`,
`e2e/tests/{data_table,data_table_abilities,cell_chart,spreadsheet}.spec.ts`.

## `spreadsheet`, a component of its own

Ranges, copy and paste, fill, and undo are not an option of `data_table`. They need a grid:
one stop for `Tab`, arrow keys between cells and `aria-selected`, which is what a table
that is read first must not have (see above). A cell of a grid cannot also hold a sort
button, a link or a checkbox without a second way to step into it.

- It shares the state: the same drafts and refused texts in `MojaUI.TableQuery`, and the
  same `edit/3`. A change of many cells is one event with `cells`, and each may be refused.
- A step to undo is the cells of one event with the text each had before. `undo/3` runs
  the same check again, so a value that is no longer allowed is not brought back.
- There is one field for every cell, in a box that LiveView never patches.
- A finger scrolls. Ranges, copy and fill need a keyboard; a tap and a second tap edit
  one cell.
- No formulas, no moving of columns, and every row is in the page: it is for tens or a
  few hundred rows.
