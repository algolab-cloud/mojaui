package ui

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"maps"
	"slices"
	"strconv"

	"github.com/a-h/templ"

	"github.com/algolab-cloud/mojaui/go/moja"
)

// DataTableStreamRow is one row of a streamed DataTable.
type DataTableStreamRow[T any] struct {
	ID    string
	Row   T
	Attrs templ.Attributes
}

// DataTableGroup is passed to DataTableProps.Group to render a group heading.
type DataTableGroup[T any] struct {
	Key   string
	Count *int
	Rows  []T
}

// DataTableEmpty configures the empty state shown when a DataTable has no rows.
type DataTableEmpty struct {
	Title       string
	Description string
	Icon        string
	Action      templ.Component
}

// DataTableCol describes one column of a DataTable.
type DataTableCol[T any] struct {
	Label   string
	SortKey string
	// Field reads the sortable/filterable/editable value of a row.
	Field func(T) any
	// Align: start (default), center or end (end also sets tabular-nums).
	Align string
	// Mobile: title, hidden or empty (field).
	Mobile string
	// Foot is plain text for the column's footer cell; FootContent renders markup instead.
	Foot        string
	FootContent templ.Component
	// Pinned keeps the column at the start during horizontal scrolling.
	Pinned bool
	// Key names the column for OnView, OnFilter and OnEdit; defaults to SortKey.
	Key string
	// Always prevents the Table view menu from hiding the column.
	Always bool
	// Subtotal computes the group row cell from the group's rows.
	Subtotal func(rows []T) string
	// SubtotalForGroup computes the group row cell from the group's rows and key (required with Total).
	SubtotalForGroup func(rows []T, groupKey string) string
	// FilterText adds a text filter input under the heading.
	FilterText bool
	// FilterOptions adds a native select filter under the heading.
	FilterOptions []SelectOption
	// Editable makes the column editable: text, number, select or switch.
	Editable string
	// EditableFunc picks an editor kind per row (or "" for read-only).
	EditableFunc func(T) string
	// Options are the choices for an editable select column.
	Options []SelectOption
	// Width is the initial column width in px from 640px up.
	Width int
	Class string
	// Cell renders the cell content for a row.
	Cell func(T) templ.Component
}

// DataTableProps configures a DataTable.
type DataTableProps[T any] struct {
	ID            string
	Label         string
	Rows          []T
	Stream        bool
	StreamOptions moja.StreamOptions
	StreamRows    []DataTableStreamRow[T]
	Query         *moja.TableQuery
	Total         *int
	RowKey        func(T) string
	RowID         func(T) string
	RowAttrs      func(T) templ.Attributes
	RowClick      func(T) moja.JS
	RowLink       func(T) string
	Patch         func(moja.TableQuery) string
	OnSort        moja.JS
	OnPage        moja.JS
	OnSelect      moja.JS
	OnExpand      moja.JS
	GroupBy       func(T) string
	OnGroup       moja.JS
	GroupCount    func(groupKey string) int
	GroupSticky   bool
	Children      func(T) []T
	OnBranch      moja.JS
	// HideGuides hides the vertical guide lines under open branches.
	HideGuides     bool
	RowPinned      func(T) string
	OnView         moja.JS
	OnExport       moja.JS
	ExportFormats  []string
	OnFilter       moja.JS
	OnEdit         moja.JS
	ApplyDrafts    func(row T, drafts map[string]any) T
	OnSave         moja.JS
	OnDiscard      moja.JS
	Resizable      bool
	OnWindow       moja.JS
	OnOrder        moja.JS
	ColumnsMovable bool
	// More: "", "ready", "loading", "end" or "error".
	More   string
	OnMore moja.JS
	// Variant: "default" or "frame".
	Variant string
	// Size: "default" or "sm".
	Size    string
	Striped bool
	// Lines: "rows", "cells" or "none".
	Lines       string
	ScrollClass string
	Loading     bool
	Error       string
	// HasError shows the default translated error message when Error is empty.
	HasError bool
	OnRetry  moja.JS
	Columns  []DataTableCol[T]
	Group    func(DataTableGroup[T]) templ.Component
	Filters  templ.Component
	Toolbar  templ.Component
	Detail   func(T) templ.Component
	Action   func(T) templ.Component
	Bulk     func(selected []string) templ.Component
	Empty    *DataTableEmpty
	Class    string
	Attrs    templ.Attributes
}

type dataTableStateKind int

const (
	dataTableStateRows dataTableStateKind = iota
	dataTableStateLoading
	dataTableStateError
	dataTableStateEmpty
)

type dataTableColView struct {
	key           string
	dom           string
	label         string
	sortKey       string
	align         string
	role          string // title, hidden, field
	sortable      bool
	last          bool
	pinned        bool
	always        bool
	width         int
	class         string
	foot          string
	footContent   templ.Component
	hasFoot       bool
	hasSubtotal   bool
	filterText    bool
	filterOptions []SelectOption
	hasFilter     bool
	hasEditable   bool
	options       []SelectOption
}

type dataTableViewCol struct {
	col   dataTableColView
	shown bool
}

type dataTableCellView struct {
	col     dataTableColView
	content templ.Component
	kind    string // "", "text", "number", "select", "switch"
	was     string
	text    string
	message string
	unsaved bool
}

type dataTableEntryView struct {
	id         string
	key        string
	depth      int
	parent     string
	hasKids    bool
	branchOpen bool
	leaves     []string
	leavesJSON string
	enter      bool
	pinned     string
	number     int
	selected   bool
	mixed      bool
	open       bool
	unsaved    bool
	rowClass   string
	extraAttrs templ.Attributes
	link       string
	click      moja.JS
	cellClick  moja.JS
	cells      []dataTableCellView
	action     templ.Component
	detail     templ.Component
}

type dataTableGroupRowView struct {
	id         string
	key        string
	title      templ.Component
	count      *int
	open       bool
	leaves     []string
	leavesJSON string
	chosen     int
	subtotals  []string
}

type dataTableSectionView struct {
	id      string
	pinned  string
	group   *dataTableGroupRowView
	entries []dataTableEntryView
	last    bool
}

type dataTableCtx struct {
	id             string
	label          string
	variant        string
	size           string
	lines          string
	striped        bool
	sticky         bool
	scrollClass    string
	state          dataTableStateKind
	stream         bool
	streamAttrs    templ.Attributes
	windowed       bool
	ordered        bool
	columnsMovable bool
	resizable      bool
	fixed          bool
	selectable     bool
	expandable     bool
	grouped        bool
	groupSticky    bool
	tree           bool
	guides         bool
	footed         bool
	paged          bool
	cardTools      bool
	hasAction      bool
	hasFilter      bool
	hasEdit        bool
	hasView        bool
	hasExport      bool
	hasSave        bool
	hasDiscard     bool
	hasRetry       bool
	hasGroup       bool
	hasBranch      bool
	hasMore        bool
	more           string
	loading        bool
	errorMsg       string
	lead           int
	colspan        int
	pinnedCount    int
	unsaved        int
	refused        int
	chosen         string // "none", "some", "all"
	openAll        *bool
	keysJSON       string
	selected       []string
	exportFormats  []string
	query          *moja.TableQuery
	info           moja.PageInfo
	hasInfo        bool
	patch          func(moja.TableQuery) string
	onSort         moja.JS
	onPage         moja.JS
	onSelect       moja.JS
	onExpand       moja.JS
	onGroup        moja.JS
	onBranch       moja.JS
	onView         moja.JS
	onExport       moja.JS
	onFilter       moja.JS
	onEdit         moja.JS
	onSave         moja.JS
	onDiscard      moja.JS
	onMore         moja.JS
	onRetry        moja.JS
	cols           []dataTableColView
	allCols        []dataTableViewCol
	entries        []dataTableEntryView
	sections       []dataTableSectionView
	hookAttrs      templ.Attributes
	listAttrs      templ.Attributes
	toolbar        templ.Component
	filters        templ.Component
	bulk           templ.Component
	empty          *DataTableEmpty
	class          string
	attrs          templ.Attributes
}

