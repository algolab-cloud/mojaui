package moja

import (
	"archive/zip"
	"bytes"
	"encoding/base64"
	"encoding/json"
	"encoding/xml"
	"io"
	"net/url"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"testing"
	"time"
	"unicode/utf8"
)

type exportRow struct {
	ID    int
	Name  string
	Stock int
	Town  string
}

var exportSampleRows = []exportRow{
	{ID: 1, Name: "Maize", Stock: 12, Town: "Iringa"},
	{ID: 2, Name: "Beans", Stock: 3, Town: "Mbeya"},
	{ID: 3, Name: "Rice", Stock: 40, Town: "Iringa"},
}

func exportSampleColumns() []ExportColumn[exportRow] {
	return []ExportColumn[exportRow]{
		{Key: "name", Label: "Name", Value: func(r exportRow) any { return r.Name }},
		{Key: "stock", Label: "In stock", Value: func(r exportRow) any { return r.Stock }},
		{Key: "town", Label: "Town", Value: func(r exportRow) any { return r.Town }},
	}
}

func csvOneCell(v any) string {
	cols := []ExportColumn[any]{{Key: "v", Value: func(x any) any { return x }}}
	raw := string(TableExportCSV([]any{v}, cols, ExportCSVOptions{}))
	return strings.Split(raw, "\r\n")[1]
}

func unzipXLSX(t *testing.T, data []byte) map[string]string {
	t.Helper()
	zr, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
	if err != nil {
		t.Fatalf("zip.NewReader: %v", err)
	}
	out := make(map[string]string, len(zr.File))
	for _, f := range zr.File {
		rc, err := f.Open()
		if err != nil {
			t.Fatal(err)
		}
		b, err := io.ReadAll(rc)
		rc.Close()
		if err != nil {
			t.Fatal(err)
		}
		out[f.Name] = string(b)
	}
	return out
}

func TestTableExportRowsAndColumns(t *testing.T) {
	cols := exportSampleColumns()
	rowKey := func(r exportRow) string { return strconv.Itoa(r.ID) }

	// Filtered and sorted.
	q := NewTableQuery(TableQueryOptions{SortBy: "stock", SortDir: "desc"}).
		Filter(url.Values{"filter[name][has]": {"e"}})
	got := TableExportRows(exportSampleRows, q, url.Values{}, cols, ExportRowsOptions[exportRow]{RowKey: rowKey})
	if len(got) != 3 || got[0].Name != "Rice" || got[1].Name != "Maize" || got[2].Name != "Beans" {
		t.Fatalf("filtered+sorted: %+v", got)
	}

	q2 := q.Filter(url.Values{"filter[name][has]": {"ri"}})
	got2 := TableExportRows(exportSampleRows, q2, url.Values{"rows": {"all"}}, cols, ExportRowsOptions[exportRow]{RowKey: rowKey})
	if len(got2) != 1 || got2[0].Name != "Rice" {
		t.Fatalf("filter ri: %+v", got2)
	}

	// Sort by column Value.
	qTown := NewTableQuery(TableQueryOptions{SortBy: "town", SortDir: "desc"})
	gotTown := TableExportRows(exportSampleRows, qTown, url.Values{}, cols, ExportRowsOptions[exportRow]{RowKey: rowKey})
	if gotTown[0].ID != 2 {
		t.Fatalf("sort by town desc: %+v", gotTown)
	}

	// Selected rows by default key and custom key.
	qSel := NewTableQuery(TableQueryOptions{Selected: []string{"3", "1"}})
	gotSel := TableExportRows(exportSampleRows, qSel, url.Values{"rows": {"selected"}}, cols, ExportRowsOptions[exportRow]{RowKey: rowKey})
	if len(gotSel) != 2 || gotSel[0].ID != 1 || gotSel[1].ID != 3 {
		t.Fatalf("selected by id: %+v", gotSel)
	}
	qName := NewTableQuery(TableQueryOptions{Selected: []string{"Beans"}})
	gotName := TableExportRows(exportSampleRows, qName, url.Values{"rows": {"selected"}}, cols, ExportRowsOptions[exportRow]{
		RowKey: func(r exportRow) string { return r.Name },
	})
	if len(gotName) != 1 || gotName[0].ID != 2 {
		t.Fatalf("selected by name: %+v", gotName)
	}

	// Arranged columns.
	if gotCols := TableExportColumns(cols, NewTableQuery(TableQueryOptions{})); len(gotCols) != 3 {
		t.Fatalf("default columns: %d", len(gotCols))
	}
	qView := NewTableQuery(TableQueryOptions{Columns: "town,-stock,name"})
	arranged := TableExportColumns(cols, qView)
	keys := make([]string, len(arranged))
	for i, c := range arranged {
		keys[i] = c.Key
	}
	if !slices.Equal(keys, []string{"town", "name"}) {
		t.Fatalf("arranged columns: %v", keys)
	}
}

