package moja

import (
	"bytes"
	"cmp"
	"encoding/json"
	"fmt"
	"maps"
	"math"
	"net/url"
	"slices"
	"strconv"
	"strings"
	"time"
)

const (
	tableMaxUndo   = 100
	tableMinWindow = 10
	tableMaxWindow = 300
)

// TableQueryOptions configures a new TableQuery. Its zero value gives an
// unsorted, unpaged query with groups open and branches closed.
type TableQueryOptions struct {
	SortBy       string
	SortDir      string
	SortKeys     []string
	Page         int
	PageSize     int
	Window       int
	Unsort       bool
	Selected     []string
	Expanded     []string
	GroupsClosed bool
	OpenGroups   []string
	BranchesOpen bool
	OpenBranches []string
	Pins         map[string]string
	FilterKeys   []string
	Columns      string
	Size         string
	Striped      *bool
	Lines        string
}

// ColumnOrder is one column key and whether it is visible.
type ColumnOrder struct {
	Key   string
	Shown bool
}

// TableFilter is an active column filter: Op is "has" or "is".
type TableFilter struct {
	Op    string
	Value string
}

// CellKey identifies one editable cell by row ID and column key.
type CellKey struct {
	Row    string
	Column string
}

// RefusedCell holds the rejected text and error message of an edited cell.
type RefusedCell struct {
	Text    string
	Message string
}

// EditCell is one cell change sent by an inline edit or spreadsheet paste.
type EditCell struct {
	ID     string
	Column string
	Value  *string
	Was    *string
	Before *string
}

// EditCheck validates a cell edit and returns the parsed value to keep as a
// draft, or an error whose message is shown on the cell.
type EditCheck func(id, column, text string) (any, error)

// PageInfo describes where a TableQuery's current page or window falls in Total
// rows.
type PageInfo struct {
	Page      int
	PageCount int
	PageSize  int
	Offset    int
	First     int
	Last      int
	Total     int
}

type tableLook struct {
	columns []ColumnOrder
	size    string
	striped *bool
	lines   string
}

// TableQuery holds the sort, page, window, selection, groups, branches, pins,
// filters, look and unsaved edits of a data_table or spreadsheet.
//
// Methods return an updated copy and do not mutate the receiver.
type TableQuery struct {
	SortBy      string
	SortDir     string
	SortKeys    []string
	Page        int
	PageSize    int
	WindowStart int
	WindowSize  int
	WindowMoves int
	HasWindow   bool
	Unsort      bool
	FilterKeys  []string

	Columns []ColumnOrder
	Size    string
	Striped *bool
	Lines   string
	Widths  map[string]int

	Filters map[string]TableFilter

	EnteredKind string
	EnteredKey  string

	Drafts  map[string]map[string]any
	Refused map[CellKey]RefusedCell

	selected      map[string]struct{}
	expanded      map[string]struct{}
	groupsClosed  bool
	groupsOther   map[string]struct{}
	branchesOpen  bool
	branchesOther map[string]struct{}
	pins          map[string]string

	defaultSortBy  string
	defaultSortDir string
	defaultLook    tableLook

	done   [][]EditCell
	undone [][]EditCell
}

// NewTableQuery creates a TableQuery from o.
func NewTableQuery(o TableQueryOptions) TableQuery {
	dir := cmp.Or(o.SortDir, "asc")
	page := o.Page
	if page <= 0 {
		page = 1
	}
	cols := parseColumns(o.Columns)
	q := TableQuery{
		SortBy:         o.SortBy,
		SortDir:        dir,
		SortKeys:       slices.Clone(o.SortKeys),
		Page:           page,
		PageSize:       o.PageSize,
		Unsort:         o.Unsort,
		FilterKeys:     slices.Clone(o.FilterKeys),
		Columns:        cols,
		Size:           o.Size,
		Striped:        cloneBoolPtr(o.Striped),
		Lines:          o.Lines,
		Widths:         map[string]int{},
		Filters:        map[string]TableFilter{},
		Drafts:         map[string]map[string]any{},
		Refused:        map[CellKey]RefusedCell{},
		selected:       toSet(o.Selected),
		expanded:       toSet(o.Expanded),
		pins:           maps.Clone(o.Pins),
		defaultSortBy:  o.SortBy,
		defaultSortDir: dir,
		defaultLook: tableLook{
			columns: slices.Clone(cols),
			size:    o.Size,
			striped: cloneBoolPtr(o.Striped),
			lines:   o.Lines,
		},
	}
	if o.Window > 0 {
		q.HasWindow = true
		q.WindowSize = o.Window
	}
	if len(o.OpenGroups) > 0 {
		q.groupsClosed = true
		q.groupsOther = toSet(o.OpenGroups)
	} else {
		q.groupsClosed = o.GroupsClosed
	}
	if len(o.OpenBranches) > 0 {
		q.branchesOpen = false
		q.branchesOther = toSet(o.OpenBranches)
	} else {
		q.branchesOpen = o.BranchesOpen
	}
	return q
}