// DataTable renders a table with optional sorting, paging, selection, grouping,
// trees, inline editing, column views, resizing, reordering, export and virtual windowing.
func DataTable[T any](p DataTableProps[T]) templ.Component {
	p.Variant = or(p.Variant, "default")
	p.Size = or(p.Size, "default")
	p.Lines = or(p.Lines, "rows")
	if len(p.ExportFormats) == 0 {
		p.ExportFormats = []string{"xlsx", "csv"}
	}

	if err := dataTableCheck(p); err != nil {
		return failed(err)
	}

	var q *moja.TableQuery
	if p.Query != nil {
		qc := *p.Query
		q = &qc
	}

	type indexedCol struct {
		spec DataTableCol[T]
		key  string
		dom  string
	}
	allCols := make([]indexedCol, len(p.Columns))
	allKeys := make([]string, len(p.Columns))
	for i, c := range p.Columns {
		key := or(c.Key, or(c.SortKey, strconv.Itoa(i+1)))
		allCols[i] = indexedCol{spec: c, key: key, dom: dataTableDOM(key)}
		allKeys[i] = key
	}

	byKey := make(map[string]indexedCol, len(allCols))
	for _, c := range allCols {
		byKey[c.key] = c
	}

	// Arrange visible columns according to query.Columns, keeping pinned first.
	arrangedCols := make([]indexedCol, 0, len(allCols))
	if q != nil && len(q.Columns) > 0 {
		var pinnedCols, restCols []indexedCol
		for _, item := range q.Arrange(allKeys) {
			c := byKey[item.Key]
			if item.Shown || c.spec.Always {
				if c.spec.Pinned {
					pinnedCols = append(pinnedCols, c)
				} else {
					restCols = append(restCols, c)
				}
			}
		}
		arrangedCols = append(pinnedCols, restCols...)
		if len(arrangedCols) == 0 && len(allCols) > 0 {
			arrangedCols = append(arrangedCols, allCols[0])
		}
	} else {
		arrangedCols = append(arrangedCols, allCols...)
	}

	// Columns for the Table view menu.
	viewCols := make([]dataTableViewCol, 0, len(allCols))
	if q == nil {
		for _, c := range allCols {
			viewCols = append(viewCols, dataTableViewCol{col: dataTableToColView(c.spec, c.key, c.dom), shown: true})
		}
	} else {
		for _, item := range q.Arrange(allKeys) {
			c := byKey[item.Key]
			viewCols = append(viewCols, dataTableViewCol{
				col:   dataTableToColView(c.spec, c.key, c.dom),
				shown: item.Shown || c.spec.Always,
			})
		}
	}

	// Apply look overrides from query.
	size, lines, striped := p.Size, p.Lines, p.Striped
	if q != nil {
		if q.Size != "" {
			size = q.Size
		}
		if q.Lines != "" {
			lines = q.Lines
		}
		if q.Striped != nil {
			striped = *q.Striped
		}
	}

	// Filter rows when all rows are given.
	allLocal := !p.Stream && q != nil && p.Total == nil
	rows := p.Rows
	if allLocal && len(q.Filters) > 0 {
		fieldMap := make(map[string]func(T) any, len(allCols))
		for _, c := range allCols {
			if c.spec.Field != nil {
				fieldMap[c.key] = c.spec.Field
			}
		}
		rows = moja.TableMatching(*q, rows, func(row T, key string) any {
			if fn, ok := fieldMap[key]; ok {
				return fn(row)
			}
			return nil
		})
	}

	// Split pinned rows.
	var pinnedTop, pinnedBottom []T
	if !p.Stream && (p.RowPinned != nil || (q != nil && dataTableHasPins(q, rows, p.RowKey))) {
		rest := make([]T, 0, len(rows))
		for _, row := range rows {
			place := ""
			if p.RowPinned != nil {
				place = p.RowPinned(row)
			}
			if place == "" && q != nil && p.RowKey != nil {
				place = q.Pinned(p.RowKey(row))
			}
			switch place {
			case "top":
				pinnedTop = append(pinnedTop, row)
			case "bottom":
				pinnedBottom = append(pinnedBottom, row)
			default:
				rest = append(rest, row)
			}
		}
		rows = rest
	}

	var sortVal func(T) any
	if q != nil && q.SortBy != "" {
		for _, c := range allCols {
			if c.spec.SortKey == q.SortBy && c.spec.Field != nil {
				sortVal = c.spec.Field
				break
			}
		}
	}

	var pageRows []T
	var info moja.PageInfo
	hasInfo := false
	switch {
	case p.Stream || q == nil:
		pageRows = rows
		if q != nil {
			total := 0
			if p.Total != nil {
				total = *p.Total
			}
			info = q.PageInfo(total)
			hasInfo = true
		}
	case p.Total != nil:
		pageRows = rows
		info = q.PageInfo(*p.Total)
		hasInfo = true
	case p.GroupBy != nil:
		sorted := moja.TableOrder(*q, rows, sortVal)
		var groupOrder []string
		byGroup := map[string][]T{}
		for _, r := range rows {
			g := p.GroupBy(r)
			if _, ok := byGroup[g]; !ok {
				groupOrder = append(groupOrder, g)
				byGroup[g] = nil
			}
		}
		for _, r := range sorted {
			g := p.GroupBy(r)
			byGroup[g] = append(byGroup[g], r)
		}
		groupedRows := make([]T, 0, len(sorted))
		for _, g := range groupOrder {
			groupedRows = append(groupedRows, byGroup[g]...)
		}
		qNoSort := *q
		qNoSort.SortBy = ""
		pageRows, info = moja.TablePage(qNoSort, groupedRows, nil)
		hasInfo = true
	default:
		pageRows, info = moja.TablePage(*q, rows, sortVal)
		hasInfo = true
	}

	state := dataTableStateRows
	switch {
	case p.Loading:
		state = dataTableStateLoading
	case p.Error != "" || p.HasError:
		state = dataTableStateError
	case p.Stream:
		state = dataTableStateRows
	case len(pageRows) == 0 && len(pinnedTop) == 0 && len(pinnedBottom) == 0:
		state = dataTableStateEmpty
	}

	type rawEntry struct {
		id     string
		key    string
		row    T
		depth  int
		under  []string
		kids   []rawEntry
		leaves []string
		enter  bool
		pinned string
		number int
		attrs  templ.Attributes
	}

	var buildEntry func(row T, depth int, under []string, pinned string) rawEntry
	buildEntry = func(row T, depth int, under []string, pinned string) rawEntry {
		key := p.RowKey(row)
		id := dataTableRowID(p.ID, key)
		if p.RowID != nil {
			id = p.RowID(row)
		}
		var kids []rawEntry
		if p.Children != nil {
			rawKids := p.Children(row)
			if allLocal && q != nil && sortVal != nil {
				rawKids = moja.TableOrder(*q, rawKids, sortVal)
			}
			if len(rawKids) > 0 {
				nextUnder := append([]string{key}, under...)
				kids = make([]rawEntry, len(rawKids))
				for i, child := range rawKids {
					kids[i] = buildEntry(child, depth+1, nextUnder, "")
				}
			}
		}
		var leaves []string
		if len(kids) == 0 {
			leaves = []string{key}
		} else {
			for _, k := range kids {
				leaves = append(leaves, k.leaves...)
			}
		}
		return rawEntry{
			id:     id,
			key:    key,
			row:    row,
			depth:  depth,
			under:  under,
			kids:   kids,
			leaves: leaves,
			pinned: pinned,
		}
	}

	var entries []rawEntry
	if !p.Stream {
		entries = make([]rawEntry, len(pageRows))
		for i, r := range pageRows {
			entries[i] = buildEntry(r, 0, nil, "")
		}
	}

	var topEntries, bottomEntries []rawEntry
	if len(pinnedTop) > 0 {
		list := pinnedTop
		if allLocal && q != nil && sortVal != nil {
			list = moja.TableOrder(*q, list, sortVal)
		}
		topEntries = make([]rawEntry, len(list))
		for i, r := range list {
			topEntries[i] = buildEntry(r, 0, nil, "top")
		}
	}
	if len(pinnedBottom) > 0 {
		list := pinnedBottom
		if allLocal && q != nil && sortVal != nil {
			list = moja.TableOrder(*q, list, sortVal)
		}
		bottomEntries = make([]rawEntry, len(list))
		for i, r := range list {
			bottomEntries[i] = buildEntry(r, 0, nil, "bottom")
		}
	}

	// Keep only existing row keys in selection when all rows were given.
	if q != nil {
		q.Page = info.Page
		if p.Total == nil && !p.Stream {
			var validKeys []string
			if p.Children == nil {
				if len(q.Selected()) > 0 {
					for _, r := range rows {
						validKeys = append(validKeys, p.RowKey(r))
					}
				}
			} else {
				for _, r := range rows {
					validKeys = append(validKeys, buildEntry(r, 0, nil, "").leaves...)
				}
			}
			for _, e := range topEntries {
				validKeys = append(validKeys, e.leaves...)
			}
			for _, e := range bottomEntries {
				validKeys = append(validKeys, e.leaves...)
			}
			kept := q.Keep(validKeys)
			q = &kept
		}
	}

	windowed := !p.OnWindow.IsZero()
	ordered := !p.OnOrder.IsZero()
	selectable := !p.OnSelect.IsZero()
	expandable := p.Detail != nil
	grouped := p.GroupBy != nil && !p.Stream
	hasBranch := !p.OnBranch.IsZero()
	hasGroup := !p.OnGroup.IsZero()
	hasFilter := !p.OnFilter.IsZero()
	hasEdit := !p.OnEdit.IsZero()
	hasView := !p.OnView.IsZero()
	hasExport := !p.OnExport.IsZero()
	pinnedCount := len(topEntries) + len(bottomEntries)

	var keys []string
	for _, e := range topEntries {
		keys = append(keys, e.leaves...)
	}
	for _, e := range entries {
		keys = append(keys, e.leaves...)
	}
	for _, e := range bottomEntries {
		keys = append(keys, e.leaves...)
	}
	if keys == nil {
		keys = []string{}
	}
	keysBytes, _ := json.Marshal(keys)

	var selected []string
	if q != nil {
		selected = q.Selected()
	}

	chosen := "none"
	if q != nil {
		var count, all int
		if windowed {
			count = len(selected)
			all = info.Total + pinnedCount
		} else {
			for _, k := range keys {
				if q.IsSelected(k) {
					count++
				}
			}
			all = len(keys)
		}
		if count > 0 {
			if count >= all {
				chosen = "all"
			} else {
				chosen = "some"
			}
		}
	}

	// Build col views with roles.
	titleIdx := -1
	for i, c := range arrangedCols {
		if c.spec.Mobile == "title" {
			titleIdx = i
			break
		}
	}
	if titleIdx < 0 {
		for i, c := range arrangedCols {
			if c.spec.Mobile != "hidden" {
				titleIdx = i
				break
			}
		}
	}

	cols := make([]dataTableColView, len(arrangedCols))
	footed := false
	hasSortable := false
	for i, c := range arrangedCols {
		cv := dataTableToColView(c.spec, c.key, c.dom)
		switch {
		case i == titleIdx:
			cv.role = "title"
		case c.spec.Mobile == "hidden":
			cv.role = "hidden"
		default:
			cv.role = "field"
		}
		cv.sortable = q != nil && c.spec.SortKey != ""
		if cv.sortable {
			hasSortable = true
		}
		cv.last = i == len(arrangedCols)-1
		if cv.hasFoot {
			footed = true
		}
		cols[i] = cv
	}

	// Parents for tree open_all button.
	var collectParents func(rawEntry) []string
	collectParents = func(e rawEntry) []string {
		if len(e.kids) == 0 {
			return nil
		}
		out := []string{e.key}
		for _, k := range e.kids {
			out = append(out, collectParents(k)...)
		}
		return out
	}
	var parents []string
	if p.Children != nil {
		for _, e := range entries {
			parents = append(parents, collectParents(e)...)
		}
	}

	var openAll *bool
	if hasBranch && len(parents) > 0 {
		allOpen := true
		for _, pk := range parents {
			if q == nil || !q.BranchOpen(pk) {
				allOpen = false
				break
			}
		}
		v := !allOpen
		openAll = &v
	} else if hasGroup && p.GroupBy != nil && len(entries) > 0 {
		allOpen := true
		for _, e := range entries {
			if q == nil || !q.GroupOpen(p.GroupBy(e.row)) {
				allOpen = false
				break
			}
		}
		v := !allOpen
		openAll = &v
	}

	// Unsaved and refused counts.
	unsavedSet := map[string]struct{}{}
	refusedCount := 0
	if q != nil {
		for id, d := range q.Drafts {
			if len(d) > 0 {
				unsavedSet[id] = struct{}{}
			}
		}
		for k := range q.Refused {
			unsavedSet[k.Row] = struct{}{}
		}
		refusedCount = len(q.Refused)
	}

	lead := 0
	if ordered {
		lead++
	}
	if selectable {
		lead++
	}
	if expandable {
		lead++
	}
	colspan := len(cols) + lead
	if p.Action != nil {
		colspan++
	}

	paged := q != nil && !q.HasWindow && q.PageSize > 0 && info.Total > 0
	cardTools := selectable || hasFilter || (hasBranch && len(parents) > 0) || (hasGroup && grouped) || hasSortable
	fixed := p.Resizable || windowed
	sticky := p.ScrollClass != ""

	// Flatten branches.
	var flatten func(rawEntry) []rawEntry
	flatten = func(e rawEntry) []rawEntry {
		if len(e.kids) == 0 {
			return []rawEntry{e}
		}
		if !hasBranch || (q != nil && q.BranchOpen(e.key)) {
			enterBranch := q != nil && q.EnteredKind == "branch" && q.EnteredKey == e.key
			out := []rawEntry{e}
			for _, k := range e.kids {
				k.enter = enterBranch || e.enter
				out = append(out, flatten(k)...)
			}
			return out
		}
		return []rawEntry{e}
	}

	flatEntries := make([]rawEntry, 0, len(entries))
	for _, e := range entries {
		flatEntries = append(flatEntries, flatten(e)...)
	}

	// Assign aria-rowindex when windowed.
	if windowed {
		headRows := 1
		if hasFilter {
			headRows = 2
		}
		from := headRows + 1
		for i := range topEntries {
			topEntries[i].number = from + i
		}
		middle := from + len(topEntries)
		for i := range flatEntries {
			flatEntries[i].number = middle + info.Offset + i
		}
		for i := range bottomEntries {
			bottomEntries[i].number = middle + info.Total + i
		}
	}

	// Convert a rawEntry into a renderable dataTableEntryView.
	renderEntry := func(e rawEntry) dataTableEntryView {
		row := e.row
		if hasEdit && q != nil && p.ApplyDrafts != nil {
			if drafts := q.Drafts[e.key]; len(drafts) > 0 {
				row = p.ApplyDrafts(row, drafts)
			}
		}
		rowClass := ""
		extra := templ.Attributes{}
		if p.RowAttrs != nil {
			for k, v := range p.RowAttrs(row) {
				switch k {
				case "id", "role":
					continue
				case "class":
					if s, ok := v.(string); ok {
						rowClass = moja.CN(rowClass, s)
					}
				default:
					extra[k] = v
				}
			}
		}
		for k, v := range e.attrs {
			extra[k] = v
		}

		chosenLeaves := 0
		if selectable && q != nil {
			for _, lk := range e.leaves {
				if q.IsSelected(lk) {
					chosenLeaves++
				}
			}
		}
		isSelected := chosenLeaves > 0 && chosenLeaves == len(e.leaves)
		isMixed := chosenLeaves > 0 && !isSelected
		isOpen := expandable && q != nil && q.Expanded(e.key)
		isUnsaved := false
		if hasEdit && q != nil {
			_, isUnsaved = unsavedSet[e.key]
		}

		if selectable {
			if isSelected {
				extra["data-state"] = "selected"
			} else {
				delete(extra, "data-state")
			}
		}
		if e.depth > 0 {
			existingStyle := ""
			if s, ok := extra["style"].(string); ok {
				existingStyle = s
			} else if s, ok := extra["style"].(templ.SafeCSS); ok {
				existingStyle = string(s)
			}
			depthPart := "--depth:" + strconv.Itoa(e.depth)
			if existingStyle != "" {
				extra["style"] = templ.SafeCSS(existingStyle + ";" + depthPart)
			} else {
				extra["style"] = templ.SafeCSS(depthPart)
			}
		}
		if isUnsaved {
			extra["data-unsaved"] = true
		}
		if e.number > 0 {
			extra["aria-rowindex"] = strconv.Itoa(e.number)
		}
		if ordered || windowed {
			extra["data-key"] = e.key
			if len(e.under) > 0 {
				extra["data-parent"] = e.under[0]
			}
		}

		link := ""
		if p.RowLink != nil {
			link = p.RowLink(row)
		}
		var click moja.JS
		if p.RowClick != nil {
			click = p.RowClick(row)
		}
		cellClick := click
		if link != "" {
			cellClick = moja.Visit(link)
		}

		var leavesJSON string
		if len(e.kids) > 0 {
			b, _ := json.Marshal(e.leaves)
			leavesJSON = string(b)
		}

		cells := make([]dataTableCellView, len(arrangedCols))
		for i, ac := range arrangedCols {
			cv := cols[i]
			kind := ""
			if ac.spec.EditableFunc != nil {
				kind = ac.spec.EditableFunc(e.row)
			} else {
				kind = ac.spec.Editable
			}
			var content templ.Component
			if ac.spec.Cell != nil {
				content = ac.spec.Cell(row)
			}
			cellView := dataTableCellView{
				col:     cv,
				content: content,
				kind:    kind,
			}
			if kind != "" && q != nil {
				was := ""
				if ac.spec.Field != nil {
					was = dataTableFieldText(ac.spec.Field(e.row))
				}
				drafts := q.Drafts[e.key]
				ref, hasRef := q.Refused[moja.CellKey{Row: e.key, Column: ac.key}]
				text := was
				msg := ""
				cellUnsaved := false
				if hasRef {
					text = ref.Text
					msg = ref.Message
				} else if drafts != nil {
					if dv, ok := drafts[ac.key]; ok {
						text = dataTableFieldText(dv)
						cellUnsaved = true
					}
				}
				cellView.was = was
				cellView.text = text
				cellView.message = msg
				cellView.unsaved = cellUnsaved
			}
			cells[i] = cellView
		}

		var actionComp templ.Component
		if p.Action != nil {
			actionComp = p.Action(row)
		}
		var detailComp templ.Component
		if isOpen && p.Detail != nil {
			detailComp = p.Detail(row)
		}

		parent := ""
		if len(e.under) > 0 {
			parent = e.under[0]
		}
		branchOpen := !hasBranch || (q != nil && q.BranchOpen(e.key))

		return dataTableEntryView{
			id:         e.id,
			key:        e.key,
			depth:      e.depth,
			parent:     parent,
			hasKids:    len(e.kids) > 0,
			branchOpen: branchOpen,
			leaves:     e.leaves,
			leavesJSON: leavesJSON,
			enter:      e.enter,
			pinned:     e.pinned,
			number:     e.number,
			selected:   isSelected,
			mixed:      isMixed,
			open:       isOpen,
			unsaved:    isUnsaved,
			rowClass:   rowClass,
			extraAttrs: extra,
			link:       link,
			click:      click,
			cellClick:  cellClick,
			cells:      cells,
			action:     actionComp,
			detail:     detailComp,
		}
	}

	// Build rendered entries or sections.
	var renderedEntries []dataTableEntryView
	var sections []dataTableSectionView

	if p.Stream {
		renderedEntries = make([]dataTableEntryView, len(p.StreamRows))
		for i, sr := range p.StreamRows {
			renderedEntries[i] = renderEntry(rawEntry{
				id:    sr.ID,
				row:   sr.Row,
				attrs: sr.Attrs,
			})
		}
	} else if grouped || len(topEntries) > 0 || len(bottomEntries) > 0 {
		if len(topEntries) > 0 {
			var topFlat []dataTableEntryView
			for _, te := range topEntries {
				for _, fe := range flatten(te) {
					topFlat = append(topFlat, renderEntry(fe))
				}
			}
			sections = append(sections, dataTableSectionView{
				id:      p.ID + "-pinned-top",
				pinned:  "top",
				entries: topFlat,
			})
		}

		if grouped {
			rowsOf := map[string][]T{}
			if allLocal {
				for _, r := range rows {
					g := p.GroupBy(r)
					rowsOf[g] = append(rowsOf[g], r)
				}
			}
			type groupChunk struct {
				key  string
				list []rawEntry
			}
			var chunks []groupChunk
			for _, fe := range flatEntries {
				if fe.depth == 0 {
					gk := p.GroupBy(fe.row)
					if len(chunks) == 0 || chunks[len(chunks)-1].key != gk {
						chunks = append(chunks, groupChunk{key: gk, list: []rawEntry{fe}})
					} else {
						chunks[len(chunks)-1].list = append(chunks[len(chunks)-1].list, fe)
					}
				} else if len(chunks) > 0 {
					chunks[len(chunks)-1].list = append(chunks[len(chunks)-1].list, fe)
				}
			}

			leadCols := len(arrangedCols)
			for i, ac := range arrangedCols {
				if ac.spec.Subtotal != nil || ac.spec.SubtotalForGroup != nil {
					leadCols = i
					break
				}
			}
			if leadCols < 1 {
				leadCols = 1
			}

			for _, ch := range chunks {
				var tops []rawEntry
				for _, fe := range ch.list {
					if fe.depth == 0 {
						tops = append(tops, fe)
					}
				}
				gRows := rowsOf[ch.key]
				if gRows == nil {
					gRows = make([]T, len(tops))
					for i, t := range tops {
						gRows[i] = t.row
					}
				}
				isOpen := !hasGroup || (q != nil && q.GroupOpen(ch.key))
				enterGroup := isOpen && q != nil && q.EnteredKind == "group" && q.EnteredKey == ch.key

				var count *int
				switch {
				case p.GroupCount != nil:
					c := p.GroupCount(ch.key)
					count = &c
				case allLocal:
					c := len(gRows)
					count = &c
				case p.Total != nil:
					count = nil
				default:
					c := len(gRows)
					count = &c
				}

				var gLeaves []string
				if allLocal {
					for _, r := range gRows {
						gLeaves = append(gLeaves, buildEntry(r, 0, nil, "").leaves...)
					}
				} else {
					for _, t := range tops {
						gLeaves = append(gLeaves, t.leaves...)
					}
				}
				if gLeaves == nil {
					gLeaves = []string{}
				}
				gLeavesJSON, _ := json.Marshal(gLeaves)

				gChosen := 0
				if selectable && q != nil {
					for _, lk := range gLeaves {
						if q.IsSelected(lk) {
							gChosen++
						}
					}
				}

				var subtotals []string
				if leadCols < len(arrangedCols) {
					subtotals = make([]string, len(arrangedCols)-leadCols)
					for i, ac := range arrangedCols[leadCols:] {
						if ac.spec.SubtotalForGroup != nil {
							subtotals[i] = ac.spec.SubtotalForGroup(gRows, ch.key)
						} else if ac.spec.Subtotal != nil {
							subtotals[i] = ac.spec.Subtotal(gRows)
						}
					}
				}

				var titleComp templ.Component
				if p.Group != nil {
					titleComp = p.Group(DataTableGroup[T]{Key: ch.key, Count: count, Rows: gRows})
				}

				var secEntries []dataTableEntryView
				if isOpen {
					secEntries = make([]dataTableEntryView, len(ch.list))
					for i, fe := range ch.list {
						fe.enter = enterGroup || fe.enter
						secEntries[i] = renderEntry(fe)
					}
				}

				gid := p.ID + "-group-" + dataTableDOM(ch.key)
				sections = append(sections, dataTableSectionView{
					id:      gid,
					entries: secEntries,
					group: &dataTableGroupRowView{
						id:         gid,
						key:        ch.key,
						title:      titleComp,
						count:      count,
						open:       isOpen,
						leaves:     gLeaves,
						leavesJSON: string(gLeavesJSON),
						chosen:     gChosen,
						subtotals:  subtotals,
					},
				})
			}
		} else if len(flatEntries) > 0 {
			middleEntries := make([]dataTableEntryView, len(flatEntries))
			for i, fe := range flatEntries {
				middleEntries[i] = renderEntry(fe)
			}
			sections = append(sections, dataTableSectionView{
				id:      p.ID + "-rows",
				entries: middleEntries,
			})
		}

		if len(bottomEntries) > 0 {
			var botFlat []dataTableEntryView
			for _, be := range bottomEntries {
				for _, fe := range flatten(be) {
					botFlat = append(botFlat, renderEntry(fe))
				}
			}
			sections = append(sections, dataTableSectionView{
				id:      p.ID + "-pinned-bottom",
				pinned:  "bottom",
				entries: botFlat,
			})
		}

		if len(sections) > 0 {
			sections[len(sections)-1].last = true
		}
	} else {
		renderedEntries = make([]dataTableEntryView, len(flatEntries))
		for i, fe := range flatEntries {
			renderedEntries[i] = renderEntry(fe)
		}
	}

	// Hook attributes.
	hookAttrs := templ.Attributes{}
	needsHook := p.Resizable || hasView || hasExport || hasEdit || !p.OnMore.IsZero() || windowed || ordered
	if needsHook {
		hookAttrs["phx-hook"] = ".DataTable"
		if hasEdit {
			hookAttrs["data-edit"] = p.OnEdit.String()
		}
		if (p.Resizable || p.ColumnsMovable) && hasView {
			hookAttrs["data-view"] = p.OnView.String()
		}
		if windowed {
			hookAttrs["data-window"] = p.OnWindow.String()
		}
		if ordered {
			hookAttrs["data-order"] = p.OnOrder.String()
		}
		if p.ColumnsMovable {
			orderList := make([]moja.ColumnOrder, len(viewCols))
			for i, vc := range viewCols {
				orderList[i] = moja.ColumnOrder{Key: vc.col.key, Shown: vc.shown}
			}
			hookAttrs["data-columns"] = moja.ColumnsText(orderList)
		}
		if windowed && p.Resizable {
			hookAttrs["data-resizable"] = true
		}
		if p.Resizable || windowed {
			wMap := map[string]int{}
			for _, c := range cols {
				if c.width > 0 {
					wMap[c.key] = c.width
				}
			}
			if q != nil {
				maps.Copy(wMap, q.Widths)
			}
			wb, _ := json.Marshal(wMap)
			hookAttrs["data-widths"] = string(wb)
		}
	}

	// List attributes for windowed or ordered body.
	listAttrs := templ.Attributes{}
	if ordered || windowed {
		flat := hasInfo && p.GroupBy == nil
		if flat {
			listAttrs["data-base"] = strconv.Itoa(info.Offset)
			listAttrs["data-total"] = strconv.Itoa(info.Total)
		}
		if windowed {
			listAttrs["data-window"] = true
			listAttrs["data-count"] = strconv.Itoa(len(flatEntries))
			listAttrs["data-at"] = strconv.Itoa(q.WindowStart)
			listAttrs["data-moves"] = strconv.Itoa(q.WindowMoves)
		}
	}

	var bulkComp templ.Component
	if p.Bulk != nil && len(selected) > 0 {
		bulkComp = p.Bulk(selected)
	}

	var streamAttrs templ.Attributes
	if p.Stream {
		streamAttrs = moja.Stream(p.StreamOptions)
	}

	dt := dataTableCtx{
		id:             p.ID,
		label:          p.Label,
		variant:        p.Variant,
		size:           size,
		lines:          lines,
		striped:        striped,
		sticky:         sticky,
		scrollClass:    p.ScrollClass,
		state:          state,
		stream:         p.Stream,
		streamAttrs:    streamAttrs,
		windowed:       windowed,
		ordered:        ordered,
		columnsMovable: p.ColumnsMovable,
		resizable:      p.Resizable,
		fixed:          fixed,
		selectable:     selectable,
		expandable:     expandable,
		grouped:        grouped,
		groupSticky:    p.GroupSticky,
		tree:           p.Children != nil,
		guides:         !p.HideGuides,
		footed:         footed,
		paged:          paged,
		cardTools:      cardTools,
		hasAction:      p.Action != nil,
		hasFilter:      hasFilter,
		hasEdit:        hasEdit,
		hasView:        hasView,
		hasExport:      hasExport,
		hasSave:        !p.OnSave.IsZero(),
		hasDiscard:     !p.OnDiscard.IsZero(),
		hasRetry:       !p.OnRetry.IsZero(),
		hasGroup:       hasGroup,
		hasBranch:      hasBranch,
		hasMore:        p.More != "",
		more:           p.More,
		loading:        p.Loading,
		errorMsg:       p.Error,
		lead:           lead,
		colspan:        colspan,
		pinnedCount:    pinnedCount,
		unsaved:        len(unsavedSet),
		refused:        refusedCount,
		chosen:         chosen,
		openAll:        openAll,
		keysJSON:       string(keysBytes),
		selected:       selected,
		exportFormats:  p.ExportFormats,
		query:          q,
		info:           info,
		hasInfo:        hasInfo,
		patch:          p.Patch,
		onSort:         p.OnSort,
		onPage:         p.OnPage,
		onSelect:       p.OnSelect,
		onExpand:       p.OnExpand,
		onGroup:        p.OnGroup,
		onBranch:       p.OnBranch,
		onView:         p.OnView,
		onExport:       p.OnExport,
		onFilter:       p.OnFilter,
		onEdit:         p.OnEdit,
		onSave:         p.OnSave,
		onDiscard:      p.OnDiscard,
		onMore:         p.OnMore,
		onRetry:        p.OnRetry,
		cols:           cols,
		allCols:        viewCols,
		entries:        renderedEntries,
		sections:       sections,
		hookAttrs:      hookAttrs,
		listAttrs:      listAttrs,
		toolbar:        p.Toolbar,
		filters:        p.Filters,
		bulk:           bulkComp,
		empty:          p.Empty,
		class:          p.Class,
		attrs:          p.Attrs,
	}

	return dataTableView(dt)
}

