package moja

import (
	"archive/zip"
	"bytes"
	"cmp"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"iter"
	"math"
	"net/url"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"
)

const (
	xlsxMaxRows    = 1_048_576
	xlsxMaxLetters = 32_767
	xlsxHead       = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
	xlsxMainNS     = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
	xlsxOfficeNS   = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
	xlsxPackageNS  = "http://schemas.openxmlformats.org/package/2006"
)

var exportMIMETypes = map[string]string{
	"csv":  "text/csv;charset=utf-8",
	"xlsx": "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
}

var xlsxEpoch = time.Date(1899, 12, 30, 0, 0, 0, 0, time.UTC)

// ExportColumn describes one column in a CSV or Excel export.
type ExportColumn[T any] struct {
	Key   string
	Label string
	Value func(T) any
}

// ExportRowsOptions configures TableExportRows.
type ExportRowsOptions[T any] struct {
	// RowKey returns a row's key, used when params has rows=selected.
	RowKey func(T) string
	// Fields reads a row's value for a filter key. When nil, the column with
	// that key is used.
	Fields func(T, string) any
}

// ExportCSVOptions configures TableExportCSV and TableExportWriteCSV.
type ExportCSVOptions struct {
	// Separator between cells, "," when empty.
	Separator string
}

// ExportXLSXOptions configures TableExportXLSX.
type ExportXLSXOptions struct {
	// Sheet is the worksheet name ("Sheet1" when empty).
	Sheet string
	// RTL sets rightToLeft="1" on the sheet view.
	RTL bool
}

// ExportPushOptions configures TableExportPush.
type ExportPushOptions struct {
	// Name is the file name without its extension ("table" when empty).
	Name string
	ExportCSVOptions
	ExportXLSXOptions
}

// TableExportRows returns the rows requested by an export event: filtered by q,
// narrowed to selected rows when params has rows=selected, and sorted by q.
func TableExportRows[T any](rows []T, q TableQuery, params url.Values, columns []ExportColumn[T], opts ExportRowsOptions[T]) []T {
	byKey := make(map[string]ExportColumn[T], len(columns))
	for _, c := range columns {
		byKey[c.Key] = c
	}
	read := opts.Fields
	if read == nil {
		read = func(r T, key string) any {
			if col, ok := byKey[key]; ok && col.Value != nil {
				return col.Value(r)
			}
			return nil
		}
	}

	out := TableMatching(q, rows, read)
	if params.Get("rows") == "selected" && opts.RowKey != nil {
		selected := make([]T, 0, len(out))
		for _, r := range out {
			if q.IsSelected(opts.RowKey(r)) {
				selected = append(selected, r)
			}
		}
		out = selected
	}

	var sortVal func(T) any
	if q.SortBy != "" {
		if col, ok := byKey[q.SortBy]; ok && col.Value != nil {
			sortVal = col.Value
		} else {
			key := q.SortBy
			sortVal = func(r T) any { return read(r, key) }
		}
	}
	return TableOrder(q, out, sortVal)
}

// TableExportColumns returns the visible columns in the order chosen in q.
func TableExportColumns[T any](columns []ExportColumn[T], q TableQuery) []ExportColumn[T] {
	if len(q.Columns) == 0 {
		return slices.Clone(columns)
	}
	byKey := make(map[string]ExportColumn[T], len(columns))
	keys := make([]string, len(columns))
	for i, c := range columns {
		byKey[c.Key] = c
		keys[i] = c.Key
	}
	arranged := q.Arrange(keys)
	out := make([]ExportColumn[T], 0, len(arranged))
	for _, item := range arranged {
		if item.Shown {
			out = append(out, byKey[item.Key])
		}
	}
	return out
}

