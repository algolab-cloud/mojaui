package moja

import (
	"errors"
	"maps"
	"net/url"
	"slices"
	"strconv"
	"strings"
	"testing"
	"time"
)

type tqRow struct {
	ID   int
	Name *string
	On   time.Time
	N    int
	Paid bool
}

func strPtr(s string) *string { return &s }

func tqRowValue(key string) func(tqRow) any {
	return func(r tqRow) any {
		switch key {
		case "id":
			return r.ID
		case "name":
			if r.Name == nil {
				return nil
			}
			return *r.Name
		case "on":
			return r.On
		case "n":
			return r.N
		case "paid":
			return r.Paid
		}
		return nil
	}
}

func tqIDs(q TableQuery, rows []tqRow, val func(tqRow) any) []int {
	page, _ := TablePage(q, rows, val)
	out := make([]int, len(page))
	for i, r := range page {
		out[i] = r.ID
	}
	return out
}

func TestTableQuerySortAndSortKeys(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Page: 3}).Sort(url.Values{"key": {"name"}})
	if q.SortBy != "name" || q.SortDir != "asc" || q.Page != 1 {
		t.Fatalf("first sort: %+v", q)
	}
	q = q.GoToPage(2).SortKey("name")
	if q.SortDir != "desc" || q.Page != 1 {
		t.Fatalf("flip to desc: %+v", q)
	}
	if q2 := q.SortKey("name"); q2.SortDir != "asc" {
		t.Fatalf("flip back to asc: %+v", q2)
	}
	if q3 := q.SortKey("age"); q3.SortBy != "age" || q3.SortDir != "asc" {
		t.Fatalf("new column: %+v", q3)
	}

	restricted := NewTableQuery(TableQueryOptions{SortKeys: []string{"name"}})
	if got := restricted.SortKey("password"); got.SortBy != "" {
		t.Fatalf("disallowed sort key accepted: %q", got.SortBy)
	}
	if got := restricted.PutParams(url.Values{"sort": {"password"}}); got.SortBy != "" {
		t.Fatalf("disallowed URL sort accepted: %q", got.SortBy)
	}
	if got := restricted.Sort(url.Values{"key": {"name", "other"}}); got.SortBy != "" {
		t.Fatalf("multi-value sort key accepted: %q", got.SortBy)
	}
}

func TestTableQueryPaginate(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Page: 2})
	if got := q.Paginate(url.Values{"page": {"4"}}).Page; got != 4 {
		t.Fatalf("page 4: got %d", got)
	}
	for _, bad := range []string{"0", "-1", "x", "2x", ""} {
		if got := q.Paginate(url.Values{"page": {bad}}).Page; got != 2 {
			t.Errorf("bad page %q changed page to %d", bad, got)
		}
	}
}

func TestTableQuerySelectAndKeep(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Selected: []string{"9"}}).Select(url.Values{"id": {"1"}})
	if !slices.Equal(q.Selected(), []string{"1", "9"}) || !q.IsSelected("1") {
		t.Fatalf("select one: %v", q.Selected())
	}

	all := q.Select(url.Values{"ids": {`["1","2"]`}})
	if !slices.Equal(all.Selected(), []string{"1", "2", "9"}) {
		t.Fatalf("select page JSON: %v", all.Selected())
	}
	if got := all.Select(url.Values{"ids": {"1", "2"}}).Selected(); !slices.Equal(got, []string{"9"}) {
		t.Fatalf("unselect page slice: %v", got)
	}
	if got := all.Select(url.Values{"none": {"true"}}).Selected(); len(got) != 0 {
		t.Fatalf("clear selection: %v", got)
	}
	for _, bad := range []string{"{", "3", `[{"a":1}]`} {
		if got := q.Select(url.Values{"ids": {bad}}).Selected(); !slices.Equal(got, q.Selected()) {
			t.Errorf("bad ids %q changed selection to %v", bad, got)
		}
	}

	// Keep drops deleted or filtered-out keys.
	q2 := NewTableQuery(TableQueryOptions{Selected: []string{"1", "2", "99"}})
	if got := q2.Keep([]string{"1", "2", "3"}).Selected(); !slices.Equal(got, []string{"1", "2"}) {
		t.Fatalf("keep: %v", got)
	}
	if got := q2.Keep(nil).Selected(); len(got) != 0 {
		t.Fatalf("keep empty: %v", got)
	}
	if !slices.Equal(q2.Selected(), []string{"1", "2", "99"}) {
		t.Fatal("keep mutated original")
	}
}