func dataTableCheck[T any](p DataTableProps[T]) error {
	if p.ID == "" {
		return errors.New("DataTable: needs an ID")
	}
	if p.Label == "" {
		return fmt.Errorf("DataTable %q: needs a Label", p.ID)
	}
	if len(p.Columns) == 0 {
		return fmt.Errorf("DataTable %q: needs at least one column", p.ID)
	}
	if !slices.Contains([]string{"default", "frame"}, p.Variant) {
		return fmt.Errorf("DataTable %q: invalid Variant %q (allowed: default, frame)", p.ID, p.Variant)
	}
	if !slices.Contains([]string{"default", "sm"}, p.Size) {
		return fmt.Errorf("DataTable %q: invalid Size %q (allowed: default, sm)", p.ID, p.Size)
	}
	if !slices.Contains([]string{"rows", "cells", "none"}, p.Lines) {
		return fmt.Errorf("DataTable %q: invalid Lines %q (allowed: rows, cells, none)", p.ID, p.Lines)
	}
	if p.More != "" && !slices.Contains([]string{"ready", "loading", "end", "error"}, p.More) {
		return fmt.Errorf("DataTable %q: invalid More %q (allowed: ready, loading, end, error)", p.ID, p.More)
	}
	for _, c := range p.Columns {
		if c.Label == "" {
			return fmt.Errorf("DataTable %q: every column needs a Label", p.ID)
		}
		if c.Align != "" && !slices.Contains([]string{"start", "center", "end"}, c.Align) {
			return fmt.Errorf("DataTable %q: column %q invalid Align %q (allowed: start, center, end)", p.ID, c.Label, c.Align)
		}
		if c.Mobile != "" && !slices.Contains([]string{"title", "hidden"}, c.Mobile) {
			return fmt.Errorf("DataTable %q: column %q invalid Mobile %q (allowed: title, hidden)", p.ID, c.Label, c.Mobile)
		}
	}
	if !p.Stream && len(p.Rows) > 0 && p.RowKey == nil {
		return fmt.Errorf("DataTable %q: needs RowKey", p.ID)
	}

	var msg string
	switch {
	case !p.OnSelect.IsZero() && p.Query == nil:
		msg = "`on_select` needs a `query`, which holds the selection"
	case p.RowLink != nil && p.RowClick != nil:
		msg = "give `row_link` or `row_click`, not both"
	case p.Detail != nil && (p.Query == nil || p.OnExpand.IsZero()):
		msg = "`:detail` needs `on_expand` and a `query`, which holds the open rows"
	case p.Stream && p.Detail != nil:
		msg = "a row of a stream has no `:detail`: a stream holds one element for each row"
	case p.Stream && !p.OnSelect.IsZero():
		msg = "a stream has no selection: the table cannot read its rows, so it cannot tell which keys exist"
	case p.Stream && p.RowID != nil:
		msg = "a stream gives every row its own id, so `row_id` is not used"
	case p.Stream && p.Query != nil && p.Total == nil:
		msg = "a stream is not sorted or paged by the table: give `total` and sort and page it yourself, or leave out `query`"
	case p.Stream && p.Children != nil:
		msg = "a row of a stream has no `children`: a stream holds one element for each row"
	case p.Stream && p.GroupBy != nil:
		msg = "a stream has no groups: the table cannot read its rows"
	case p.Stream && (!p.OnView.IsZero() || !p.OnEdit.IsZero() || p.RowPinned != nil):
		msg = "a stream draws a row once, so it has no `on_view`, `on_edit` or pinned rows"
	case p.Stream && (!p.OnOrder.IsZero() || !p.OnWindow.IsZero()):
		msg = "a stream has no `on_order` or `on_window`: the table does not know where its rows stand"
	case !p.OnWindow.IsZero() && (p.ScrollClass == "" || p.Query == nil || !p.Query.HasWindow):
		msg = "`on_window` needs a `scroll_class` and a `query` with a `:window`, as in `TableQuery.new(window: 40)`"
	case p.OnWindow.IsZero() && p.Query != nil && p.Query.HasWindow:
		msg = "a `query` with a `:window` needs `on_window`, or the other rows are never reached"
	case !p.OnWindow.IsZero() && (p.GroupBy != nil || p.Children != nil || p.Detail != nil):
		msg = "a window needs rows of one height, so it has no groups, `children` or `:detail`"
	case p.ColumnsMovable && p.OnView.IsZero():
		msg = "`columns_movable` needs `on_view`, which holds the order of the columns"
	case p.Query == nil && (!p.OnGroup.IsZero() || !p.OnBranch.IsZero() || !p.OnView.IsZero() || !p.OnFilter.IsZero() || !p.OnEdit.IsZero()):
		msg = "`on_group`, `on_branch`, `on_view`, `on_filter` and `on_edit` need a `query`, which holds their state"
	case p.Total != nil && p.GroupBy != nil && slices.ContainsFunc(p.Columns, func(c DataTableCol[T]) bool { return c.Subtotal != nil }):
		msg = "with `total` the table sees one page, so a `subtotal` of its rows would be wrong: take the group's key as a second argument"
	case slices.ContainsFunc(p.Columns, func(c DataTableCol[T]) bool { return c.Editable != "" || c.EditableFunc != nil }) && p.OnEdit.IsZero():
		msg = "an `editable` column needs `on_edit`"
	case slices.ContainsFunc(p.Columns, func(c DataTableCol[T]) bool {
		return (c.Editable != "" || c.EditableFunc != nil) && c.Key == "" && c.SortKey == ""
	}):
		msg = "an `editable` column needs a `key`, the name of its value in the row"
	case (p.More == "ready" || p.More == "error") && p.OnMore.IsZero():
		msg = "`more` needs `on_more`, the event that brings the rows"
	}
	if msg != "" {
		return fmt.Errorf("DataTable %q: %s", p.ID, msg)
	}
	return nil
}

