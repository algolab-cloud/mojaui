package moja

import (
	"encoding/json"
	"fmt"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"unicode/utf8"
)

// RichText is a text with headings, lists, links, pictures and tables, as the
// component RichText writes it. It is a document and not HTML. ReadRichText
// makes one of what a form sent, with only what is allowed, so that a value
// that did not come from the editor can do no harm:
//
//	note.Body = moja.ReadRichText(r.FormValue("body"))
//
// It goes into a JSON column as it is, and is cleaned again when it is read.
// The zero value is no document.
//
// A document holds: paragraph, heading (level 1 to 3), bulletList, orderedList,
// listItem, taskList, taskItem, blockquote, codeBlock, horizontalRule, hardBreak,
// image, table, tableRow, tableHeader, tableCell, mention and text; on a text
// bold, italic, underline, strike, code, highlight and link. A link goes to http,
// https, mailto or tel, or to a path of your own site, and a picture comes from
// http, https or such a path.
type RichText struct{ doc *richNode }

type richNode struct {
	Type    string         `json:"type"`
	Attrs   map[string]any `json:"attrs,omitempty"`
	Content []*richNode    `json:"content,omitempty"`
	Marks   []richMark     `json:"marks,omitempty"`
	Text    string         `json:"text,omitempty"`
}

type richMark struct {
	Type  string            `json:"type"`
	Attrs map[string]string `json:"attrs,omitempty"`
}

// Deeper than anyone writes. What is below is left out.
const richDeepest = 40

var (
	richBlocks = strings.Fields("paragraph heading bulletList orderedList taskList blockquote codeBlock horizontalRule image table")
	richInline = strings.Fields("text hardBreak mention")
	// What may stand in what. A node that is not here is left out, and what it
	// holds with it.
	richChildren = map[string][]string{
		"doc":         richBlocks,
		"paragraph":   richInline,
		"heading":     richInline,
		"blockquote":  richBlocks,
		"bulletList":  {"listItem"},
		"orderedList": {"listItem"},
		"listItem":    richBlocks,
		"taskList":    {"taskItem"},
		"taskItem":    richBlocks,
		"codeBlock":   {"text"},
		"table":       {"tableRow"},
		"tableRow":    {"tableHeader", "tableCell"},
		"tableHeader": richBlocks,
		"tableCell":   richBlocks,
	}
	// In the order in which they stand round a text, the innermost first.
	richMarks = []struct{ name, tag string }{
		{"code", "code"}, {"highlight", "mark"}, {"strike", "s"}, {"underline", "u"}, {"italic", "em"}, {"bold", "strong"},
		{"link", "a"},
	}
	richTags = map[string]string{
		"paragraph": "p", "bulletList": "ul", "orderedList": "ol", "listItem": "li", "blockquote": "blockquote",
		"tableRow": "tr", "tableHeader": "th", "tableCell": "td",
	}
)

func richEmpty() RichText {
	return RichText{&richNode{Type: "doc", Content: []*richNode{{Type: "paragraph"}}}}
}

// ReadRichText is the document of a JSON text. Of what is none, it is the zero
// value.
func ReadRichText(text string) RichText {
	decoder := json.NewDecoder(strings.NewReader(text))
	decoder.UseNumber()
	var given map[string]any
	if decoder.Decode(&given) != nil || decoder.More() || given["type"] != "doc" {
		return RichText{}
	}
	doc := cleanRich(given, 0)
	if doc == nil || len(doc.Content) == 0 {
		return richEmpty()
	}
	return RichText{doc}
}

// NewRichText is a document of a plain text: an empty line starts a paragraph.
func NewRichText(text string) RichText {
	text = richLineEnds.Replace(text)
	doc := &richNode{Type: "doc"}
	for _, part := range richParagraphs.Split(text, -1) {
		part = strings.TrimSpace(part)
		if part == "" {
			continue
		}
		paragraph := &richNode{Type: "paragraph"}
		for i, line := range strings.Split(part, "\n") {
			if i > 0 {
				paragraph.Content = append(paragraph.Content, &richNode{Type: "hardBreak"})
			}
			if line != "" {
				paragraph.Content = append(paragraph.Content, &richNode{Type: "text", Text: strings.ToValidUTF8(line, "")})
			}
		}
		doc.Content = append(doc.Content, paragraph)
	}
	if len(doc.Content) == 0 {
		return richEmpty()
	}
	return RichText{doc}
}

