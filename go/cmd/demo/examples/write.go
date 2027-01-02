package examples

import (
	"bytes"
	"log"
	"net/http"

	"github.com/a-h/templ"

	"github.com/algolab-cloud/mojaui/go/moja"
)

// Write draws everything before it answers, so that a mistake in the props of a
// component is an error and not half a page.
func Write(w http.ResponseWriter, r *http.Request, js moja.JS, parts ...templ.Component) error {
	var body bytes.Buffer
	for _, part := range parts {
		if err := part.Render(r.Context(), &body); err != nil {
			log.Print(err)
			return err
		}
	}
	if err := moja.Trigger(w, js); err != nil {
		return err
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	_, err := body.WriteTo(w)
	return err
}