func dataTableToColView[T any](c DataTableCol[T], key, dom string) dataTableColView {
	return dataTableColView{
		key:           key,
		dom:           dom,
		label:         c.Label,
		sortKey:       c.SortKey,
		align:         c.Align,
		pinned:        c.Pinned,
		always:        c.Always,
		width:         c.Width,
		class:         c.Class,
		foot:          c.Foot,
		footContent:   c.FootContent,
		hasFoot:       c.Foot != "" || c.FootContent != nil,
		hasSubtotal:   c.Subtotal != nil || c.SubtotalForGroup != nil,
		filterText:    c.FilterText,
		filterOptions: c.FilterOptions,
		hasFilter:     c.FilterText || len(c.FilterOptions) > 0,
		hasEditable:   c.Editable != "" || c.EditableFunc != nil,
		options:       c.Options,
	}
}

func dataTableHasPins[T any](q *moja.TableQuery, rows []T, rowKey func(T) string) bool {
	if q == nil || rowKey == nil {
		return false
	}
	for _, r := range rows {
		if q.Pinned(rowKey(r)) != "" {
			return true
		}
	}
	return false
}

func dataTableSafeID(s string) bool {
	if s == "" {
		return false
	}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-') {
			return false
		}
	}
	return true
}

func dataTableDOM(key string) string {
	if dataTableSafeID(key) {
		return key
	}
	return moja.Hash(key)
}