func TestTableQueryExpand(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Expanded: []string{"1"}, Selected: []string{"2"}})
	if !q.Expanded("1") || q.Expanded("2") {
		t.Fatal("initial expanded")
	}
	both := q.Expand(url.Values{"id": {"2"}})
	if !both.Expanded("1") || !both.Expanded("2") {
		t.Fatal("both expanded")
	}
	if both.Expand(url.Values{"id": {"1"}}).Expanded("1") {
		t.Fatal("collapse 1 failed")
	}
	if !slices.Equal(both.Selected(), []string{"2"}) {
		t.Fatal("expand touched selection")
	}
	if !q.Expand(url.Values{}).Expanded("1") {
		t.Fatal("empty expand params mutated")
	}
}

func TestTableQueryURLParams(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Selected: []string{"1"}})
	if len(q.ToParams()) != 0 {
		t.Fatalf("default params not empty: %v", q.ToParams())
	}

	changed := q.SortKey("n").SortKey("n").GoToPage(3)
	params := changed.ToParams()
	want := url.Values{"sort": {"n"}, "dir": {"desc"}, "page": {"3"}}
	if params.Encode() != want.Encode() {
		t.Fatalf("ToParams = %v, want %v", params, want)
	}
	restored := q.PutParams(params)
	if restored.SortBy != "n" || restored.SortDir != "desc" || restored.Page != 3 || !restored.IsSelected("1") {
		t.Fatalf("PutParams = %+v", restored)
	}
	if changed.PutParams(url.Values{}).Page != 1 {
		t.Fatal("empty URL did not reset page to 1")
	}

	// Without sort in URL, PutParams restores NewTableQuery's default sort.
	withDefault := NewTableQuery(TableQueryOptions{SortBy: "name", SortDir: "desc", Selected: []string{"1"}})
	back := withDefault.SortKey("n").PutParams(url.Values{})
	if back.SortBy != "name" || back.SortDir != "desc" || !back.IsSelected("1") {
		t.Fatalf("back to default sort: %+v", back)
	}
}

