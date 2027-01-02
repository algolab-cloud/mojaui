package moja

import (
	"strconv"

	"github.com/a-h/templ"
)

// StreamOptions say what an answer does to a list that is a stream.
type StreamOptions struct {
	// Reset takes away all that the answer does not name.
	Reset bool
	// Limit keeps the first so many, or the last when it is below 0.
	Limit int
}

// Stream makes a list one that grows: an answer (hx-swap="patch") names only
// what is new or has changed, and the rest stays on the page. The list and each
// child need an id. It is phx-update="stream" of LiveView; the server keeps no
// copy.
func Stream(o StreamOptions) templ.Attributes {
	attrs := templ.Attributes{"phx-update": "stream"}
	if o.Reset {
		attrs["data-stream-reset"] = true
	}
	if o.Limit != 0 {
		attrs["data-stream-limit"] = strconv.Itoa(o.Limit)
	}
	return attrs
}

// StreamAt puts a new child at this place, 0 for the first. Without it a new
// child comes last.
func StreamAt(place int) templ.Attributes {
	return templ.Attributes{"data-stream-at": strconv.Itoa(place)}
}

// StreamDelete takes the child with this id away: an empty element with the
// same id and this attribute is enough.
func StreamDelete() templ.Attributes { return templ.Attributes{"data-stream-delete": true} }