func dataTableRowID(tableID, key string) string {
	if dataTableSafeID(key) {
		return tableID + "-row-" + key
	}
	return tableID + "-row-" + moja.Hash(key)
}

func dataTableFieldText(v any) string {
	if v == nil {
		return ""
	}
	switch x := v.(type) {
	case string:
		return x
	case bool:
		return strconv.FormatBool(x)
	case int:
		return strconv.Itoa(x)
	case int64:
		return strconv.FormatInt(x, 10)
	case float64:
		return decimal(x)
	default:
		return fmt.Sprint(x)
	}
}

func dataTableWidth(q *moja.TableQuery, col dataTableColView) int {
	if q != nil {
		if w, ok := q.Widths[col.key]; ok && w > 0 {
			return w
		}
	}
	return col.width
}

func dataTableWidthStyle(q *moja.TableQuery, col dataTableColView) templ.SafeCSS {
	if w := dataTableWidth(q, col); w > 0 {
		return templ.SafeCSS("--w:" + strconv.Itoa(w) + "px")
	}
	return ""
}

func dataTableBar(variant string) string {
	if variant == "frame" {
		return "sm:px-3 sm:py-2"
	}
	return ""
}

func dataTableSurface(variant string) string {
	if variant == "frame" {
		return "sm:bg-card"
	}
	return "sm:bg-background"
}