// Sort applies a sort event from form params ("key").
func (q TableQuery) Sort(params url.Values) TableQuery {
	if !params.Has("key") || len(params["key"]) != 1 {
		return q
	}
	return q.SortKey(params.Get("key"))
}

// SortKey toggles sorting by key. The current sort flips direction (or clears
// on a third press when Unsort is set); a new key starts ascending. Both return
// to page 1.
func (q TableQuery) SortKey(key string) TableQuery {
	if key == "" || !q.sortKeyAllowed(key) {
		return q
	}
	if q.SortBy != key {
		q.SortBy = key
		q.SortDir = "asc"
		return q.toTop()
	}
	if q.SortDir == "" || q.SortDir == "asc" {
		q.SortDir = "desc"
		return q.toTop()
	}
	if q.Unsort {
		q.SortBy = ""
		q.SortDir = "asc"
		return q.toTop()
	}
	q.SortDir = "asc"
	return q.toTop()
}

// Paginate goes to the page named in params ("page"). Non-positive or invalid
// values are ignored.
func (q TableQuery) Paginate(params url.Values) TableQuery {
	if !params.Has("page") {
		return q
	}
	n, ok := parsePositive(params.Get("page"))
	if !ok {
		return q
	}
	return q.GoToPage(n)
}

// GoToPage goes to page n (1-based). Non-positive numbers are ignored.
func (q TableQuery) GoToPage(n int) TableQuery {
	if n <= 0 {
		return q
	}
	q.Page = n
	q.EnteredKind = ""
	q.EnteredKey = ""
	return q
}

// Window moves the window of a long list from params ("first" and optional
// "count"). A count from the browser is clamped to [10, 300]. Without "count",
// WindowMoves is incremented so the table scrolls to that row.
func (q TableQuery) Window(params url.Values) TableQuery {
	if !q.HasWindow || !params.Has("first") {
		return q
	}
	first, err := strconv.Atoi(params.Get("first"))
	if err != nil || first < 0 {
		return q
	}
	if params.Has("count") {
		count, err := strconv.Atoi(params.Get("count"))
		if err != nil {
			return q
		}
		count = min(max(count, tableMinWindow), tableMaxWindow)
		q.WindowStart = evenRow(first)
		q.WindowSize = count
		q.EnteredKind = ""
		q.EnteredKey = ""
		return q
	}
	return q.moveWindow(first)
}

// ScrollTo moves a windowed query to row first (0-based) and increments
// WindowMoves so the browser scrolls there.
func (q TableQuery) ScrollTo(first int) TableQuery {
	if !q.HasWindow || first < 0 {
		return q
	}
	return q.moveWindow(first)
}

// Select updates the row selection from params: "id" toggles one row, "ids"
// toggles a page of rows (a JSON array or repeated values), and "none" clears
// the selection. Passing "all" panics; use SelectWithKeys for a windowed table.
func (q TableQuery) Select(params url.Values) TableQuery {
	if params.Has("all") {
		panic("moja: TableQuery.Select: header checkbox on a windowed table chooses every row; answer on_select with SelectWithKeys(params, keys)")
	}
	if params.Has("none") {
		q.selected = nil
		return q
	}
	if params.Has("ids") {
		ids := decodeIDs(params["ids"])
		if len(ids) == 0 {
			return q
		}
		return q.toggleIDSet(ids)
	}
	if params.Has("id") {
		q.selected = toggleSetKey(q.selected, params.Get("id"))
		return q
	}
	return q
}

// SelectWithKeys is Select for a windowed table. keys is called only when
// params has "all" (the header checkbox).
func (q TableQuery) SelectWithKeys(params url.Values, keys func() []string) TableQuery {
	if params.Has("all") {
		if keys == nil {
			return q
		}
		return q.toggleIDSet(keys())
	}
	return q.Select(params)
}

func (q TableQuery) toggleIDSet(ids []string) TableQuery {
	set := toSet(ids)
	if len(set) == 0 {
		return q
	}
	next := maps.Clone(q.selected)
	if next == nil {
		next = map[string]struct{}{}
	}
	allSelected := true
	for id := range set {
		if _, ok := next[id]; !ok {
			allSelected = false
			break
		}
	}
	if allSelected {
		for id := range set {
			delete(next, id)
		}
	} else {
		for id := range set {
			next[id] = struct{}{}
		}
	}
	q.selected = next
	return q
}

// Keep keeps only selected keys that appear in keys.
func (q TableQuery) Keep(keys []string) TableQuery {
	if len(q.selected) == 0 {
		return q
	}
	present := toSet(keys)
	next := map[string]struct{}{}
	for id := range q.selected {
		if _, ok := present[id]; ok {
			next[id] = struct{}{}
		}
	}
	q.selected = next
	return q
}