func TestTableQueryPageInfoAndPage(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Page: 9, PageSize: 10})
	got := q.PageInfo(42)
	want := PageInfo{Page: 5, PageCount: 5, PageSize: 10, Offset: 40, First: 41, Last: 42, Total: 42}
	if got != want {
		t.Fatalf("PageInfo(42) = %+v, want %+v", got, want)
	}
	if z := q.PageInfo(0); z.Page != 1 || z.PageCount != 1 || z.First != 0 || z.Last != 0 {
		t.Fatalf("PageInfo(0) = %+v", z)
	}
	if all := NewTableQuery(TableQueryOptions{}).PageInfo(42); all.PageCount != 1 || all.Last != 42 {
		t.Fatalf("unpaged PageInfo(42) = %+v", all)
	}

	rows := []tqRow{
		{ID: 1, Name: strPtr("bob"), On: date(2026, 2, 1), N: 10},
		{ID: 2, Name: strPtr("Amy"), On: date(2025, 12, 31), N: 9},
		{ID: 3, Name: nil, On: date(2026, 1, 15), N: 10},
	}
	by := func(key, dir string) TableQuery {
		return NewTableQuery(TableQueryOptions{SortBy: key, SortDir: dir})
	}
	if !slices.Equal(tqIDs(by("name", "asc"), rows, tqRowValue("name")), []int{2, 1, 3}) {
		t.Fatalf("name asc: %v", tqIDs(by("name", "asc"), rows, tqRowValue("name")))
	}
	if !slices.Equal(tqIDs(by("name", "desc"), rows, tqRowValue("name")), []int{1, 2, 3}) {
		t.Fatalf("name desc: %v", tqIDs(by("name", "desc"), rows, tqRowValue("name")))
	}
	if !slices.Equal(tqIDs(by("on", "asc"), rows, tqRowValue("on")), []int{2, 3, 1}) {
		t.Fatalf("date asc: %v", tqIDs(by("on", "asc"), rows, tqRowValue("on")))
	}
	if !slices.Equal(tqIDs(by("n", "asc"), rows, tqRowValue("n")), []int{2, 1, 3}) {
		t.Fatalf("n asc: %v", tqIDs(by("n", "asc"), rows, tqRowValue("n")))
	}
	if !slices.Equal(tqIDs(by("n", "desc"), rows, tqRowValue("n")), []int{1, 3, 2}) {
		t.Fatalf("n desc: %v", tqIDs(by("n", "desc"), rows, tqRowValue("n")))
	}
	if !slices.Equal(tqIDs(by("n", "asc"), rows, func(r tqRow) any { return -r.ID }), []int{3, 2, 1}) {
		t.Fatal("custom value func")
	}
	if !slices.Equal(tqIDs(NewTableQuery(TableQueryOptions{Page: 2, PageSize: 2}), rows, nil), []int{3}) {
		t.Fatal("page 2 size 2")
	}
}

func TestTableQueryGroupsBranchesAndPins(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{})
	if !q.GroupOpen("north") || q.BranchOpen("1") {
		t.Fatal("defaults")
	}
	q = q.ToggleGroup(url.Values{"group": {"north"}})
	if q.GroupOpen("north") || !q.GroupOpen("south") || q.EnteredKind != "" {
		t.Fatalf("closed north: %+v", q)
	}
	q = q.ToggleGroup(url.Values{"group": {"north"}})
	if !q.GroupOpen("north") || q.EnteredKind != "group" || q.EnteredKey != "north" {
		t.Fatalf("reopened north: %+v", q)
	}
	if q.GoToPage(2).EnteredKind != "" || q.SortKey("name").EnteredKind != "" {
		t.Fatal("paginate or sort did not clear Entered")
	}
	q = q.ToggleGroup(url.Values{"all": {"closed"}})
	if q.GroupOpen("south") {
		t.Fatal("all closed")
	}

	qb := NewTableQuery(TableQueryOptions{OpenBranches: []string{"1"}})
	if !qb.BranchOpen("1") {
		t.Fatal("branch 1 open")
	}
	if qb.ToggleBranch(url.Values{"id": {"1"}}).BranchOpen("1") {
		t.Fatal("branch 1 close")
	}
	if !qb.ToggleBranch(url.Values{"all": {"open"}}).BranchOpen("9") {
		t.Fatal("all branches open")
	}
	if qb.ToggleBranch(url.Values{"all": {"x"}}).BranchOpen("9") {
		t.Fatal("invalid all value changed branches")
	}

	qp := NewTableQuery(TableQueryOptions{Pins: map[string]string{"1": "top"}})
	if qp.Pinned("1") != "top" {
		t.Fatal("initial pin")
	}
	qp = qp.Pin(url.Values{"id": {"2"}, "to": {"bottom"}})
	if qp.Pinned("2") != "bottom" {
		t.Fatal("pin bottom")
	}
	if qp.Pin(url.Values{"id": {"2"}, "to": {"none"}}).Pinned("2") != "" {
		t.Fatal("unpin")
	}
	if qp.Pin(url.Values{"id": {"2"}, "to": {"side"}}).Pinned("2") != "bottom" {
		t.Fatal("invalid pin target")
	}
}