func dataTableTint(variant string) string {
	if variant == "frame" {
		return "sm:bg-[color-mix(in_oklab,var(--muted)_60%,var(--card))]"
	}
	return "sm:bg-[color-mix(in_oklab,var(--muted)_60%,var(--background))]"
}

func dataTableCellClass(dt dataTableCtx) string {
	return moja.CN(
		when(dt.size == "sm", "sm:py-1"),
		when(dt.lines == "cells", "sm:not-last:border-e"),
	)
}

func dataTableHeadClass(dt dataTableCtx) string {
	return moja.CN(
		when(dt.size == "sm", "sm:h-8"),
		when(dt.lines == "cells", "sm:not-last:border-e"),
		when(dt.variant == "frame", "text-muted-foreground"),
		when(dt.sticky, "sm:sticky sm:top-0 sm:z-10 sm:after:absolute sm:after:inset-x-0 sm:after:bottom-0 sm:after:h-px sm:after:bg-border "+dataTableSurface(dt.variant)),
	)
}

func dataTablePinnedCellClass(dt dataTableCtx) string {
	mix := "[--row-tint:color-mix(in_oklab,var(--muted)_50%,var(--background))]"
	if dt.variant == "frame" {
		mix = "[--row-tint:color-mix(in_oklab,var(--muted)_50%,var(--card))]"
	}
	stripedRule := "sm:[tr:nth-child(even_of_:not([data-detail],[data-empty]))>&]:bg-(--row-tint)"
	if dt.grouped {
		stripedRule = "sm:[tr:nth-child(odd_of_:not([data-detail]))>&]:bg-(--row-tint)"
	}
	return moja.CN(
		"sm:sticky sm:start-0 sm:z-1",
		dataTableSurface(dt.variant),
		mix,
		when(dt.striped, stripedRule),
		"sm:[tr:hover>&]:bg-(--row-tint) sm:[tr:has([aria-expanded=true])>&]:bg-(--row-tint)",
		"sm:[tr[data-state=selected]>&]:bg-muted",
	)
}

