package examples

import (
	"net/http"
	"strconv"
	"strings"
	"unicode/utf8"

	"github.com/algolab-cloud/mojaui/go/moja"
)

func init() {
	Routes["POST /orders"] = createOrder
	Routes["POST /examples/htmx/server_open"] = serverOpen
	Routes["POST /examples/htmx/invite"] = saveInvite
	Routes["POST /examples/htmx/invite/validate"] = validateInvite
	Routes["POST /examples/htmx/fruit"] = func(w http.ResponseWriter, r *http.Request) {
		write(w, r, moja.JS{}, fruitForm(r.FormValue("name"), r.FormValue("fruit")))
	}
	Routes["POST /examples/htmx/pick"] = func(w http.ResponseWriter, r *http.Request) {
		if value := r.FormValue("set"); value != "" {
			write(w, r, moja.SetValue("server-fruit", strings.TrimPrefix(value, "none")))
			return
		}
		write(w, r, moja.JS{}, picked(r.FormValue("id"), r.FormValue("value")))
	}
}

type invite struct{ name, email string }

func inviteOf(r *http.Request) invite {
	return invite{r.FormValue("profile[name]"), r.FormValue("profile[email]")}
}

// While the person is still at it, an empty field is not wrong yet.
func (i invite) errors(r *http.Request, saving bool) map[string][]string {
	errs := map[string][]string{}
	name, email := strings.TrimSpace(i.name), strings.TrimSpace(i.email)
	if utf8.RuneCountInString(name) < 2 && (saving || name != "") {
		errs["name"] = []string{tr(r.Context(), "Name must be at least 2 characters.")}
	}
	if email != "" && !strings.Contains(email, "@") {
		errs["email"] = []string{tr(r.Context(), "Enter a valid email address.")}
	}
	return errs
}

func validateInvite(w http.ResponseWriter, r *http.Request) {
	i := inviteOf(r)
	write(w, r, moja.JS{}, inviteFields(i, i.errors(r, false)))
}

func saveInvite(w http.ResponseWriter, r *http.Request) {
	i := inviteOf(r)
	if errs := i.errors(r, true); len(errs) > 0 {
		write(w, r, moja.JS{}, inviteForm(i, errs))
		return
	}
	write(w, r, moja.Close("dialog-form"), inviteForm(invite{}, nil), invited(i.name, true))
}

func serverOpen(w http.ResponseWriter, r *http.Request) {
	closes, _ := strconv.Atoi(r.FormValue("closes"))
	open := r.FormValue("open") == "true"
	var js moja.JS
	switch r.FormValue("do") {
	case "open":
		open, js = true, moja.Open("dialog-server")
	case "close":
		open, js = false, moja.Close("dialog-server")
	default: // the person did it
		if !open {
			closes++
		}
	}
	write(w, r, js, serverState(open, closes, true))
}

func createOrder(w http.ResponseWriter, r *http.Request) {
	o := order{r.FormValue("customer"), r.FormValue("email"), r.FormValue("status")}
	errs := map[string][]string{}
	if strings.TrimSpace(o.customer) == "" {
		errs["customer"] = []string{"Enter a name."}
	}
	if !strings.Contains(o.email, "@") {
		errs["email"] = []string{"Enter a valid email address."}
	}
	if o.status == "" {
		errs["status"] = []string{"Choose a status."}
	}
	if len(errs) > 0 {
		write(w, r, moja.JS{}, orderForm(o, errs))
		return
	}
	write(w, r, moja.JS{}, orderForm(order{}, nil), newOrder(o))
}