func TestTableQueryFilterAndMatching(t *testing.T) {
	rows := []tqRow{
		{ID: 1, Name: strPtr("Amina"), Paid: true},
		{ID: 2, Name: strPtr("Baraka"), Paid: false},
		{ID: 3, Name: nil, Paid: true},
	}
	read := func(r tqRow, key string) any { return tqRowValue(key)(r) }

	q := NewTableQuery(TableQueryOptions{Page: 3, FilterKeys: []string{"name", "paid"}})
	q = q.Filter(url.Values{"filter[name][has]": {" AM"}})
	if q.Page != 1 {
		t.Fatalf("filter did not reset page: %d", q.Page)
	}
	if got := TableMatching(q, rows, read); len(got) != 1 || *got[0].Name != "Amina" {
		t.Fatalf("name has AM: %+v", got)
	}

	q = q.Filter(url.Values{"filter[paid][is]": {"false"}})
	if got := TableMatching(q, rows, read); len(got) != 0 {
		t.Fatalf("name+paid: %+v", got)
	}
	q = q.Filter(url.Values{"filter[name][has]": {" "}})
	if got := TableMatching(q, rows, read); len(got) != 1 || *got[0].Name != "Baraka" {
		t.Fatalf("cleared name filter: %+v", got)
	}
	inverted := func(r tqRow, key string) any {
		if key == "paid" {
			return !r.Paid
		}
		return read(r, key)
	}
	if got := TableMatching(q, rows, inverted); len(got) != 2 || *got[0].Name != "Amina" {
		t.Fatalf("custom reader: %+v", got)
	}

	// Bad filters are ignored.
	for _, bad := range []url.Values{
		{"filter[x][has]": {"a"}},
		{"filter[name][like]": {"a"}},
		{"filter": {`{"name":{"is":[]}}`}},
		{"filter": {`"a"`}},
	} {
		if got := q.Filter(bad); !maps.Equal(got.Filters, q.Filters) {
			t.Errorf("bad filter %v changed filters to %v", bad, got.Filters)
		}
	}

	if got := q.Filter(url.Values{"clear": {""}}); len(got.Filters) != 0 {
		t.Fatalf("clear filter: %v", got.Filters)
	}
}