func dataTableUnderHead(dt dataTableCtx) string {
	switch {
	case dt.size == "sm" && dt.hasFilter:
		return "sm:top-20"
	case dt.size == "sm":
		return "sm:top-8"
	case dt.hasFilter:
		return "sm:top-22"
	default:
		return "sm:top-10"
	}
}

func dataTablePinnedPlace(place string, dt dataTableCtx) string {
	if place == "top" {
		return moja.CN("sm:sticky sm:z-6 sm:shadow-[0_1px_0_var(--border)]", dataTableUnderHead(dt))
	}
	return "sm:sticky sm:bottom-0 sm:z-6 sm:shadow-[0_-1px_0_var(--border)]"
}

func dataTableUnsavedRowClass(dt dataTableCtx) string {
	firstPinned := !dt.ordered && !dt.selectable && !dt.expandable && len(dt.cols) > 0 && dt.cols[0].pinned
	return moja.CN(
		"sm:[&>td:first-child]:before:absolute sm:[&>td:first-child]:before:inset-y-0 sm:[&>td:first-child]:before:start-0 sm:[&>td:first-child]:before:w-0.5 sm:[&>td:first-child]:before:bg-primary sm:[&>td:first-child]:before:content-['']",
		when(!firstPinned, "sm:[&>td:first-child]:relative"),
		"max-sm:border-s-2 max-sm:border-s-primary",
	)
}

