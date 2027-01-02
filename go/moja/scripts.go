package moja

import (
	"embed"
	"io/fs"
	"net/http"
	"net/url"
	"strings"
)

//go:embed js
var scripts embed.FS

// Scripts serves the scripts of a page. It loads two, in this order:
//
//	vendor/htmx.min.js   htmx 2.0.11
//	htmx.js              what the components need beside htmx. It loads the
//	                     others: the widgets, and the scripts of components
//
//	mux.Handle("GET /moja/", http.StripPrefix("/moja/", moja.Scripts()))
func Scripts() http.Handler {
	files, err := fs.Sub(scripts, "js")
	if err != nil {
		panic(err)
	}
	return http.FileServerFS(files)
}

// Used says whether the person has touched a field of a form that was sent
// while they were still at it (On("change")). Show the errors of a field only
// then. A form that was submitted has all its fields used.
func Used(form url.Values, name string) bool {
	at := strings.LastIndexByte(strings.TrimSuffix(name, "[]"), '[') + 1
	_, unused := form[name[:at]+"_unused_"+name[at:]]
	return form.Has(name) && !unused
}