// Selected returns the selected row keys, sorted.
func (q TableQuery) Selected() []string {
	if len(q.selected) == 0 {
		return nil
	}
	out := make([]string, 0, len(q.selected))
	for id := range q.selected {
		out = append(out, id)
	}
	slices.Sort(out)
	return out
}

// IsSelected reports whether the row with key is selected.
func (q TableQuery) IsSelected(key string) bool {
	_, ok := q.selected[key]
	return ok
}

// Expand toggles the detail panel of the row in params ("id").
func (q TableQuery) Expand(params url.Values) TableQuery {
	if !params.Has("id") {
		return q
	}
	q.expanded = toggleSetKey(q.expanded, params.Get("id"))
	return q
}

// Expanded reports whether the detail of the row with key is open.
func (q TableQuery) Expanded(key string) bool {
	_, ok := q.expanded[key]
	return ok
}

// ToggleGroup opens or closes a group ("group") or all groups ("all" = "open"
// or "closed").
func (q TableQuery) ToggleGroup(params url.Values) TableQuery {
	if all := params.Get("all"); all == "open" || all == "closed" {
		q.groupsClosed = all == "closed"
		q.groupsOther = nil
		q.EnteredKind = ""
		q.EnteredKey = ""
		return q
	}
	if params.Has("group") {
		key := params.Get("group")
		wasOpen := q.GroupOpen(key)
		q.groupsOther = toggleSetKey(q.groupsOther, key)
		if !wasOpen {
			q.EnteredKind = "group"
			q.EnteredKey = key
		} else {
			q.EnteredKind = ""
			q.EnteredKey = ""
		}
		return q
	}
	return q
}

// GroupOpen reports whether the group with key is open.
func (q TableQuery) GroupOpen(key string) bool {
	_, other := q.groupsOther[key]
	return (!q.groupsClosed) != other
}

// ToggleBranch opens or closes the rows under a row ("id") or all branches
// ("all" = "open" or "closed").
func (q TableQuery) ToggleBranch(params url.Values) TableQuery {
	if all := params.Get("all"); all == "open" || all == "closed" {
		q.branchesOpen = all == "open"
		q.branchesOther = nil
		q.EnteredKind = ""
		q.EnteredKey = ""
		return q
	}
	if params.Has("id") {
		key := params.Get("id")
		wasOpen := q.BranchOpen(key)
		q.branchesOther = toggleSetKey(q.branchesOther, key)
		if !wasOpen {
			q.EnteredKind = "branch"
			q.EnteredKey = key
		} else {
			q.EnteredKind = ""
			q.EnteredKey = ""
		}
		return q
	}
	return q
}

// BranchOpen reports whether the rows under the row with key are shown.
func (q TableQuery) BranchOpen(key string) bool {
	_, other := q.branchesOther[key]
	return q.branchesOpen != other
}

// Pin pins the row in params ("id") to "top" or "bottom", or unpins it with
// "none".
func (q TableQuery) Pin(params url.Values) TableQuery {
	if !params.Has("id") {
		return q
	}
	id := params.Get("id")
	switch to := params.Get("to"); to {
	case "top", "bottom":
		pins := maps.Clone(q.pins)
		if pins == nil {
			pins = map[string]string{}
		}
		pins[id] = to
		q.pins = pins
	case "none":
		if _, ok := q.pins[id]; ok {
			pins := maps.Clone(q.pins)
			delete(pins, id)
			q.pins = pins
		}
	}
	return q
}

// Pinned returns where the row with key is pinned: "top", "bottom" or "".
func (q TableQuery) Pinned(key string) string {
	return q.pins[key]
}

// Filter updates column filters from params. It accepts either form-encoded
// fields "filter[<key>][<op>]=<value>", a JSON object under "filter", or
// "clear" to remove all filters. A blank value removes that column's filter.
// Changing filters returns to page 1.
func (q TableQuery) Filter(params url.Values) TableQuery {
	if params.Has("clear") {
		q.Filters = map[string]TableFilter{}
		return q.toTop()
	}

	next := maps.Clone(q.Filters)
	if next == nil {
		next = map[string]TableFilter{}
	}

	if raw := params.Get("filter"); raw != "" {
		var obj map[string]any
		if json.Unmarshal([]byte(raw), &obj) == nil {
			for key, ruleVal := range obj {
				rule, ok := ruleVal.(map[string]any)
				if !ok || len(rule) != 1 {
					continue
				}
				for how, v := range rule {
					str, ok := v.(string)
					if !ok {
						continue
					}
					applyFilter(q.FilterKeys, next, key, how, str)
				}
			}
		}
	}

	for name, vals := range params {
		if !strings.HasPrefix(name, "filter[") || !strings.HasSuffix(name, "]") || len(vals) == 0 {
			continue
		}
		inner := name[len("filter[") : len(name)-1]
		key, how, ok := strings.Cut(inner, "][")
		if !ok || strings.Contains(how, "]") {
			continue
		}
		applyFilter(q.FilterKeys, next, key, how, vals[0])
	}

	if maps.Equal(next, q.Filters) {
		return q
	}
	q.Filters = next
	return q.toTop()
}