func dataTableAlignClass(align string) string {
	switch align {
	case "end":
		return "text-end"
	case "center":
		return "text-center"
	default:
		return ""
	}
}

func dataTableCardCellClass(role string) string {
	switch role {
	case "title":
		return "max-sm:order-2 max-sm:flex-1 max-sm:font-medium"
	case "hidden":
		return "max-sm:hidden"
	default:
		return "max-sm:order-4 max-sm:flex max-sm:basis-full max-sm:justify-between max-sm:gap-4"
	}
}

func dataTableAriaSort(q *moja.TableQuery, key string) string {
	if q != nil && q.SortBy == key {
		if q.SortDir == "desc" {
			return "descending"
		}
		return "ascending"
	}
	return "none"
}

func dataTableSortIcon(q *moja.TableQuery, key string) string {
	if q != nil && q.SortBy == key {
		if q.SortDir == "desc" {
			return "arrow-down"
		}
		return "arrow-up"
	}
	return "arrow-up-down"
}

func dataTableSkeletonRows(q *moja.TableQuery) int {
	n := 5
	if q != nil && q.PageSize > 0 {
		n = q.PageSize
	}
	if n > 10 {
		return 10
	}
	return n
}

func dataTableSelectedText(ctx context.Context, selected []string) string {
	n := len(selected)
	return moja.TN(ctx, "1 row selected", "%{count} rows selected", n, "count", n)
}

func dataTableSelectAllText(ctx context.Context, windowed bool) string {
	if windowed {
		return moja.T(ctx, "Select all rows")
	}
	return moja.T(ctx, "Select all on this page")
}

func dataTableMoreText(ctx context.Context, more string) string {
	switch more {
	case "loading":
		return moja.T(ctx, "Loading more rows")
	case "end":
		return moja.T(ctx, "No more rows")
	case "error":
		return moja.T(ctx, "The next rows did not load.")
	default:
		return ""
	}
}

func dataTableUnsavedText(ctx context.Context, count int) string {
	return moja.TN(ctx, "1 row not saved", "%{count} rows not saved", count, "count", count)
}

func dataTableRefusedText(ctx context.Context, count int) string {
	return moja.TN(ctx, "1 value to correct", "%{count} values to correct", count, "count", count)
}

func dataTableMoveTextsJSON(ctx context.Context) string {
	b, _ := json.Marshal(map[string]string{
		"lifted":   moja.T(ctx, "%{label} picked up. Position %{position} of %{count}.", "label", "{label}", "position", "{position}", "count", "{count}"),
		"moved":    moja.T(ctx, "Position %{position} of %{count}.", "label", "{label}", "position", "{position}", "count", "{count}"),
		"dropped":  moja.T(ctx, "%{label} moved to position %{position} of %{count}.", "label", "{label}", "position", "{position}", "count", "{count}"),
		"same":     moja.T(ctx, "%{label} put down in the same place.", "label", "{label}", "position", "{position}", "count", "{count}"),
		"canceled": moja.T(ctx, "%{label} is back in its place.", "label", "{label}", "position", "{position}", "count", "{count}"),
		"refused":  moja.T(ctx, "%{label} was not moved.", "label", "{label}", "position", "{position}", "count", "{count}"),
		"gone":     moja.T(ctx, "%{label} is no longer here.", "label", "{label}", "position", "{position}", "count", "{count}"),
	})
	return string(b)
}

func dataTableHeadRows(hasFilter bool) int {
	if hasFilter {
		return 2
	}
	return 1
}

func dataTableTableAttrs(dt dataTableCtx) templ.Attributes {
	attrs := templ.Attributes{
		"id":         dt.id + "-table",
		"role":       "table",
		"aria-label": dt.label,
	}
	if dt.windowed {
		attrs["aria-rowcount"] = strconv.Itoa(dt.info.Total + dt.pinnedCount + dataTableHeadRows(dt.hasFilter))
	}
	if dt.loading {
		attrs["aria-busy"] = "true"
	}
	return attrs
}

func dataTableScrollContainerClass(dt dataTableCtx) string {
	if dt.scrollClass == "" {
		return ""
	}
	if dt.windowed {
		return moja.CN(dt.scrollClass, "overflow-y-auto", "[overflow-anchor:none] focus-visible:-outline-offset-2")
	}
	return moja.CN(dt.scrollClass, "overflow-y-auto", "max-sm:max-h-none")
}

func dataTableRootAttrs(dt dataTableCtx) templ.Attributes {
	return moja.Attrs(dt.hookAttrs, dt.attrs)
}

func dataTableFilterValue(q *moja.TableQuery, key string) string {
	if q == nil {
		return ""
	}
	if f, ok := q.Filters[key]; ok {
		return f.Value
	}
	return ""
}

func dataTableShowColumns(layout []moja.ColumnOrder, index int, shown bool) string {
	next := slices.Clone(layout)
	next[index].Shown = shown
	return moja.ColumnsText(next)
}

func dataTableMoveColumn(layout []moja.ColumnOrder, index, step int) string {
	target := index + step
	if target < 0 || target >= len(layout) {
		return ""
	}
	one := layout[index]
	rest := make([]moja.ColumnOrder, 0, len(layout)-1)
	rest = append(rest, layout[:index]...)
	rest = append(rest, layout[index+1:]...)
	out := make([]moja.ColumnOrder, 0, len(layout))
	out = append(out, rest[:target]...)
	out = append(out, one)
	out = append(out, rest[target:]...)
	return moja.ColumnsText(out)
}

func dataTableMoveColumnLabel(ctx context.Context, step int, column string) string {
	if step < 0 {
		return moja.T(ctx, "Move %{column} earlier", "column", column)
	}
	return moja.T(ctx, "Move %{column} later", "column", column)
}

func dataTableWindowRowH(size string) templ.SafeCSS {
	if size == "sm" {
		return "--row-h:32px"
	}
	return "--row-h:40px"
}

const dataTableToggleClass = "relative z-1 inline-flex size-6 shrink-0 items-center justify-center rounded-sm text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground max-sm:size-8"
const dataTableControlClass = "rounded-sm text-start underline-offset-4 after:absolute after:inset-0 hover:underline"