// TableExportPush builds the CSV or XLSX file for params ("format" and "table")
// and returns the JS command that triggers the browser download.
func TableExportPush[T any](params url.Values, rows []T, columns []ExportColumn[T], opts ExportPushOptions) (JS, error) {
	name := cmp.Or(opts.Name, "table")
	format := "xlsx"
	if params.Get("format") == "csv" {
		format = "csv"
	}
	var file []byte
	var err error
	if format == "csv" {
		file = TableExportCSV(rows, columns, opts.ExportCSVOptions)
	} else {
		file, err = TableExportXLSX(rows, columns, opts.ExportXLSXOptions)
		if err != nil {
			return JS{}, err
		}
	}
	return Event("moja:table-export", map[string]any{
		"table": params.Get("table"),
		"name":  name + "." + format,
		"type":  exportMIMETypes[format],
		"rows":  len(rows),
		"data":  base64.StdEncoding.EncodeToString(file),
	}), nil
}

// TableExportCSV encodes rows as UTF-8 CSV with a BOM for Excel. Text cells
// that start with a formula character (=, +, -, @, tab, CR) are prefixed with
// a single quote.
func TableExportCSV[T any](rows []T, columns []ExportColumn[T], opts ExportCSVOptions) []byte {
	var buf bytes.Buffer
	_ = TableExportWriteCSV(&buf, slices.Values(rows), columns, opts)
	return buf.Bytes()
}

// TableExportWriteCSV streams rows as UTF-8 CSV with a BOM to w.
func TableExportWriteCSV[T any](w io.Writer, rows iter.Seq[T], columns []ExportColumn[T], opts ExportCSVOptions) error {
	sep := cmp.Or(opts.Separator, ",")
	if _, err := io.WriteString(w, "\uFEFF"); err != nil {
		return err
	}
	var line strings.Builder
	for i, c := range columns {
		if i > 0 {
			line.WriteString(sep)
		}
		line.WriteString(csvCell(columnLabel(c), sep))
	}
	line.WriteString("\r\n")
	if _, err := io.WriteString(w, line.String()); err != nil {
		return err
	}
	if rows == nil {
		return nil
	}
	for row := range rows {
		line.Reset()
		for i, c := range columns {
			if i > 0 {
				line.WriteString(sep)
			}
			var val any
			if c.Value != nil {
				val = c.Value(row)
			}
			line.WriteString(csvCell(val, sep))
		}
		line.WriteString("\r\n")
		if _, err := io.WriteString(w, line.String()); err != nil {
			return err
		}
	}
	return nil
}

// TableExportXLSX encodes rows as an Excel (.xlsx) workbook with a frozen
// header row, auto-filter and fitted column widths.
func TableExportXLSX[T any](rows []T, columns []ExportColumn[T], opts ExportXLSXOptions) ([]byte, error) {
	if len(rows) >= xlsxMaxRows {
		return nil, fmt.Errorf("moja: an Excel sheet has room for %d rows; use CSV", xlsxMaxRows-1)
	}
	heads := make([]string, len(columns))
	widths := make([]int, len(columns))
	for i, c := range columns {
		heads[i] = columnLabel(c)
		widths[i] = utf8.RuneCountInString(heads[i]) + 3
	}

	var rowsXML strings.Builder
	writeXMLHeadRow(&rowsXML, heads)
	for i, row := range rows {
		rowNum := i + 2
		cells := make([]exportCell, len(columns))
		for j, c := range columns {
			var val any
			if c.Value != nil {
				val = c.Value(row)
			}
			cell := classifyCell(val)
			cells[j] = cell
			if w := cellWidth(cell); w > widths[j] {
				widths[j] = w
			}
		}
		writeXMLRow(&rowsXML, cells, rowNum)
	}

	count := len(rows) + 1
	sheet := sanitizeSheetName(opts.Sheet)

	var buf bytes.Buffer
	zw := zip.NewWriter(&buf)
	files := []struct {
		name    string
		content string
	}{
		{"[Content_Types].xml", xlsxContentTypes()},
		{"_rels/.rels", xlsxRels([][3]string{{"rId1", "officeDocument", "xl/workbook.xml"}})},
		{"xl/workbook.xml", xlsxWorkbook(sheet, len(columns), count)},
		{"xl/_rels/workbook.xml.rels", xlsxRels([][3]string{
			{"rId1", "worksheet", "worksheets/sheet1.xml"},
			{"rId2", "styles", "styles.xml"},
		})},
		{"xl/styles.xml", xlsxStyles()},
		{"xl/worksheets/sheet1.xml", xlsxWorksheet(rowsXML.String(), widths, count, opts.RTL)},
	}
	for _, f := range files {
		fw, err := zw.Create(f.name)
		if err != nil {
			return nil, err
		}
		if _, err := io.WriteString(fw, f.content); err != nil {
			return nil, err
		}
	}
	if err := zw.Close(); err != nil {
		return nil, err
	}
	return buf.Bytes(), nil
}