func applyFilter(allowed []string, filters map[string]TableFilter, key, how, value string) {
	if allowed != nil && !slices.Contains(allowed, key) {
		return
	}
	if how != "has" && how != "is" {
		return
	}
	if strings.TrimSpace(value) == "" {
		delete(filters, key)
	} else {
		filters[key] = TableFilter{Op: how, Value: value}
	}
}

// TableMatching returns the rows that pass q's active filters. read returns the
// value of a row for the given filter key.
func TableMatching[T any](q TableQuery, rows []T, read func(row T, key string) any) []T {
	if len(q.Filters) == 0 {
		return slices.Clone(rows)
	}
	type compiledFilter struct {
		key    string
		op     string
		wanted string
	}
	tests := make([]compiledFilter, 0, len(q.Filters))
	for k, f := range q.Filters {
		w := f.Value
		if f.Op == "has" {
			w = foldText(w)
		}
		tests = append(tests, compiledFilter{key: k, op: f.Op, wanted: w})
	}
	out := make([]T, 0, len(rows))
	for _, row := range rows {
		keep := true
		for _, tc := range tests {
			val := stringValue(read(row, tc.key))
			if tc.op == "has" {
				if !strings.Contains(foldText(val), tc.wanted) {
					keep = false
					break
				}
			} else if val != tc.wanted {
				keep = false
				break
			}
		}
		if keep {
			out = append(out, row)
		}
	}
	return out
}

// View updates the table's look from params: "columns", "size", "striped",
// "lines", "widths" (JSON map of column key to px), or "reset".
func (q TableQuery) View(params url.Values) TableQuery {
	if params.Has("reset") {
		q.Columns = slices.Clone(q.defaultLook.columns)
		q.Size = q.defaultLook.size
		q.Striped = cloneBoolPtr(q.defaultLook.striped)
		q.Lines = q.defaultLook.lines
		q.Widths = map[string]int{}
		return q
	}
	if params.Has("columns") {
		q.Columns = parseColumns(params.Get("columns"))
	}
	if size := params.Get("size"); size == "default" || size == "sm" {
		q.Size = size
	}
	if lines := params.Get("lines"); lines == "rows" || lines == "cells" || lines == "none" {
		q.Lines = lines
	}
	switch params.Get("striped") {
	case "true":
		q.Striped = new(true)
	case "false":
		q.Striped = new(false)
	}
	if raw := params.Get("widths"); raw != "" {
		var obj map[string]any
		if json.Unmarshal([]byte(raw), &obj) == nil {
			widths := maps.Clone(q.Widths)
			if widths == nil {
				widths = map[string]int{}
			}
			for k, v := range obj {
				if f, ok := v.(float64); ok && !math.IsNaN(f) && !math.IsInf(f, 0) {
					w := min(max(int(math.Round(f)), 40), 2000)
					widths[k] = w
				}
			}
			q.Widths = widths
		}
	}
	return q
}

// ColumnsText encodes a column order slice for View's "columns" parameter.
func ColumnsText(cols []ColumnOrder) string {
	if len(cols) == 0 {
		return ""
	}
	parts := make([]string, len(cols))
	for i, c := range cols {
		k := url.QueryEscape(c.Key)
		if strings.HasPrefix(k, "-") {
			k = "%2D" + k[1:]
		}
		if !c.Shown {
			k = "-" + k
		}
		parts[i] = k
	}
	return strings.Join(parts, ",")
}

func parseColumns(text string) []ColumnOrder {
	if text == "" {
		return nil
	}
	var out []ColumnOrder
	seen := map[string]struct{}{}
	for part := range strings.SplitSeq(text, ",") {
		if part == "" {
			continue
		}
		shown := true
		if strings.HasPrefix(part, "-") {
			shown = false
			part = part[1:]
		}
		key, err := url.QueryUnescape(part)
		if err != nil {
			key = part
		}
		if _, dup := seen[key]; dup {
			continue
		}
		seen[key] = struct{}{}
		out = append(out, ColumnOrder{Key: key, Shown: shown})
	}
	if len(out) == 0 {
		return nil
	}
	return out
}

// Arrange returns keys in the order chosen in q.Columns, with unknown keys
// dropped and any new keys appended as shown.
func (q TableQuery) Arrange(keys []string) []ColumnOrder {
	known := make([]ColumnOrder, 0, len(keys))
	seen := map[string]struct{}{}
	for _, c := range q.Columns {
		if slices.Contains(keys, c.Key) {
			known = append(known, c)
			seen[c.Key] = struct{}{}
		}
	}
	for _, k := range keys {
		if _, ok := seen[k]; !ok {
			known = append(known, ColumnOrder{Key: k, Shown: true})
		}
	}
	return known
}