func TestTableExportCSV(t *testing.T) {
	cols := exportSampleColumns()
	got := string(TableExportCSV(exportSampleRows, cols, ExportCSVOptions{}))
	want := "\uFEFFName,In stock,Town\r\nMaize,12,Iringa\r\nBeans,3,Mbeya\r\nRice,40,Iringa\r\n"
	if got != want {
		t.Fatalf("csv:\ngot  %q\nwant %q", got, want)
	}
	if empty := string(TableExportCSV([]exportRow(nil), cols, ExportCSVOptions{})); empty != "\uFEFFName,In stock,Town\r\n" {
		t.Fatalf("empty csv: %q", empty)
	}

	// Quoting.
	if c := csvOneCell("a,b"); c != `"a,b"` {
		t.Errorf("comma: %q", c)
	}
	if c := csvOneCell(`5" pipe`); c != `"5"" pipe"` {
		t.Errorf("quote: %q", c)
	}
	if raw := string(TableExportCSV([]any{"a\nb"}, []ExportColumn[any]{{Key: "v", Value: func(x any) any { return x }}}, ExportCSVOptions{})); !strings.Contains(raw, "\"a\nb\"\r\n") {
		t.Errorf("newline: %q", raw)
	}
	if raw := string(TableExportCSV([]any{"a;b"}, []ExportColumn[any]{{Key: "v", Value: func(x any) any { return x }}}, ExportCSVOptions{Separator: ";"})); !strings.Contains(raw, `"a;b"`) {
		t.Errorf("semicolon sep: %q", raw)
	}
	if c := csvOneCell("a;b"); c != "a;b" {
		t.Errorf("semicolon with comma sep: %q", c)
	}

	// Formula guard on text, not on numbers.
	formulaCases := []struct {
		in   any
		want string
	}{
		{"=1+1", "'=1+1"},
		{"@SUM(A1)", "'@SUM(A1)"},
		{`=HYPERLINK("x","y")`, `"'=HYPERLINK(""x"",""y"")"`},
		{"+255 700", "'+255 700"},
		{-5, "-5"},
		{-1.5, "-1.5"},
	}
	for _, tc := range formulaCases {
		if got := csvOneCell(tc.in); got != tc.want {
			t.Errorf("formula %v: got %q, want %q", tc.in, got, tc.want)
		}
	}

	// Cell kinds and json.Number (exact decimal).
	kindCases := []struct {
		in   any
		want string
	}{
		{nil, ""},
		{true, "true"},
		{date(2027, 3, 1), "2027-03-01"},
		{time.Date(2027, 3, 1, 8, 30, 0, 123456000, time.UTC), "2027-03-01 08:30:00"},
		{[]string{"a", "b"}, `"a, b"`},
		{json.Number("125.50"), "125.50"},
		{json.Number("-0.005"), "-0.005"},
		{json.Number("12000"), "12000"},
		{json.Number("0"), "0"},
		{json.Number("NaN"), ""},
	}
	for _, tc := range kindCases {
		if got := csvOneCell(tc.in); got != tc.want {
			t.Errorf("kind %T(%v): got %q, want %q", tc.in, tc.in, got, tc.want)
		}
	}

	// Streaming writes rows lazily.
	var buf bytes.Buffer
	seq := func(yield func(int) bool) {
		for n := 1; n <= 2; n++ {
			if !yield(n) {
				return
			}
		}
	}
	err := TableExportWriteCSV(&buf, seq, []ExportColumn[int]{{Key: "n", Value: func(n int) any { return n }}}, ExportCSVOptions{})
	if err != nil {
		t.Fatal(err)
	}
	if buf.String() != "\uFEFFn\r\n1\r\n2\r\n" {
		t.Fatalf("streamed csv: %q", buf.String())
	}
}

