package moja

import "github.com/a-h/templ"

// PatchLink are the attributes of an <a> whose page is the one that is open,
// with another query, such as the next page of a table: htmx asks for it, the
// answer goes where hx-target and hx-swap around the link say, and the address
// changes. It is a link of its own where htmx is not there. What is a page of
// its own needs only an href.
func PatchLink(href string) templ.Attributes {
	return templ.Attributes{"href": href, "hx-get": href, "hx-push-url": "true"}
}