// Edit applies one cell edit ("id", "column", "value", optional "was") or a
// batch of edits under "cells" (JSON array), validating each with check.
func (q TableQuery) Edit(params url.Values, check EditCheck) TableQuery {
	if check == nil {
		return q
	}
	if raw := params.Get("cells"); raw != "" {
		cells, ok := parseEditCells(raw)
		if !ok {
			return q
		}
		var step []EditCell
		for _, c := range cells {
			if c.ID != "" && c.Column != "" && c.Before != nil {
				step = append(step, c)
			}
		}
		q = q.editCells(cells, check)
		if len(step) > 0 {
			done := make([][]EditCell, 0, min(len(q.done)+1, tableMaxUndo))
			done = append(done, step)
			done = append(done, q.done...)
			if len(done) > tableMaxUndo {
				done = done[:tableMaxUndo]
			}
			q.done = done
			q.undone = nil
		}
		return q
	}
	if !params.Has("id") || !params.Has("column") {
		return q
	}
	cell := EditCell{
		ID:     params.Get("id"),
		Column: params.Get("column"),
	}
	if params.Has("value") {
		v := params.Get("value")
		cell.Value = &v
	}
	if params.Has("was") {
		w := params.Get("was")
		cell.Was = &w
	}
	return q.editCell(cell, check)
}

func (q TableQuery) editCells(cells []EditCell, check EditCheck) TableQuery {
	for _, c := range cells {
		q = q.editCell(c, check)
	}
	return q
}

func (q TableQuery) editCell(c EditCell, check EditCheck) TableQuery {
	if c.ID == "" || c.Column == "" {
		return q
	}
	text := "false"
	if c.Value != nil {
		text = *c.Value
	}
	q = q.forgetCell(c.ID, c.Column)
	if c.Was != nil && text == *c.Was {
		return q
	}
	val, err := check(c.ID, c.Column, text)
	if err != nil {
		return q.putRefused(c.ID, c.Column, text, err.Error())
	}
	return q.putDraft(c.ID, c.Column, val)
}

// Undo steps back ("way" = "undo") or forward ("way" = "redo") one batch of
// cell edits, re-running check on each cell.
func (q TableQuery) Undo(params url.Values, check EditCheck) TableQuery {
	if check == nil {
		return q
	}
	switch params.Get("way") {
	case "undo":
		if len(q.done) == 0 {
			return q
		}
		step := q.done[0]
		rest := slices.Clone(q.done[1:])
		back := make([]EditCell, len(step))
		for i, c := range step {
			c.Value = c.Before
			back[i] = c
		}
		q = q.editCells(back, check)
		q.done = rest
		q.undone = append([][]EditCell{step}, q.undone...)
		return q

	case "redo":
		if len(q.undone) == 0 {
			return q
		}
		step := q.undone[0]
		rest := slices.Clone(q.undone[1:])
		q = q.editCells(step, check)
		q.done = append([][]EditCell{step}, q.done...)
		q.undone = rest
		return q
	}
	return q
}

// Refuse moves an existing draft cell to Refused with message.
func (q TableQuery) Refuse(id, column, message string) TableQuery {
	row, ok := q.Drafts[id]
	if !ok {
		return q
	}
	val, ok := row[column]
	if !ok {
		return q
	}
	q = q.forgetCell(id, column)
	return q.putRefused(id, column, stringValue(val), message)
}

// Changes returns the unsaved drafts: row ID -> column -> value.
func (q TableQuery) Changes() map[string]map[string]any {
	if q.Drafts == nil {
		return map[string]map[string]any{}
	}
	return q.Drafts
}

// CanUndo reports whether there is an edit to undo, and CanRedo whether there
// is one to do again.
func (q TableQuery) CanUndo() bool { return len(q.done) > 0 }
func (q TableQuery) CanRedo() bool { return len(q.undone) > 0 }

// Valid reports whether no edited cell is refused.
func (q TableQuery) Valid() bool {
	return len(q.Refused) == 0
}

// Discard drops all unsaved drafts and refused cells.
func (q TableQuery) Discard() TableQuery {
	q.Drafts = map[string]map[string]any{}
	q.Refused = map[CellKey]RefusedCell{}
	return q
}

// DiscardRow drops all unsaved drafts and refused cells for row id.
func (q TableQuery) DiscardRow(id string) TableQuery {
	if _, ok := q.Drafts[id]; ok {
		drafts := maps.Clone(q.Drafts)
		delete(drafts, id)
		q.Drafts = drafts
	}
	if len(q.Refused) > 0 {
		refused := maps.Clone(q.Refused)
		for k := range refused {
			if k.Row == id {
				delete(refused, k)
			}
		}
		q.Refused = refused
	}
	return q
}

