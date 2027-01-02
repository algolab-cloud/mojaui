package moja

import (
	"fmt"
	"slices"
	"strings"
	"time"
)

// Toast is a short message in a corner of the page. The page needs a Toaster.
// The text is shown as text, never as HTML.
//
//	moja.Trigger(w, moja.Toast{Title: "Saved", Variant: "success"}.Show())
type Toast struct {
	Title       string
	Description string
	// Variant: default, success, info, warning, error or loading. A loading
	// toast stays until one with the same ID takes its place.
	Variant string
	// Duration is how long it stays. Without it the Toaster's holds.
	Duration time.Duration
	// Stay keeps it until the person closes it.
	Stay bool
	// ID: a toast with the ID of one on the page takes its place.
	ID string
	// Action is the text of a button. It posts to ActionPost with the ID of the
	// toast as "id", and closes the toast.
	Action     string
	ActionPost string
	// ActionTarget is the CSS selector of an element in the part of the page
	// that the answer is for.
	ActionTarget string
}

var toastVariants = []string{"default", "success", "info", "warning", "error", "loading"}

// Show is the command that shows it. It panics for a Variant that does not
// exist, or an Action without ActionPost.
func (t Toast) Show() JS {
	payload := map[string]any{"title": t.Title}
	for name, value := range map[string]string{"description": t.Description, "variant": t.Variant, "id": t.ID} {
		if value != "" {
			payload[name] = value
		}
	}
	if t.Variant != "" && !slices.Contains(toastVariants, t.Variant) {
		panic(fmt.Sprintf("moja: Toast: Variant %q must be one of %s", t.Variant, strings.Join(toastVariants, ", ")))
	}
	switch {
	case t.Stay:
		payload["duration"] = "infinity"
	case t.Duration > 0:
		payload["duration"] = t.Duration.Milliseconds()
	}
	if (t.Action == "") != (t.ActionPost == "") {
		panic("moja: Toast: Action and ActionPost go together")
	}
	if t.Action != "" {
		action := map[string]any{"label": t.Action, "event": t.ActionPost}
		if t.ActionTarget != "" {
			action["target"] = t.ActionTarget
		}
		payload["action"] = action
	}
	return Event("moja:toast", payload)
}

// DismissToast closes the toast with this ID.
func DismissToast(id string) JS { return Event("moja:toast-dismiss", map[string]any{"id": id}) }