var (
	richLineEnds   = strings.NewReplacer("\r\n", "\n", "\r", "\n", "\v", "\n", "\f", "\n", "\u0085", "\n", "\u2028", "\n", "\u2029", "\n")
	richParagraphs = regexp.MustCompile(`\n[ \t]*\n\s*`)
)

// IsZero says that there is no document, not even an empty one.
func (r RichText) IsZero() bool { return r.doc == nil }

// MarshalJSON writes the document, or null.
func (r RichText) MarshalJSON() ([]byte, error) { return json.Marshal(r.doc) }

// UnmarshalJSON reads what ReadRichText does.
func (r *RichText) UnmarshalJSON(given []byte) error {
	*r = ReadRichText(string(given))
	return nil
}

// JSON is the document as the editor's form field holds it. Of an empty one it
// is "".
func (r RichText) JSON() string {
	if r.Empty() {
		return ""
	}
	out, err := json.Marshal(r.doc)
	if err != nil {
		panic(fmt.Sprintf("moja: RichText: %v", err)) // only strings and numbers
	}
	return string(out)
}

// Empty says that nothing was written: no text, and no picture, line, table or
// mention either.
func (r RichText) Empty() bool { return r.doc == nil || !r.doc.something() }

func (n *richNode) something() bool {
	switch n.Type {
	case "image", "horizontalRule", "mention", "table":
		return true
	case "text":
		return strings.TrimSpace(n.Text) != ""
	}
	return slices.ContainsFunc(n.Content, (*richNode).something)
}

// Text is the words alone, one line for each paragraph, item or row: for a
// search, a preview or a notification.
func (r RichText) Text() string {
	if r.doc == nil {
		return ""
	}
	var b strings.Builder
	r.doc.plain(&b)
	return strings.TrimRightFunc(b.String(), func(c rune) bool { return c == '\n' || c == ' ' || c == '\t' })
}

func (n *richNode) plain(b *strings.Builder) {
	switch n.Type {
	case "text":
		b.WriteString(n.Text)
	case "hardBreak":
		b.WriteString("\n")
	case "mention":
		b.WriteString("@" + n.text("label"))
	case "image":
		b.WriteString(n.text("alt") + "\n")
	case "tableRow":
		for i, cell := range n.Content {
			if i > 0 {
				b.WriteString("\t")
			}
			var inside strings.Builder
			cell.plain(&inside)
			b.WriteString(strings.TrimSpace(strings.ReplaceAll(inside.String(), "\n", " ")))
		}
		b.WriteString("\n")
	default:
		for _, child := range n.Content {
			child.plain(b)
		}
		if n.Type == "paragraph" || n.Type == "heading" || n.Type == "codeBlock" {
			b.WriteString("\n")
		}
	}
}

// Mentions are the ids of the people who are mentioned, each once, in the order
// of the text.
func (r RichText) Mentions() []string {
	var ids []string
	var look func(*richNode)
	look = func(n *richNode) {
		if n.Type == "mention" && !slices.Contains(ids, n.text("id")) {
			ids = append(ids, n.text("id"))
		}
		for _, child := range n.Content {
			look(child)
		}
	}
	if r.doc != nil {
		look(r.doc)
	}
	return ids
}

// SetRichText puts a text into the editor with this id, in place of what is
// there. The zero value empties it, as after a comment was sent.
func SetRichText(id string, text RichText) JS {
	return Event("moja:rich-text-value", map[string]any{"id": id, "value": text.JSON()})
}

// AddRichTextImage puts a stored picture into the editor with this id, where the
// cursor is. alt says what it shows.
func AddRichTextImage(id, src, alt string) JS {
	return Event("moja:rich-text-image", map[string]any{"id": id, "src": src, "alt": alt})
}

// --- What is allowed ---------------------------------------------------------