func TestTableExportXLSX(t *testing.T) {
	cols := exportSampleColumns()
	raw, err := TableExportXLSX(exportSampleRows, cols, ExportXLSXOptions{Sheet: "A & B's"})
	if err != nil {
		t.Fatal(err)
	}
	files := unzipXLSX(t, raw)
	// Every part is well-formed XML.
	for name, content := range files {
		dec := xml.NewDecoder(strings.NewReader(content))
		for {
			if _, err := dec.Token(); err != nil {
				if err == io.EOF {
					break
				}
				t.Fatalf("invalid XML in %s: %v", name, err)
			}
		}
	}

	// Every value keeps its Excel kind.
	type kindRow struct {
		Text  string
		Whole int
		Part  float64
		Yes   bool
		Day   time.Time
		Time  time.Time
		None  any
	}
	kindCols := []ExportColumn[kindRow]{
		{Key: "text", Value: func(r kindRow) any { return r.Text }},
		{Key: "whole", Value: func(r kindRow) any { return r.Whole }},
		{Key: "part", Value: func(r kindRow) any { return r.Part }},
		{Key: "yes", Value: func(r kindRow) any { return r.Yes }},
		{Key: "day", Value: func(r kindRow) any { return r.Day }},
		{Key: "time", Value: func(r kindRow) any { return r.Time }},
		{Key: "none", Value: func(r kindRow) any { return r.None }},
	}
	kr := kindRow{
		Text:  "=1+1 <b> & é",
		Whole: 12,
		Part:  1.5,
		Yes:   true,
		Day:   date(2027, 3, 1),
		Time:  dt(2027, 3, 1, 12, 0, 0, time.UTC),
		None:  nil,
	}
	kindRaw, err := TableExportXLSX([]kindRow{kr}, kindCols, ExportXLSXOptions{})
	if err != nil {
		t.Fatal(err)
	}
	sheet := unzipXLSX(t, kindRaw)["xl/worksheets/sheet1.xml"]
	for _, want := range []string{
		`<c r="A2" t="inlineStr"><is><t xml:space="preserve">=1+1 &lt;b&gt; &amp; é</t>`,
		`<c r="B2"><v>12</v>`,
		`<c r="C2"><v>1.5</v>`,
		`<c r="D2" t="b"><v>1</v>`,
		`<c r="E2" s="2"><v>46447</v>`,
		`<c r="F2" s="3"><v>46447.5</v>`,
	} {
		if !strings.Contains(sheet, want) {
			t.Errorf("sheet missing %s\nin: %s", want, sheet)
		}
	}
	if strings.Contains(sheet, `r="G2"`) {
		t.Error("nil cell G2 should be omitted")
	}

	// Columns past Z, autoFilter and frozen header.
	wideCols := make([]ExportColumn[int], 28)
	for i := range wideCols {
		wideCols[i] = ExportColumn[int]{Key: "k" + strconv.Itoa(i+1), Value: func(int) any { return 1 }}
	}
	wideRaw, err := TableExportXLSX([]int{1}, wideCols, ExportXLSXOptions{})
	if err != nil {
		t.Fatal(err)
	}
	wideSheet := unzipXLSX(t, wideRaw)["xl/worksheets/sheet1.xml"]
	for _, want := range []string{`<c r="Z2">`, `<c r="AA2">`, `<c r="AB2">`, `<autoFilter ref="A1:AB2"/>`, `state="frozen"`} {
		if !strings.Contains(wideSheet, want) {
			t.Errorf("wide sheet missing %s", want)
		}
	}

	// Control characters and invalid UTF-8 bytes are stripped.
	ctrlRaw, err := TableExportXLSX([]string{string([]byte{'a', 0, 7, 'b', 255, 'c'})}, []ExportColumn[string]{
		{Key: "v", Value: func(s string) any { return s }},
	}, ExportXLSXOptions{})
	if err != nil {
		t.Fatal(err)
	}
	if s := unzipXLSX(t, ctrlRaw)["xl/worksheets/sheet1.xml"]; !strings.Contains(s, ">abc</t>") {
		t.Fatalf("control chars not stripped: %s", s)
	}

	// RTL and sanitized sheet name <= 31 chars.
	rtlRaw, err := TableExportXLSX(exportSampleRows, cols, ExportXLSXOptions{
		Sheet: "Stock [a/b]: " + strings.Repeat("x", 40),
		RTL:   true,
	})
	if err != nil {
		t.Fatal(err)
	}
	rtlFiles := unzipXLSX(t, rtlRaw)
	if !strings.Contains(rtlFiles["xl/worksheets/sheet1.xml"], `rightToLeft="1"`) {
		t.Fatal("missing rightToLeft")
	}
	m := regexp.MustCompile(`<sheet name="([^"]*)"`).FindStringSubmatch(rtlFiles["xl/workbook.xml"])
	if len(m) != 2 || !strings.Contains(m[1], "Stock  a b") || utf8.RuneCountInString(m[1]) != 31 {
		t.Fatalf("sheet name: %v", m)
	}
}