// ToParams encodes the sort, page, filters and look as URL query parameters,
// omitting page 1, an unset sort and any look still at its default.
func (q TableQuery) ToParams() url.Values {
	params := url.Values{}
	if q.SortBy != "" {
		params.Set("sort", q.SortBy)
		params.Set("dir", cmp.Or(q.SortDir, "asc"))
	}
	if q.Page > 1 {
		params.Set("page", strconv.Itoa(q.Page))
	}
	for key, f := range q.Filters {
		params.Set("filter."+f.Op+"."+key, f.Value)
	}
	if !slices.Equal(q.Columns, q.defaultLook.columns) {
		params.Set("columns", ColumnsText(q.Columns))
	}
	if q.Size != q.defaultLook.size {
		params.Set("size", q.Size)
	}
	if !equalBoolPtr(q.Striped, q.defaultLook.striped) && q.Striped != nil {
		params.Set("striped", strconv.FormatBool(*q.Striped))
	}
	if q.Lines != q.defaultLook.lines {
		params.Set("lines", q.Lines)
	}
	return params
}

// PutParams reads the sort, page, filters and look from URL parameters as
// ToParams writes them, keeping the selection.
func (q TableQuery) PutParams(params url.Values) TableQuery {
	before := q
	q.SortBy = q.defaultSortBy
	q.SortDir = cmp.Or(q.defaultSortDir, "asc")
	q.Filters = map[string]TableFilter{}
	q.Columns = slices.Clone(q.defaultLook.columns)
	q.Size = q.defaultLook.size
	q.Striped = cloneBoolPtr(q.defaultLook.striped)
	q.Lines = q.defaultLook.lines

	lookParams := url.Values{}
	for _, name := range []string{"columns", "size", "striped", "lines"} {
		if params.Has(name) {
			lookParams[name] = params[name]
		}
	}
	q = q.View(lookParams)

	for name, vals := range params {
		rest, ok := strings.CutPrefix(name, "filter.")
		if !ok || len(vals) == 0 {
			continue
		}
		how, key, ok := strings.Cut(rest, ".")
		if !ok {
			continue
		}
		applyFilter(q.FilterKeys, q.Filters, key, how, vals[0])
	}

	q.Page = 1
	q = q.Paginate(params)
	if key := params.Get("sort"); key != "" && q.sortKeyAllowed(key) {
		q.SortBy = key
		if params.Get("dir") == "desc" {
			q.SortDir = "desc"
		} else {
			q.SortDir = "asc"
		}
	}

	q.WindowMoves = before.WindowMoves
	sameList := q.SortBy == before.SortBy && q.SortDir == before.SortDir && maps.Equal(q.Filters, before.Filters)
	if sameList {
		q.WindowStart = before.WindowStart
		q.WindowSize = before.WindowSize
		return q
	}
	return q.moveWindow(0)
}

// PageInfo returns where q's current page or window falls in total rows.
func (q TableQuery) PageInfo(total int) PageInfo {
	if total < 0 {
		total = 0
	}
	if q.HasWindow {
		offset := q.WindowStart
		if offset >= total {
			offset = evenRow(max(total-q.WindowSize, 0))
		}
		first := 0
		if total > 0 {
			first = offset + 1
		}
		return PageInfo{
			Page:      1,
			PageCount: 1,
			PageSize:  q.WindowSize,
			Offset:    offset,
			First:     first,
			Last:      min(offset+q.WindowSize, total),
			Total:     total,
		}
	}
	size := q.PageSize
	if size <= 0 {
		size = max(total, 1)
	}
	pageCount := max(1, (total+size-1)/size)
	page := min(max(q.Page, 1), pageCount)
	offset := (page - 1) * size
	first := 0
	if total > 0 {
		first = offset + 1
	}
	return PageInfo{
		Page:      page,
		PageCount: pageCount,
		PageSize:  size,
		Offset:    offset,
		First:     first,
		Last:      min(offset+size, total),
		Total:     total,
	}
}

// TableOrder sorts rows according to q.SortBy and q.SortDir using value.
// Strings compare without regard to case, time.Time and numbers compare by
// value, nil values come last in both directions, and ties keep their order.
func TableOrder[T any](q TableQuery, rows []T, value func(T) any) []T {
	if q.SortBy == "" || value == nil {
		return slices.Clone(rows)
	}
	type pair struct {
		val any
		row T
	}
	filled := make([]pair, 0, len(rows))
	var blank []T
	for _, r := range rows {
		v := value(r)
		if v == nil {
			blank = append(blank, r)
		} else {
			filled = append(filled, pair{val: v, row: r})
		}
	}
	desc := q.SortDir == "desc"
	slices.SortStableFunc(filled, func(a, b pair) int {
		c := compareValues(a.val, b.val)
		if desc {
			return -c
		}
		return c
	})
	out := make([]T, 0, len(rows))
	for _, p := range filled {
		out = append(out, p.row)
	}
	return append(out, blank...)
}