func cleanRich(given any, depth int) *richNode {
	node, ok := given.(map[string]any)
	if !ok || depth > richDeepest {
		return nil
	}
	kind, _ := node["type"].(string)
	attrs, _ := node["attrs"].(map[string]any)
	switch kind {
	case "text":
		text, _ := node["text"].(string)
		if text == "" {
			return nil
		}
		return &richNode{Type: kind, Text: text, Marks: cleanRichMarks(node["marks"])}
	case "hardBreak", "horizontalRule":
		return &richNode{Type: kind}
	case "mention":
		id := richWord(attrs["id"])
		if id == "" {
			return nil
		}
		label := richWord(attrs["label"])
		if label == "" {
			label = id
		}
		return &richNode{Type: kind, Attrs: map[string]any{"id": id, "label": label}}
	case "image":
		src := richAddress(attrs["src"], "http", "https")
		if src == "" {
			return nil
		}
		kept := map[string]any{"src": src, "alt": richWord(attrs["alt"])}
		for _, side := range []string{"width", "height"} {
			if size := richNumber(attrs[side]); size >= 1 && size <= 4000 {
				kept[side] = size
			}
		}
		return &richNode{Type: kind, Attrs: kept}
	}

	allowed, ok := richChildren[kind]
	if !ok {
		return nil
	}
	made := &richNode{Type: kind, Attrs: cleanRichAttrs(kind, attrs)}
	content, _ := node["content"].([]any)
	for _, one := range content {
		child, _ := one.(map[string]any)
		if name, _ := child["type"].(string); !slices.Contains(allowed, name) {
			continue
		}
		if clean := cleanRich(child, depth+1); clean != nil {
			made.Content = append(made.Content, clean)
		}
	}
	if len(made.Content) == 0 {
		switch kind {
		case "bulletList", "orderedList", "taskList", "table", "tableRow", "blockquote":
			return nil // with nothing in it, it is no longer one
		case "listItem", "taskItem", "tableHeader", "tableCell":
			made.Content = []*richNode{{Type: "paragraph"}} // a line to write on
		}
	}
	return made
}

func cleanRichAttrs(kind string, given map[string]any) map[string]any {
	kept := map[string]any{}
	switch kind {
	case "heading", "paragraph":
		if align, _ := given["textAlign"].(string); oneOf(align, "center right left") {
			kept["textAlign"] = align
		}
		if kind == "heading" {
			level := richNumber(given["level"])
			if level < 1 || level > 3 {
				level = 2
			}
			kept["level"] = level
		}
	case "orderedList":
		if start := richNumber(given["start"]); start >= 2 && start <= 9999 {
			kept["start"] = start
		}
	case "taskItem":
		kept["checked"] = given["checked"] == true
	case "tableHeader", "tableCell":
		for _, span := range []string{"colspan", "rowspan"} {
			if n := richNumber(given[span]); n > 1 && n <= 100 {
				kept[span] = n
			}
		}
	}
	return kept
}

func cleanRichMarks(given any) []richMark {
	all, _ := given.([]any)
	var marks []richMark
	for _, one := range all {
		mark, _ := one.(map[string]any)
		name, _ := mark["type"].(string)
		var clean richMark
		switch {
		case name == "link":
			attrs, _ := mark["attrs"].(map[string]any)
			href := richAddress(attrs["href"], "http", "https", "mailto", "tel")
			if href == "" {
				continue
			}
			clean = richMark{Type: name, Attrs: map[string]string{"href": href}}
		case oneOf(name, "bold italic underline strike code highlight"):
			clean = richMark{Type: name}
		default:
			continue
		}
		same := func(m richMark) bool { return m.Type == clean.Type && m.Attrs["href"] == clean.Attrs["href"] }
		if !slices.ContainsFunc(marks, same) {
			marks = append(marks, clean)
		}
	}
	return marks
}

// A browser reads `java\nscript:` as `javascript:`, so an address with what it
// leaves out is none.
var richUnsafe = regexp.MustCompile(`[\x00-\x20\x7f"<>\\]`)

// richAddress is "" for an address that is not allowed. A path of this site
// starts with one slash: `//` and `/\` go to another site.
func richAddress(given any, schemes ...string) string {
	text, _ := given.(string)
	address := strings.TrimSpace(text)
	switch {
	case address == "" || !utf8.ValidString(address) || richUnsafe.MatchString(address) || strings.HasPrefix(address, "//"):
		return ""
	case address[0] == '/' || address[0] == '#':
		return address
	}
	scheme, rest, _ := strings.Cut(address, ":")
	if rest == "" || !slices.Contains(schemes, strings.ToLower(scheme)) {
		return ""
	}
	return address
}