// -- Cell classification and CSV formatting -----------------------------------

type cellKind int

const (
	cellNil cellKind = iota
	cellText
	cellNumber
	cellBool
	cellDate
	cellTime
)

type exportCell struct {
	kind cellKind
	text string
	b    bool
	t    time.Time
}

func columnLabel[T any](c ExportColumn[T]) string {
	return cmp.Or(c.Label, c.Key)
}

func classifyCell(v any) exportCell {
	if v == nil {
		return exportCell{kind: cellNil}
	}
	switch x := v.(type) {
	case bool:
		return exportCell{kind: cellBool, b: x}
	case int:
		return exportCell{kind: cellNumber, text: strconv.Itoa(x)}
	case int8:
		return exportCell{kind: cellNumber, text: strconv.FormatInt(int64(x), 10)}
	case int16:
		return exportCell{kind: cellNumber, text: strconv.FormatInt(int64(x), 10)}
	case int32:
		return exportCell{kind: cellNumber, text: strconv.FormatInt(int64(x), 10)}
	case int64:
		return exportCell{kind: cellNumber, text: strconv.FormatInt(x, 10)}
	case uint:
		return exportCell{kind: cellNumber, text: strconv.FormatUint(uint64(x), 10)}
	case uint8:
		return exportCell{kind: cellNumber, text: strconv.FormatUint(uint64(x), 10)}
	case uint16:
		return exportCell{kind: cellNumber, text: strconv.FormatUint(uint64(x), 10)}
	case uint32:
		return exportCell{kind: cellNumber, text: strconv.FormatUint(uint64(x), 10)}
	case uint64:
		return exportCell{kind: cellNumber, text: strconv.FormatUint(x, 10)}
	case float32:
		if math.IsNaN(float64(x)) || math.IsInf(float64(x), 0) {
			return exportCell{kind: cellNil}
		}
		return exportCell{kind: cellNumber, text: strconv.FormatFloat(float64(x), 'g', -1, 32)}
	case float64:
		if math.IsNaN(x) || math.IsInf(x, 0) {
			return exportCell{kind: cellNil}
		}
		return exportCell{kind: cellNumber, text: strconv.FormatFloat(x, 'g', -1, 64)}
	case json.Number:
		s := string(x)
		if f, err := strconv.ParseFloat(s, 64); err != nil || math.IsNaN(f) || math.IsInf(f, 0) {
			return exportCell{kind: cellNil}
		}
		return exportCell{kind: cellNumber, text: s}
	case time.Time:
		if x.IsZero() {
			return exportCell{kind: cellNil}
		}
		if isDateOnly(x) {
			return exportCell{kind: cellDate, t: x}
		}
		return exportCell{kind: cellTime, t: x}
	case []string:
		return exportCell{kind: cellText, text: strings.Join(x, ", ")}
	case string:
		return exportCell{kind: cellText, text: x}
	default:
		return exportCell{kind: cellText, text: fmt.Sprint(x)}
	}
}

func csvCell(v any, sep string) string {
	c := classifyCell(v)
	var text string
	typed := false
	switch c.kind {
	case cellNil:
		return ""
	case cellText:
		text = c.text
		typed = true
	case cellNumber:
		text = c.text
	case cellBool:
		text = strconv.FormatBool(c.b)
	case cellDate:
		text = c.t.Format("2006-01-02")
	case cellTime:
		text = c.t.Format("2006-01-02 15:04:05")
	}
	if typed && isFormula(text) {
		text = "'" + text
	}
	if strings.Contains(text, sep) || strings.ContainsAny(text, "\"\n\r") {
		return `"` + strings.ReplaceAll(text, `"`, `""`) + `"`
	}
	return text
}

