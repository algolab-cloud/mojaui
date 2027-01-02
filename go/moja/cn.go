// Package moja is the core of mojaui for Go: class merging, variants, the
// built-in texts, the wrapper around UI SDK elements and the htmx bridge. The
// components themselves are in the package ui.
package moja

import (
	"slices"
	"strings"
)

// CN joins class strings and leaves out each Tailwind class that a later one
// replaces, so that the later class wins. A component puts the caller's class
// last. The order stays as written. A class that CN does not know is kept.
func CN(classes ...string) string {
	all := strings.Fields(strings.Join(classes, " "))
	decided := map[string]bool{}
	var kept []string
	for _, class := range slices.Backward(all) {
		modifiers, base := splitClass(class)
		properties := propertiesOf(base)
		replaced := len(properties) > 0
		for _, property := range properties {
			replaced = replaced && decided[modifiers+property]
		}
		if replaced {
			continue
		}
		for _, property := range properties {
			decided[modifiers+property] = true
		}
		kept = append(kept, class)
	}
	slices.Reverse(kept)
	return strings.Join(kept, " ")
}

// splitClass takes `hover:focus:-mt-2/3!` apart: its modifiers, in one order
// however they were written, and the name `mt-2`.
func splitClass(class string) (modifiers, base string) {
	var found []string
	depth, start, slash := 0, 0, -1
	for i := range len(class) {
		switch class[i] {
		case '[', '(':
			depth++
		case ']', ')':
			depth--
		case ':':
			if depth == 0 {
				found = append(found, class[start:i])
				start, slash = i+1, -1
			}
		case '/':
			if depth == 0 {
				slash = i
			}
		}
	}
	base = class[start:]
	if slash >= 0 {
		base = class[start:slash]
	}
	important := strings.HasPrefix(base, "!") || strings.HasSuffix(class, "!")
	base = strings.TrimPrefix(strings.Trim(base, "!"), "-")

	// `hover:focus:` is `focus:hover:`. Around a selector of one's own, such as
	// `[&_svg]:` or `*:`, the order has a meaning.
	for from := 0; from < len(found); {
		to := from
		for to < len(found) && !strings.HasPrefix(found[to], "[") && !strings.HasPrefix(found[to], "*") {
			to++
		}
		slices.Sort(found[from:to])
		from = to + 1
	}
	if important {
		found = append(found, "!")
	}
	return strings.Join(found, ":") + " ", base
}

// propertiesOf is what a class sets, as names that only have to be the same for
// two classes that replace each other.
func propertiesOf(base string) []string {
	if name, _, ok := strings.Cut(base, ":"); ok && strings.HasPrefix(name, "[") {
		return []string{name} // [--card-spacing:1rem]
	}
	if property, ok := keywords[base]; ok {
		return strings.Fields(property)
	}
	// The longest prefix counts: min-h before min. What is in brackets is value.
	end := len(base)
	if bracket := strings.IndexAny(base, "[("); bracket >= 0 {
		end = bracket
	}
	for prefix := strings.TrimSuffix(base[:end], "-"); prefix != ""; {
		value := strings.TrimPrefix(base[len(prefix):], "-")
		if properties, ok := prefixes[prefix]; ok && value != "" {
			return strings.Fields(properties)
		}
		if decide, ok := ambiguous[prefix]; ok && (value != "" || oneOf(prefix, bare)) {
			return strings.Fields(decide(value))
		}
		cut := strings.LastIndexByte(prefix, '-')
		if cut < 0 {
			break
		}
		prefix = prefix[:cut]
	}
	return nil
}
