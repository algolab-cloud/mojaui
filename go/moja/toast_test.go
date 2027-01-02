package moja

import (
	"testing"
	"time"
)

func TestToast(t *testing.T) {
	for _, c := range []struct {
		js   JS
		want string
	}{
		{Toast{Title: "Saved"}.Show(), `[["event",{"name":"moja:toast","payload":{"title":"Saved"}}]]`},
		{
			Toast{Title: "A", Description: "b", Variant: "loading", ID: "up", Duration: 2 * time.Second}.Show(),
			`[["event",{"name":"moja:toast","payload":{"description":"b","duration":2000,"id":"up","title":"A","variant":"loading"}}]]`,
		},
		{
			Toast{Title: "A", Stay: true, Action: "Undo", ActionPost: "undo", ActionTarget: "#list"}.Show(),
			`[["event",{"name":"moja:toast","payload":{"action":{"event":"undo","label":"Undo","target":"#list"},"duration":"infinity","title":"A"}}]]`,
		},
		{DismissToast("up"), `[["event",{"name":"moja:toast-dismiss","payload":{"id":"up"}}]]`},
	} {
		if got := c.js.String(); got != c.want {
			t.Errorf("got  %s\nwant %s", got, c.want)
		}
	}
	for name, toast := range map[string]Toast{
		"a variant that does not exist": {Title: "A", Variant: "nope"},
		"an action without an address":  {Title: "A", Action: "Undo"},
	} {
		func() {
			defer func() {
				if recover() == nil {
					t.Errorf("%s: no panic", name)
				}
			}()
			toast.Show()
		}()
	}
}