func TestTableExportPush(t *testing.T) {
	cols := exportSampleColumns()
	decode := func(js JS) (string, map[string]any) {
		t.Helper()
		var cmds [][2]any
		if err := json.Unmarshal([]byte(js.String()), &cmds); err != nil {
			t.Fatal(err)
		}
		args := cmds[0][1].(map[string]any)
		return args["name"].(string), args["payload"].(map[string]any)
	}

	js, err := TableExportPush(url.Values{"table": {"goods"}, "format": {"csv"}}, exportSampleRows, cols, ExportPushOptions{Name: "stock"})
	if err != nil {
		t.Fatal(err)
	}
	evName, payload := decode(js)
	if evName != "moja:table-export" || payload["table"] != "goods" || payload["name"] != "stock.csv" ||
		payload["rows"] != float64(3) || !strings.HasPrefix(payload["type"].(string), "text/csv") {
		t.Fatalf("csv push: %s %+v", evName, payload)
	}
	data, err := base64.StdEncoding.DecodeString(payload["data"].(string))
	if err != nil || string(data) != string(TableExportCSV(exportSampleRows, cols, ExportCSVOptions{})) {
		t.Fatalf("csv push data mismatch: %v", err)
	}

	// Unknown format defaults to xlsx.
	js2, err := TableExportPush(url.Values{"table": {"goods"}, "format": {"exe"}}, exportSampleRows, cols, ExportPushOptions{})
	if err != nil {
		t.Fatal(err)
	}
	_, payload2 := decode(js2)
	if payload2["name"] != "table.xlsx" {
		t.Fatalf("default format name: %v", payload2["name"])
	}
	zipBytes, err := base64.StdEncoding.DecodeString(payload2["data"].(string))
	if err != nil || !bytes.HasPrefix(zipBytes, []byte("PK")) {
		t.Fatalf("xlsx push not a zip: %v", err)
	}
}