func TestTableQueryViewAndURLRoundTrip(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Size: "sm"})
	wantInit := []ColumnOrder{{Key: "a", Shown: true}, {Key: "b", Shown: true}}
	if !slices.Equal(q.Arrange([]string{"a", "b"}), wantInit) {
		t.Fatal("initial arrange")
	}

	q = q.View(url.Values{"columns": {"c,-a,gone"}, "lines": {"cells"}, "striped": {"true"}})
	wantArr := []ColumnOrder{{Key: "c", Shown: true}, {Key: "a", Shown: false}, {Key: "b", Shown: true}}
	if !slices.Equal(q.Arrange([]string{"a", "b", "c"}), wantArr) {
		t.Fatalf("arranged: %+v", q.Arrange([]string{"a", "b", "c"}))
	}
	if q.Size != "sm" || q.Striped == nil || !*q.Striped || q.Lines != "cells" {
		t.Fatalf("view settings: size=%q striped=%v lines=%q", q.Size, q.Striped, q.Lines)
	}

	// Invalid view values are ignored.
	same := q.View(url.Values{"size": {"xl"}, "lines": {"x"}, "striped": {"x"}, "y": {"z"}})
	if same.Size != q.Size || same.Lines != q.Lines || !equalBoolPtr(same.Striped, q.Striped) {
		t.Fatal("invalid view values applied")
	}

	withWidths := q.View(url.Values{"widths": {`{"a":9,"b":120.4,"c":"x"}`}})
	if withWidths.Widths["a"] != 40 || withWidths.Widths["b"] != 120 || len(withWidths.Widths) != 2 {
		t.Fatalf("widths: %v", withWidths.Widths)
	}

	reset := withWidths.View(url.Values{"reset": {""}})
	if reset.Columns != nil || reset.Size != "sm" || reset.Striped != nil || len(reset.Widths) != 0 {
		t.Fatalf("reset: %+v", reset)
	}

	odd := []ColumnOrder{{Key: "-a", Shown: true}, {Key: "b,c", Shown: false}}
	if got := q.View(url.Values{"columns": {ColumnsText(odd)}}).Columns; !slices.Equal(got, odd) {
		t.Fatalf("odd columns round trip: %+v", got)
	}

	// Filters and look round-trip through URL and omit defaults.
	base := NewTableQuery(TableQueryOptions{Size: "sm", Striped: new(true)})
	if len(base.ToParams()) != 0 {
		t.Fatalf("base params: %v", base.ToParams())
	}
	changed := base.
		View(url.Values{"columns": {"b,-a"}, "size": {"default"}, "striped": {"false"}}).
		Filter(url.Values{"filter[a.b][has]": {"x"}})
	params := changed.ToParams()
	wantParams := url.Values{
		"columns":        {"b,-a"},
		"size":           {"default"},
		"striped":        {"false"},
		"filter.has.a.b": {"x"},
	}
	if params.Encode() != wantParams.Encode() {
		t.Fatalf("ToParams = %v, want %v", params, wantParams)
	}
	restored := base.PutParams(params)
	if !slices.Equal(restored.Columns, changed.Columns) || restored.Size != "default" ||
		restored.Striped == nil || *restored.Striped || !maps.Equal(restored.Filters, changed.Filters) {
		t.Fatalf("PutParams mismatch: %+v", restored)
	}
	back := changed.PutParams(url.Values{})
	if back.Size != "sm" || back.Striped == nil || !*back.Striped || len(back.Filters) != 0 || back.Columns != nil {
		t.Fatalf("PutParams empty did not restore defaults: %+v", back)
	}
	params.Set("page", "2")
	if base.PutParams(params).Page != 2 {
		t.Fatal("PutParams with page=2")
	}
}