// richWord is a text, or a whole number as text.
func richWord(given any) string {
	switch given := given.(type) {
	case string:
		return given
	case json.Number:
		if _, err := given.Int64(); err == nil {
			return given.String()
		}
	}
	return ""
}

// richNumber is 0 for what is no whole number.
func richNumber(given any) int {
	number, _ := given.(json.Number)
	n, _ := strconv.Atoi(number.String())
	return n
}

func (n *richNode) text(name string) string {
	text, _ := n.Attrs[name].(string)
	return text
}

// --- HTML: only ever of what cleanRich let through ----------------------------

var richEscape = strings.NewReplacer("&", "&amp;", "<", "&lt;", ">", "&gt;", `"`, "&quot;", "'", "&#39;")

// HTML is the document as HTML that is safe to put into a page or an e-mail. It
// writes the tags itself and escapes every text. In a page take the component
// RichTextContent.
func (r RichText) HTML() string {
	if r.doc == nil {
		return ""
	}
	var b strings.Builder
	r.doc.html(&b)
	return b.String()
}

func (n *richNode) html(b *strings.Builder) {
	around := func(before, after string) {
		b.WriteString(before)
		for _, child := range n.Content {
			child.html(b)
		}
		b.WriteString(after)
	}
	switch n.Type {
	case "doc":
		around("", "")
	case "text":
		n.htmlText(b)
	case "hardBreak":
		b.WriteString("<br>")
	case "horizontalRule":
		b.WriteString("<hr>")
	case "mention":
		fmt.Fprintf(b, `<span data-mention="%s">@%s</span>`, richEscape.Replace(n.text("id")), richEscape.Replace(n.text("label")))
	case "image":
		fmt.Fprintf(b, `<img src="%s" alt="%s"`, richEscape.Replace(n.text("src")), richEscape.Replace(n.text("alt")))
		n.htmlNumbers(b, "width", "height")
		b.WriteString(` loading="lazy">`)
	case "taskList":
		around("<ul data-tasks>", "</ul>")
	case "taskItem":
		checked := ""
		if n.Attrs["checked"] == true {
			checked = " checked"
		}
		around(fmt.Sprintf(`<li data-checked="%t"><label><input type="checkbox" disabled%s></label><div>`, checked != "", checked), "</div></li>")
	case "codeBlock":
		around("<pre><code>", "</code></pre>")
	case "table":
		around("<table><tbody>", "</tbody></table>")
	default:
		tag := richTags[n.Type]
		if n.Type == "heading" {
			tag = fmt.Sprintf("h%d", n.Attrs["level"])
		}
		b.WriteString("<" + tag)
		n.htmlNumbers(b, "colspan", "rowspan", "start")
		if align := n.text("textAlign"); align != "" {
			b.WriteString(` style="text-align:` + align + `"`)
		}
		around(">", "</"+tag+">")
	}
}

func (n *richNode) htmlNumbers(b *strings.Builder, names ...string) {
	for _, name := range names {
		if number, ok := n.Attrs[name].(int); ok {
			fmt.Fprintf(b, ` %s="%d"`, name, number)
		}
	}
}

func (n *richNode) htmlText(b *strings.Builder) {
	text := richEscape.Replace(n.Text)
	for _, mark := range richMarks {
		for _, one := range slices.Backward(n.Marks) {
			if one.Type != mark.name {
				continue
			}
			open := mark.tag
			if href := one.Attrs["href"]; mark.name == "link" {
				open += ` href="` + richEscape.Replace(href) + `"`
				// The page that opens cannot reach this one, and search engines do
				// not follow.
				if len(href) >= 4 && strings.EqualFold(href[:4], "http") {
					open += ` target="_blank" rel="noopener noreferrer nofollow"`
				}
			}
			text = "<" + open + ">" + text + "</" + mark.tag + ">"
			break
		}
	}
	b.WriteString(text)
}
