package moja

import (
	"net/http/httptest"
	"net/url"
	"strings"
	"testing"
)

func TestTrigger(t *testing.T) {
	w := httptest.NewRecorder()
	if err := Trigger(w, Close("edit"), SetValue("city.name", "Zoë")); err != nil {
		t.Fatal(err)
	}
	if err := Trigger(w, Event("done", nil)); err != nil {
		t.Fatal(err)
	}
	want := `[["dispatch",{"event":"moja:close","to":"#edit"}],` +
		`["dispatch",{"detail":{"value":"Zo\u00eb"},"event":"moja:set-value","to":"[id=\"city.name\"]"}],` +
		`["event",{"name":"done","payload":null}]]`
	if got := w.Header().Get("Moja-Trigger"); got != want {
		t.Errorf("got  %s\nwant %s", got, want)
	}
	w = httptest.NewRecorder()
	if err := Trigger(w, JS{}); err != nil || len(w.Header()) != 0 {
		t.Errorf("nothing to do, yet a header: %v %v", w.Header(), err)
	}
}

func TestPost(t *testing.T) {
	first := Post("/a").Value("id", 1)
	second := first.Value("name", "x").Target("closest tr").Swap("outerHTML")
	if got, want := first.String(), `[["push",{"event":"/a","value":{"id":1}}]]`; got != want {
		t.Errorf("changed by what was made from it: %s", got)
	}
	want := `[["push",{"event":"/a","swap":"outerHTML","target":"closest tr","value":{"id":1,"name":"x"}}]]`
	if got := second.String(); got != want {
		t.Errorf("got  %s\nwant %s", got, want)
	}
	if got, want := Focus("find input").String(), `[["focus",{"to":{"inner":"input"}}]]`; got != want {
		t.Errorf("got  %s\nwant %s", got, want)
	}
}

func TestOnClick(t *testing.T) {
	var out strings.Builder
	root := Root(RootProps{ID: "x", Strategy: "attrs", Attrs: OnClick(Open(`a"</b>`))})
	if err := root.Render(t.Context(), &out); err != nil {
		t.Fatal(err)
	}
	got := out.String()
	if !strings.Contains(got, `phx-click="[[&#34;dispatch`) || !strings.Contains(got, "moja:open") {
		t.Errorf("no command in %s", got)
	}
	if one := OnClick(Post("save"))["phx-click"]; one != "save" {
		t.Errorf("a Post alone is %q", one)
	}
	if strings.Contains(got, "</b>") || strings.Contains(got, "sanitization") {
		t.Errorf("not safe: %s", got)
	}
}

func TestMessages(t *testing.T) {
	ctx := WithLocale(t.Context(), "sw")
	if got := T(ctx, "Close"); got != "Funga" {
		t.Errorf("sw: %q", got)
	}
	if got := T(t.Context(), "Close"); got != "Close" {
		t.Errorf("en: %q", got)
	}
	AddMessages("fr", Messages{"Close": "Fermer", "1 row": Plural("1 ligne", "%{count} lignes")})
	fr := WithLocale(ctx, "fr")
	if got := T(fr, "Close"); got != "Fermer" {
		t.Errorf("fr: %q", got)
	}
	for count, want := range map[int]string{1: "1 ligne", 3: "3 lignes"} {
		if got := TN(fr, "1 row", "%{count} rows", count); got != want {
			t.Errorf("fr: %q, not %q", got, want)
		}
	}
	if got := TN(t.Context(), "1 row", "%{count} rows", 0); got != "0 rows" {
		t.Errorf("en: %q", got)
	}
	if got := T(t.Context(), "Page %{page} of %{pages}", "page", 2, "pages", 9); got != "Page 2 of 9" {
		t.Errorf("en: %q", got)
	}
}

func TestUsedOfAList(t *testing.T) {
	form := url.Values{"post[tags][]": {""}, "post[_unused_tags][]": {""}, "post[days][]": {""}, "_unused_all[]": {""}, "all[]": {""}}
	if Used(form, "post[tags][]") || !Used(form, "post[days][]") || Used(form, "all[]") {
		t.Errorf("tags %v, days %v, all %v", Used(form, "post[tags][]"), Used(form, "post[days][]"), Used(form, "all[]"))
	}
}

func TestUsed(t *testing.T) {
	form := url.Values{"name": {""}, "_unused_name": {""}, "email": {""}}
	if Used(form, "name") || !Used(form, "email") || Used(form, "city") {
		t.Errorf("name %v, email %v, city %v", Used(form, "name"), Used(form, "email"), Used(form, "city"))
	}
}