func TestTableQueryEditRefuseAndUndo(t *testing.T) {
	check := func(id, col, text string) (any, error) {
		switch col {
		case "n":
			n, err := strconv.Atoi(text)
			if err != nil {
				return nil, errors.New("a number")
			}
			return n, nil
		case "on":
			return text == "true", nil
		default:
			return nil, errors.New("no")
		}
	}

	q := NewTableQuery(TableQueryOptions{}).Edit(url.Values{"id": {"1"}, "column": {"n"}, "value": {"5"}, "was": {"3"}}, check)
	if q.Changes()["1"]["n"] != 5 || !q.Valid() {
		t.Fatalf("draft: %+v", q.Changes())
	}
	bad := q.Edit(url.Values{"id": {"1"}, "column": {"n"}, "value": {"five"}}, check)
	if len(bad.Changes()) != 0 || bad.Valid() || bad.Refused[CellKey{"1", "n"}] != (RefusedCell{"five", "a number"}) {
		t.Fatalf("refused: %+v", bad.Refused)
	}
	// Typing the saved value again drops the draft/refusal.
	sameAsSaved := bad.Edit(url.Values{"id": {"1"}, "column": {"n"}, "value": {"3"}, "was": {"3"}}, check)
	if len(sameAsSaved.Changes()) != 0 || !sameAsSaved.Valid() {
		t.Fatal("typing saved value did not clear")
	}

	both := bad.Edit(url.Values{"cells": {`[{"id":"2","column":"n","value":"7"},{"id":"2","column":"on"}]`}}, check)
	if both.Changes()["2"]["n"] != 7 || both.Changes()["2"]["on"] != false {
		t.Fatalf("batch cells: %+v", both.Changes())
	}
	if len(both.DiscardRow("1").Refused) != 0 {
		t.Fatal("DiscardRow 1 did not clear refused")
	}
	if len(both.DiscardRow("2").Drafts) != 0 {
		t.Fatal("DiscardRow 2 did not clear drafts")
	}
	if d := both.Discard(); len(d.Drafts) != 0 || len(d.Refused) != 0 {
		t.Fatal("Discard did not clear all")
	}
	if got := q.Edit(url.Values{"cells": {`[{"id":"1","column":"n","value":{}}]`}}, check); got.Changes()["1"]["n"] != 5 {
		t.Fatal("non-string cell value was not ignored")
	}

	// Refuse turns a draft into a refused cell.
	ref := q.Refuse("1", "n", "taken")
	if ref.Refused[CellKey{"1", "n"}] != (RefusedCell{"5", "taken"}) || len(ref.Drafts) != 0 {
		t.Fatalf("Refuse: drafts=%v refused=%v", ref.Drafts, ref.Refused)
	}
	if same := q.Refuse("2", "n", "taken"); len(same.Refused) != 0 {
		t.Fatal("Refuse on missing row changed query")
	}

	// Undo / Redo.
	strCheck := func(id, col, text string) (any, error) {
		if text == "bad" {
			return nil, errors.New("no")
		}
		return text, nil
	}
	one := NewTableQuery(TableQueryOptions{}).Edit(url.Values{"cells": {
		`[{"id":"1","column":"n","was":"0","before":"0","value":"5"},{"id":"2","column":"n","was":"0","before":"0","value":"6"}]`,
	}}, strCheck)
	two := one.Edit(url.Values{"cells": {
		`[{"id":"1","column":"n","was":"0","before":"5","value":"bad"}]`,
	}}, strCheck)
	if two.Refused[CellKey{"1", "n"}] != (RefusedCell{"bad", "no"}) {
		t.Fatalf("step two refused: %+v", two.Refused)
	}
	back := two.Undo(url.Values{"way": {"undo"}}, strCheck)
	if back.Drafts["1"]["n"] != "5" || back.Drafts["2"]["n"] != "6" || len(back.Refused) != 0 {
		t.Fatalf("undo to one: %+v %+v", back.Drafts, back.Refused)
	}
	start := back.Undo(url.Values{"way": {"undo"}}, strCheck)
	if len(start.Drafts) != 0 {
		t.Fatalf("undo to start: %+v", start.Drafts)
	}
	if len(start.Undo(url.Values{"way": {"undo"}}, strCheck).Drafts) != 0 {
		t.Fatal("extra undo changed start")
	}
	again := start.Undo(url.Values{"way": {"redo"}}, strCheck).Undo(url.Values{"way": {"redo"}}, strCheck)
	if again.Refused[CellKey{"1", "n"}] != (RefusedCell{"bad", "no"}) || again.Drafts["2"]["n"] != "6" {
		t.Fatalf("redo to two: %+v %+v", again.Drafts, again.Refused)
	}
	// A new edit clears redo history; a cell without "before" does not add a step.
	branched := back.Edit(url.Values{"cells": {`[{"id":"3","column":"n","was":"0","before":"0","value":"1"}]`}}, strCheck)
	if start.CanUndo() || !start.CanRedo() || !again.CanUndo() || again.CanRedo() {
		t.Error("what can be undone or done again")
	}
	if len(branched.undone) != 0 {
		t.Fatal("new edit did not clear undone")
	}
	noBefore := back.Edit(url.Values{"cells": {`[{"id":"3","column":"n","value":"1"}]`}}, strCheck)
	if len(noBefore.done) != len(back.done) {
		t.Fatal("cell without before pushed undo step")
	}
}