// TablePage sorts and slices rows to q's current page or window.
func TablePage[T any](q TableQuery, rows []T, value func(T) any) ([]T, PageInfo) {
	info := q.PageInfo(len(rows))
	ordered := TableOrder(q, rows, value)
	if info.Offset >= len(ordered) {
		return nil, info
	}
	end := min(info.Offset+info.PageSize, len(ordered))
	return ordered[info.Offset:end], info
}

// ReorderOptions tells TableReorder how to read a row's key and, for tree
// tables, its child rows.
type ReorderOptions[T any] struct {
	Key         func(T) string
	Children    func(T) []T
	SetChildren func(T, []T) T
}

// TableReorder moves the row named by params ("item") next to its neighbour
// ("before" or "after") or to "index" within "parent". Unknown keys or invalid
// moves leave rows unchanged.
func TableReorder[T any](rows []T, params url.Values, opts ReorderOptions[T]) []T {
	if !params.Has("item") || opts.Key == nil {
		return rows
	}
	item := params.Get("item")
	parent := params.Get("parent")
	return reorderUnder(rows, parent, opts, func(list []T) []T {
		return reorderList(list, item, params, opts.Key)
	})
}

func reorderUnder[T any](rows []T, parent string, opts ReorderOptions[T], change func([]T) []T) []T {
	if parent == "" {
		return change(rows)
	}
	if opts.Children == nil || opts.SetChildren == nil {
		return rows
	}
	out := make([]T, len(rows))
	for i, row := range rows {
		kids := opts.Children(row)
		if len(kids) > 0 {
			if opts.Key(row) == parent {
				kids = change(kids)
			} else {
				kids = reorderUnder(kids, parent, opts, change)
			}
			row = opts.SetChildren(row, kids)
		}
		out[i] = row
	}
	return out
}

func reorderList[T any](rows []T, item string, params url.Values, key func(T) string) []T {
	find := func(list []T, wanted string) int {
		if wanted == "" {
			return -1
		}
		return slices.IndexFunc(list, func(r T) bool { return key(r) == wanted })
	}
	from := find(rows, item)
	if from < 0 {
		return rows
	}
	row := rows[from]
	rest := make([]T, 0, len(rows)-1)
	rest = append(rest, rows[:from]...)
	rest = append(rest, rows[from+1:]...)

	before := params.Get("before")
	after := params.Get("after")
	to := -1
	switch {
	case before != "" && find(rest, before) >= 0:
		to = find(rest, before)
	case after != "" && find(rest, after) >= 0:
		to = find(rest, after) + 1
	case before != "" || after != "":
		return rows
	case params.Has("index"):
		idx, err := strconv.Atoi(params.Get("index"))
		if err != nil {
			return rows
		}
		to = min(max(idx, 0), len(rest))
	default:
		return rows
	}

	out := make([]T, 0, len(rows))
	out = append(out, rest[:to]...)
	out = append(out, row)
	out = append(out, rest[to:]...)
	return out
}

// -- Internal helpers ---------------------------------------------------------

func (q TableQuery) toTop() TableQuery {
	q.Page = 1
	q.EnteredKind = ""
	q.EnteredKey = ""
	return q.moveWindow(0)
}

func (q TableQuery) moveWindow(first int) TableQuery {
	if !q.HasWindow {
		return q
	}
	q.WindowStart = evenRow(first)
	q.WindowMoves++
	return q
}

func evenRow(first int) int { return first - first%2 }

func (q TableQuery) sortKeyAllowed(key string) bool {
	if q.SortKeys == nil {
		return true
	}
	return slices.Contains(q.SortKeys, key)
}

func (q TableQuery) putDraft(id, column string, value any) TableQuery {
	drafts := maps.Clone(q.Drafts)
	if drafts == nil {
		drafts = map[string]map[string]any{}
	}
	row := maps.Clone(drafts[id])
	if row == nil {
		row = map[string]any{}
	}
	row[column] = value
	drafts[id] = row
	q.Drafts = drafts
	return q
}

func (q TableQuery) putRefused(id, column, text, message string) TableQuery {
	refused := maps.Clone(q.Refused)
	if refused == nil {
		refused = map[CellKey]RefusedCell{}
	}
	refused[CellKey{Row: id, Column: column}] = RefusedCell{Text: text, Message: message}
	q.Refused = refused
	return q
}

func (q TableQuery) forgetCell(id, column string) TableQuery {
	if row, ok := q.Drafts[id]; ok {
		if _, has := row[column]; has {
			drafts := maps.Clone(q.Drafts)
			nextRow := maps.Clone(row)
			delete(nextRow, column)
			if len(nextRow) == 0 {
				delete(drafts, id)
			} else {
				drafts[id] = nextRow
			}
			q.Drafts = drafts
		}
	}
	key := CellKey{Row: id, Column: column}
	if _, ok := q.Refused[key]; ok {
		refused := maps.Clone(q.Refused)
		delete(refused, key)
		q.Refused = refused
	}
	return q
}