func isFormula(s string) bool {
	if len(s) == 0 {
		return false
	}
	switch s[0] {
	case '=', '+', '-', '@', '\t', '\r':
		return true
	}
	return false
}

// -- XLSX XML builders --------------------------------------------------------

func writeXMLHeadRow(b *strings.Builder, heads []string) {
	b.WriteString(`<row r="1">`)
	for i, h := range heads {
		b.WriteString(`<c r="`)
		b.WriteString(colLetters(i))
		b.WriteString(`1" s="1" t="inlineStr"><is><t xml:space="preserve">`)
		escapeXML(b, h)
		b.WriteString(`</t></is></c>`)
	}
	b.WriteString(`</row>`)
}

func writeXMLRow(b *strings.Builder, cells []exportCell, n int) {
	num := strconv.Itoa(n)
	b.WriteString(`<row r="`)
	b.WriteString(num)
	b.WriteString(`">`)
	for i, c := range cells {
		if c.kind == cellNil {
			continue
		}
		ref := colLetters(i) + num
		switch c.kind {
		case cellNumber:
			b.WriteString(`<c r="`)
			b.WriteString(ref)
			b.WriteString(`"><v>`)
			b.WriteString(c.text)
			b.WriteString(`</v></c>`)
		case cellBool:
			b.WriteString(`<c r="`)
			b.WriteString(ref)
			if c.b {
				b.WriteString(`" t="b"><v>1</v></c>`)
			} else {
				b.WriteString(`" t="b"><v>0</v></c>`)
			}
		case cellDate:
			b.WriteString(`<c r="`)
			b.WriteString(ref)
			b.WriteString(`" s="2"><v>`)
			b.WriteString(strconv.Itoa(daysDiff(dateOnly(c.t), xlsxEpoch)))
			b.WriteString(`</v></c>`)
		case cellTime:
			days := float64(wallDiffSeconds(c.t, xlsxEpoch)) / 86400.0
			b.WriteString(`<c r="`)
			b.WriteString(ref)
			b.WriteString(`" s="3"><v>`)
			b.WriteString(strconv.FormatFloat(days, 'f', -1, 64))
			b.WriteString(`</v></c>`)
		case cellText:
			b.WriteString(`<c r="`)
			b.WriteString(ref)
			b.WriteString(`" t="inlineStr"><is><t xml:space="preserve">`)
			escapeXML(b, c.text)
			b.WriteString(`</t></is></c>`)
		}
	}
	b.WriteString(`</row>`)
}

func colLetters(index int) string {
	if index < 26 {
		return string(rune('A' + index))
	}
	return colLetters(index/26-1) + string(rune('A'+index%26))
}

func escapeXML(b *strings.Builder, s string) {
	count := 0
	for i := 0; i < len(s) && count < xlsxMaxLetters; {
		r, size := utf8.DecodeRuneInString(s[i:])
		i += size
		if r == utf8.RuneError && size == 1 {
			continue
		}
		switch r {
		case '&':
			b.WriteString("&amp;")
			count++
		case '<':
			b.WriteString("&lt;")
			count++
		case '>':
			b.WriteString("&gt;")
			count++
		case '"':
			b.WriteString("&quot;")
			count++
		case '\t', '\n', '\r':
			b.WriteRune(r)
			count++
		default:
			if r >= 32 && r != 0xFFFE && r != 0xFFFF {
				b.WriteRune(r)
				count++
			}
		}
	}
}

func escapeXMLString(s string) string {
	var b strings.Builder
	escapeXML(&b, s)
	return b.String()
}

func cellWidth(c exportCell) int {
	switch c.kind {
	case cellNil:
		return 0
	case cellDate:
		return 12
	case cellTime:
		return 18
	case cellBool:
		return 8
	default:
		if len(c.text) > 240 {
			return 60
		}
		return min(utf8.RuneCountInString(c.text)+2, 60)
	}
}

