package moja

import (
	"encoding/json"
	"slices"
	"strings"
	"testing"
)

type node = map[string]any

func richDoc(nodes ...any) string {
	out, _ := json.Marshal(node{"type": "doc", "content": nodes})
	return string(out)
}
func richP(content ...any) node { return node{"type": "paragraph", "content": content} }
func richT(text string, marks ...any) node {
	return node{"type": "text", "text": text, "marks": marks}
}
func richLink(href any) node {
	return node{"type": "link", "attrs": node{"href": href}}
}
func richHTML(nodes ...any) string { return ReadRichText(richDoc(nodes...)).HTML() }

func TestRichTextHTML(t *testing.T) {
	item := node{"type": "listItem", "content": []any{richP(richT("one"))}}
	task := node{"type": "taskItem", "attrs": node{"checked": true}, "content": []any{richP(richT("x"))}}
	cell := node{"type": "tableCell", "attrs": node{"colspan": 2}, "content": []any{richP(richT("c"))}}
	centred := richP(richT("m"))
	centred["attrs"] = node{"textAlign": "center"}
	code, bold := node{"type": "code"}, node{"type": "bold"}
	for want, given := range map[string]node{
		"<p>Hello</p>":                           richP(richT("Hello")),
		"<h2>A</h2>":                             {"type": "heading", "attrs": node{"level": 2}, "content": []any{richT("A")}},
		"<ul><li><p>one</p></li></ul>":           {"type": "bulletList", "content": []any{item}},
		`<ol start="3"><li><p>one</p></li></ol>`: {"type": "orderedList", "attrs": node{"start": 3}, "content": []any{item}},
		`<ul data-tasks><li data-checked="true"><label><input type="checkbox" disabled checked></label><div><p>x</p></div></li></ul>`: {
			"type": "taskList", "content": []any{task},
		},
		"<pre><code>a &lt; b</code></pre>": {"type": "codeBlock", "content": []any{richT("a < b")}},
		`<table><tbody><tr><td colspan="2"><p>c</p></td></tr></tbody></table>`: {
			"type": "table", "content": []any{node{"type": "tableRow", "content": []any{cell}}},
		},
		`<p style="text-align:center">m</p>`: centred,
		// The marks stand in one order, whatever the order in which they came.
		`<p><a href="/a"><strong><code>x</code></strong></a></p>`:                                     richP(richT("x", code, bold, richLink("/a"))),
		`<p><a href="/b"><strong><code>x</code></strong></a></p>`:                                     richP(richT("x", richLink("/b"), bold, code)),
		`<p><a href="https://a.example" target="_blank" rel="noopener noreferrer nofollow">x</a></p>`: richP(richT("x", richLink("https://a.example"))),
		`<img src="/a.png" alt="a" width="20" loading="lazy">`: {
			"type": "image", "attrs": node{"src": "/a.png", "alt": "a", "width": 20, "height": 9000},
		},
	} {
		if got := richHTML(given); got != want {
			t.Errorf("got  %s\nwant %s", got, want)
		}
	}
}

func TestRichTextEscapes(t *testing.T) {
	evil := `<script>alert("1")</script>`
	for _, given := range []node{
		richP(richT(evil)),
		richP(node{"type": "mention", "attrs": node{"id": `"><b>`, "label": evil}}),
		{"type": "image", "attrs": node{"src": "/a.png", "alt": `" onerror="x`}},
		{"type": "codeBlock", "content": []any{richT(evil)}},
	} {
		got := richHTML(given)
		for _, bad := range []string{"<script", "<b>", `" onerror`} {
			if strings.Contains(got, bad) {
				t.Errorf("%s in %s", bad, got)
			}
		}
	}
}