func parsePositive(s string) (int, bool) {
	n, err := strconv.Atoi(s)
	if err != nil || n <= 0 {
		return 0, false
	}
	return n, true
}

func decodeIDs(vals []string) []string {
	if len(vals) == 0 {
		return nil
	}
	if len(vals) > 1 {
		return slices.Clone(vals)
	}
	raw := vals[0]
	if !strings.HasPrefix(raw, "[") {
		return nil
	}
	dec := json.NewDecoder(bytes.NewReader([]byte(raw)))
	dec.UseNumber()
	var list []any
	if err := dec.Decode(&list); err != nil {
		return nil
	}
	out := make([]string, 0, len(list))
	for _, item := range list {
		switch v := item.(type) {
		case string:
			out = append(out, v)
		case json.Number:
			if _, err := v.Int64(); err == nil {
				out = append(out, v.String())
			}
		}
	}
	return out
}

func parseEditCells(raw string) ([]EditCell, bool) {
	dec := json.NewDecoder(bytes.NewReader([]byte(raw)))
	dec.UseNumber()
	var list []map[string]any
	if err := dec.Decode(&list); err != nil {
		return nil, false
	}
	out := make([]EditCell, 0, len(list))
	for _, item := range list {
		id, ok := jsonID(item["id"])
		if !ok {
			continue
		}
		col, ok := item["column"].(string)
		if !ok {
			continue
		}
		cell := EditCell{ID: id, Column: col}
		if rawVal, exists := item["value"]; exists && rawVal != nil {
			s, ok := rawVal.(string)
			if !ok {
				continue
			}
			cell.Value = &s
		}
		if rawWas, exists := item["was"]; exists && rawWas != nil {
			if s, ok := rawWas.(string); ok {
				cell.Was = &s
			}
		}
		if rawBefore, exists := item["before"]; exists && rawBefore != nil {
			if s, ok := rawBefore.(string); ok {
				cell.Before = &s
			}
		}
		out = append(out, cell)
	}
	return out, true
}

func jsonID(v any) (string, bool) {
	switch x := v.(type) {
	case string:
		return x, true
	case json.Number:
		if _, err := x.Int64(); err == nil {
			return x.String(), true
		}
	}
	return "", false
}

func compareValues(a, b any) int {
	switch av := a.(type) {
	case string:
		if bv, ok := b.(string); ok {
			return cmp.Compare(strings.ToLower(av), strings.ToLower(bv))
		}
	case time.Time:
		if bv, ok := b.(time.Time); ok {
			return av.Compare(bv)
		}
	case bool:
		if bv, ok := b.(bool); ok {
			if av == bv {
				return 0
			}
			if !av {
				return -1
			}
			return 1
		}
	}
	if ai, aok := asInt64(a); aok {
		if bi, bok := asInt64(b); bok {
			return cmp.Compare(ai, bi)
		}
	}
	if af, aok := asFloat64(a); aok {
		if bf, bok := asFloat64(b); bok {
			return cmp.Compare(af, bf)
		}
	}
	return cmp.Compare(stringValue(a), stringValue(b))
}

func asInt64(v any) (int64, bool) {
	switch n := v.(type) {
	case int:
		return int64(n), true
	case int8:
		return int64(n), true
	case int16:
		return int64(n), true
	case int32:
		return int64(n), true
	case int64:
		return n, true
	}
	return 0, false
}

func asFloat64(v any) (float64, bool) {
	if i, ok := asInt64(v); ok {
		return float64(i), true
	}
	switch n := v.(type) {
	case uint:
		return float64(n), true
	case uint8:
		return float64(n), true
	case uint16:
		return float64(n), true
	case uint32:
		return float64(n), true
	case uint64:
		return float64(n), true
	case float32:
		return float64(n), true
	case float64:
		return n, true
	}
	return 0, false
}

func stringValue(v any) string {
	if v == nil {
		return ""
	}
	if s, ok := v.(string); ok {
		return s
	}
	return fmt.Sprint(v)
}

func foldText(s string) string { return strings.ToLower(strings.TrimSpace(s)) }

func toSet(keys []string) map[string]struct{} {
	if len(keys) == 0 {
		return nil
	}
	m := make(map[string]struct{}, len(keys))
	for _, k := range keys {
		m[k] = struct{}{}
	}
	return m
}

func toggleSetKey(set map[string]struct{}, key string) map[string]struct{} {
	next := maps.Clone(set)
	if next == nil {
		next = map[string]struct{}{}
	}
	if _, ok := next[key]; ok {
		delete(next, key)
	} else {
		next[key] = struct{}{}
	}
	return next
}

func cloneBoolPtr(p *bool) *bool {
	if p == nil {
		return nil
	}
	v := *p
	return &v
}

func equalBoolPtr(a, b *bool) bool {
	if a == nil || b == nil {
		return a == b
	}
	return *a == *b
}