func TestTableQueryWindowAndUnsort(t *testing.T) {
	q := NewTableQuery(TableQueryOptions{Window: 40})
	if !q.HasWindow || q.WindowStart != 0 || q.WindowSize != 40 {
		t.Fatalf("initial window: %+v", q)
	}
	asked := q.Window(url.Values{"first": {"121"}, "count": {"5000"}})
	if asked.WindowStart != 120 || asked.WindowSize != 300 || asked.WindowMoves != q.WindowMoves {
		t.Fatalf("asked window: %+v", asked)
	}
	if small := q.Window(url.Values{"first": {"0"}, "count": {"1"}}); small.WindowSize != 10 {
		t.Fatalf("min window: %d", small.WindowSize)
	}
	for _, bad := range []url.Values{
		{"first": {"-2"}, "count": {"40"}},
		{"first": {"x"}, "count": {"40"}},
		{"first": {"2"}, "count": {"x"}},
		{},
	} {
		if got := q.Window(bad); got.WindowStart != q.WindowStart || got.WindowSize != q.WindowSize {
			t.Errorf("bad window %v changed query", bad)
		}
	}
	paged := NewTableQuery(TableQueryOptions{PageSize: 5})
	if got := paged.Window(url.Values{"first": {"2"}, "count": {"40"}}); got.HasWindow {
		t.Fatal("window on paged query")
	}

	// ScrollTo / move without count, sort, filter, PutParams with list change.
	gone := q.Window(url.Values{"first": {"500"}})
	if gone.WindowStart != 500 || gone.WindowSize != 40 || gone.WindowMoves != 1 {
		t.Fatalf("move window: %+v", gone)
	}
	for _, other := range []TableQuery{
		gone.SortKey("name"),
		gone.Filter(url.Values{"filter[name][has]": {"a"}}),
		gone.PutParams(url.Values{"sort": {"name"}}),
	} {
		if other.WindowStart != 0 || other.WindowSize != 40 || other.WindowMoves != 2 {
			t.Fatalf("list change did not reset window: %+v", other)
		}
	}
	same := gone.PutParams(url.Values{"size": {"sm"}})
	if same.Size != "sm" || same.WindowStart != 500 || same.WindowMoves != 1 {
		t.Fatalf("look change moved window: %+v", same)
	}

	// PageInfo and TablePage with window.
	wq := NewTableQuery(TableQueryOptions{Window: 10}).Window(url.Values{"first": {"20"}, "count": {"10"}})
	nums := make([]int, 100)
	for i := range nums {
		nums[i] = i
	}
	page, info := TablePage(wq, nums, nil)
	if len(page) != 10 || page[0] != 20 || page[9] != 29 {
		t.Fatalf("window page: %v", page)
	}
	if info.Offset != 20 || info.PageSize != 10 || info.First != 21 || info.Last != 30 || info.Total != 100 || info.PageCount != 1 {
		t.Fatalf("window info: %+v", info)
	}
	if shorter := wq.PageInfo(14); shorter.Offset != 4 || shorter.Last != 14 || shorter.Total != 14 {
		t.Fatalf("shorter list: %+v", shorter)
	}
	if empty := wq.PageInfo(0); empty.Offset != 0 || empty.First != 0 || empty.Last != 0 {
		t.Fatalf("empty list: %+v", empty)
	}

	// SelectWithKeys & panic on Select("all").
	allKeys := func() []string {
		out := make([]string, 50)
		for i := range out {
			out[i] = strconv.Itoa(i + 1)
		}
		return out
	}
	allSel := wq.SelectWithKeys(url.Values{"all": {"true"}}, allKeys)
	if len(allSel.Selected()) != 50 {
		t.Fatalf("select all: %d", len(allSel.Selected()))
	}
	if len(allSel.SelectWithKeys(url.Values{"all": {"true"}}, allKeys).Selected()) != 0 {
		t.Fatal("toggle select all off")
	}
	one := wq.SelectWithKeys(url.Values{"id": {"3"}}, func() []string {
		t.Fatal("keys should not be called for single row")
		return nil
	})
	if !slices.Equal(one.Selected(), []string{"3"}) {
		t.Fatal("single row via SelectWithKeys")
	}
	func() {
		defer func() {
			r := recover()
			if r == nil || !strings.Contains(stringValue(r), "SelectWithKeys") {
				t.Fatalf("expected panic mentioning SelectWithKeys, got %v", r)
			}
		}()
		wq.Select(url.Values{"all": {"true"}})
	}()

	// Unsort clears sort on third press.
	uq := NewTableQuery(TableQueryOptions{Unsort: true}).SortKey("name").SortKey("name")
	if uq.SortBy != "name" || uq.SortDir != "desc" {
		t.Fatal("unsort second press")
	}
	if uq.SortKey("name").SortBy != "" {
		t.Fatal("unsort third press did not clear sort")
	}
}