func sanitizeSheetName(name string) string {
	replacer := strings.NewReplacer("[", " ", "]", " ", ":", " ", "*", " ", "?", " ", "/", " ", `\`, " ")
	s := strings.Trim(strings.TrimSpace(replacer.Replace(name)), "'")
	if s == "" {
		return "Sheet1"
	}
	runes := []rune(s)
	if len(runes) > 31 {
		return string(runes[:31])
	}
	return s
}

func xlsxContentTypes() string {
	kind := "application/vnd.openxmlformats-officedocument.spreadsheetml"
	return xlsxHead +
		`<Types xmlns="` + xlsxPackageNS + `/content-types">` +
		`<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>` +
		`<Default Extension="xml" ContentType="application/xml"/>` +
		`<Override PartName="/xl/workbook.xml" ContentType="` + kind + `.sheet.main+xml"/>` +
		`<Override PartName="/xl/worksheets/sheet1.xml" ContentType="` + kind + `.worksheet+xml"/>` +
		`<Override PartName="/xl/styles.xml" ContentType="` + kind + `.styles+xml"/></Types>`
}

func xlsxRels(list [][3]string) string {
	var b strings.Builder
	b.WriteString(xlsxHead)
	b.WriteString(`<Relationships xmlns="`)
	b.WriteString(xlsxPackageNS)
	b.WriteString(`/relationships">`)
	for _, r := range list {
		fmt.Fprintf(&b, `<Relationship Id="%s" Type="%s/%s" Target="%s"/>`, r[0], xlsxOfficeNS, r[1], r[2])
	}
	b.WriteString(`</Relationships>`)
	return b.String()
}

func xlsxWorkbook(sheet string, colCount, rowCount int) string {
	rangeRef := fmt.Sprintf("'%s'!$A$1:$%s$%d", strings.ReplaceAll(sheet, "'", "''"), colLetters(max(colCount, 1)-1), rowCount)
	return xlsxHead +
		`<workbook xmlns="` + xlsxMainNS + `" xmlns:r="` + xlsxOfficeNS + `"><sheets>` +
		`<sheet name="` + escapeXMLString(sheet) + `" sheetId="1" r:id="rId1"/></sheets><definedNames>` +
		`<definedName name="_xlnm._FilterDatabase" localSheetId="0" hidden="1">` +
		escapeXMLString(rangeRef) + `</definedName></definedNames></workbook>`
}

func xlsxStyles() string {
	return xlsxHead +
		`<styleSheet xmlns="` + xlsxMainNS + `"><numFmts count="2">` +
		`<numFmt numFmtId="164" formatCode="yyyy\-mm\-dd"/>` +
		`<numFmt numFmtId="165" formatCode="yyyy\-mm\-dd\ hh:mm"/></numFmts>` +
		`<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>` +
		`<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>` +
		`<fills count="2"><fill><patternFill patternType="none"/></fill>` +
		`<fill><patternFill patternType="gray125"/></fill></fills>` +
		`<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>` +
		`<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>` +
		`<cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>` +
		`<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>` +
		`<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>` +
		`<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>` +
		`</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>` +
		`</styleSheet>`
}

func xlsxWorksheet(lines string, widths []int, rowCount int, rtl bool) string {
	rangeRef := fmt.Sprintf("A1:%s%d", colLetters(max(len(widths), 1)-1), rowCount)
	rtlAttr := ""
	if rtl {
		rtlAttr = ` rightToLeft="1"`
	}
	var b strings.Builder
	b.WriteString(xlsxHead)
	fmt.Fprintf(&b, `<worksheet xmlns="%s"><dimension ref="%s"/>`, xlsxMainNS, rangeRef)
	fmt.Fprintf(&b, `<sheetViews><sheetView%s workbookViewId="0">`, rtlAttr)
	b.WriteString(`<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>`)
	b.WriteString(`</sheetView></sheetViews>`)
	if len(widths) > 0 {
		b.WriteString(`<cols>`)
		for i, w := range widths {
			fmt.Fprintf(&b, `<col min="%d" max="%d" width="%d" customWidth="1"/>`, i+1, i+1, w)
		}
		b.WriteString(`</cols>`)
	}
	b.WriteString(`<sheetData>`)
	b.WriteString(lines)
	b.WriteString(`</sheetData>`)
	fmt.Fprintf(&b, `<autoFilter ref="%s"/></worksheet>`, rangeRef)
	return b.String()
}