func TestRichTextAddresses(t *testing.T) {
	for _, good := range strings.Fields("https://a.example/b?c=1&d=2 http://a.example mailto:a@b.example tel:+255700 /orders/1 #top HTTPS://A.example") {
		if got := richHTML(richP(richT("x", richLink(good)))); !strings.Contains(got, `href="`+strings.ReplaceAll(good, "&", "&amp;")+`"`) {
			t.Errorf("%s: lost in %s", good, got)
		}
	}
	for _, bad := range []any{
		"javascript:alert(1)", "JaVaScRiPt:alert(1)", " javascript:alert(1)", "java\nscript:alert(1)", "java\tscript:alert(1)",
		"\x01javascript:alert(1)", "data:text/html,<script>", "vbscript:x", "//evil.example", `/\evil.example`, `\\evil.example`,
		"javascript&colon;alert(1)", `https://a"onclick="x`, nil, node{}, "", "https:", 7,
	} {
		if got := richHTML(richP(richT("x", richLink(bad)))); got != "<p>x</p>" {
			t.Errorf("link %q: %s", bad, got)
		}
	}
	for _, bad := range []any{"data:image/svg+xml,<svg onload=x>", "javascript:x", "mailto:a@b.example", nil} {
		if got := richHTML(richP(richT("a")), node{"type": "image", "attrs": node{"src": bad}}); got != "<p>a</p>" {
			t.Errorf("picture %q: %s", bad, got)
		}
	}
}

func TestReadRichText(t *testing.T) {
	if got := ReadRichText(richDoc(richP(richT("Hello")))).Text(); got != "Hello" {
		t.Errorf("read as %q", got)
	}
	for _, none := range []string{"no json", "[1]", "", "null", `{"type":"script"}`, richDoc() + "x"} {
		if !ReadRichText(none).IsZero() {
			t.Errorf("%q is a document", none)
		}
	}

	extra := richP(richT("a"))
	extra["onclick"], extra["attrs"] = "x", node{"class": "x"}
	got := ReadRichText(richDoc(
		node{"type": "iframe", "attrs": node{"src": "https://a.example"}}, extra, node{"type": "tableRow", "content": []any{}},
		richT("loose"), nil, 3,
	))
	if want := `{"type":"doc","content":[{"type":"paragraph","content":[{"type":"text","text":"a"}]}]}`; got.JSON() != want {
		t.Errorf("got  %s\nwant %s", got.JSON(), want)
	}

	once := ReadRichText(richDoc(richP(richT("x", richLink("/a"), node{"type": "bold"})), node{"type": "bulletList"}))
	if again := ReadRichText(once.JSON()); again.JSON() != once.JSON() || once.JSON() == "" {
		t.Errorf("first %s\nthen %s", once.JSON(), again.JSON())
	}

	// As a column of a database gives it.
	var row struct{ Body RichText }
	if err := json.Unmarshal([]byte(`{"Body":`+once.JSON()+`}`), &row); err != nil || row.Body.JSON() != once.JSON() {
		t.Errorf("from JSON: %v, %s", err, row.Body.JSON())
	}

	deep := richP(richT("x"))
	for range 1000 {
		deep = node{"type": "blockquote", "content": []any{deep}}
	}
	if !ReadRichText(richDoc(deep)).Empty() {
		t.Error("a thousand levels were read")
	}
}

func TestRichTextEmpty(t *testing.T) {
	for given, empty := range map[string]bool{
		"": true, richDoc(): true, richDoc(richP(), richP(richT("  "))): true,
		richDoc(richP(richT("a"))): false, richDoc(node{"type": "horizontalRule"}): false,
	} {
		if got := ReadRichText(given); got.Empty() != empty || (got.JSON() == "") != empty {
			t.Errorf("%s: Empty is %t, JSON %q", given, got.Empty(), got.JSON())
		}
	}
}

func TestRichTextWords(t *testing.T) {
	mention := node{"type": "mention", "attrs": node{"id": 7, "label": "Neema"}}
	row := node{"type": "tableRow", "content": []any{
		node{"type": "tableCell", "content": []any{richP(richT("a"))}}, node{"type": "tableCell", "content": []any{richP(richT("b"))}},
	}}
	words := richP(richT("Hello "), mention, node{"type": "hardBreak"}, richT("there"))
	doc := ReadRichText(richDoc(words, words, node{"type": "table", "content": []any{row}}))
	if want := "Hello @Neema\nthere\nHello @Neema\nthere\na\tb"; doc.Text() != want {
		t.Errorf("got %q, want %q", doc.Text(), want)
	}
	if got := doc.Mentions(); !slices.Equal(got, []string{"7"}) {
		t.Errorf("mentions %q", got)
	}
	if got := NewRichText("One\r\ntwo\n\n\nThree").HTML(); got != "<p>One<br>two</p><p>Three</p>" {
		t.Errorf("from text: %s", got)
	}
	if !NewRichText("").Empty() || NewRichText("").IsZero() {
		t.Error("no text is an empty document")
	}
}