func TestTableQueryReorder(t *testing.T) {
	type node struct {
		ID   int
		Kids []node
	}
	list := []node{{ID: 1}, {ID: 2}, {ID: 3}, {ID: 4}, {ID: 5}}
	ids := func(rows []node) []int {
		out := make([]int, len(rows))
		for i, r := range rows {
			out[i] = r.ID
		}
		return out
	}
	opts := ReorderOptions[node]{
		Key:         func(n node) string { return strconv.Itoa(n.ID) },
		Children:    func(n node) []node { return n.Kids },
		SetChildren: func(n node, kids []node) node { n.Kids = kids; return n },
	}
	flatOpts := ReorderOptions[node]{Key: opts.Key}

	if got := ids(TableReorder(list, url.Values{"item": {"2"}, "before": {"5"}, "after": {"4"}, "index": {"0"}}, flatOpts)); !slices.Equal(got, []int{1, 3, 4, 2, 5}) {
		t.Fatalf("before neighbour: %v", got)
	}
	if got := ids(TableReorder(list, url.Values{"item": {"5"}, "after": {"1"}}, flatOpts)); !slices.Equal(got, []int{1, 5, 2, 3, 4}) {
		t.Fatalf("after neighbour: %v", got)
	}
	if got := ids(TableReorder(list, url.Values{"item": {"5"}, "index": {"0"}}, flatOpts)); !slices.Equal(got, []int{5, 1, 2, 3, 4}) {
		t.Fatalf("index 0: %v", got)
	}
	if got := ids(TableReorder(list, url.Values{"item": {"1"}, "index": {"99"}}, flatOpts)); !slices.Equal(got, []int{2, 3, 4, 5, 1}) {
		t.Fatalf("index 99: %v", got)
	}

	// Unknown keys or invalid moves change nothing.
	for _, bad := range []url.Values{
		{"item": {"9"}, "before": {"1"}},
		{"item": {"1"}, "before": {"9"}, "index": {"3"}},
		{"item": {"1"}, "before": {"1"}},
		{"item": {"1"}, "index": {"x"}},
		{"item": {"1"}, "parent": {"3"}, "index": {"2"}},
		{},
	} {
		if got := ids(TableReorder(list, bad, flatOpts)); !slices.Equal(got, []int{1, 2, 3, 4, 5}) {
			t.Errorf("bad reorder %v -> %v", bad, got)
		}
	}

	// Custom key on strings.
	strs := TableReorder([]string{"a", "b", "c"}, url.Values{"item": {"c"}, "before": {"a"}}, ReorderOptions[string]{
		Key: func(s string) string { return s },
	})
	if !slices.Equal(strs, []string{"c", "a", "b"}) {
		t.Fatalf("string reorder: %v", strs)
	}

	// Nested tree reorder, and refusing to move out of own parent.
	tree := []node{
		{ID: 1},
		{ID: 2, Kids: []node{{ID: 21, Kids: list}, {ID: 22}}},
	}
	moved := TableReorder(tree, url.Values{"item": {"5"}, "parent": {"21"}, "before": {"1"}}, opts)
	if got := ids(moved[1].Kids[0].Kids); !slices.Equal(got, []int{5, 1, 2, 3, 4}) {
		t.Fatalf("tree reorder: %v", got)
	}
	unchanged := TableReorder(tree, url.Values{"item": {"5"}, "parent": {"2"}, "before": {"1"}}, opts)
	if got := ids(unchanged[1].Kids[0].Kids); !slices.Equal(got, []int{1, 2, 3, 4, 5}) {
		t.Fatalf("wrong parent moved row: %v", got)
	}
}
