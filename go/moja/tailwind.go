package moja

import "strings"

// What Tailwind 4's classes set. A class that sets several things names them
// all, so `p-4` replaces an earlier `px-2`, and not the other way round.

// keywords are whole classes.
var keywords = index(map[string]string{
	"display": "block inline-block inline flex inline-flex grid inline-grid contents hidden flow-root " +
		"list-item table inline-table table-row table-cell table-caption",
	"position":        "static fixed absolute relative sticky",
	"visibility":      "visible invisible collapse",
	"isolation":       "isolate isolation-auto",
	"font-style":      "italic not-italic",
	"text-transform":  "uppercase lowercase capitalize normal-case",
	"decoration-line": "underline overline line-through no-underline",
	"smoothing":       "antialiased subpixel-antialiased",
	"sr":              "sr-only not-sr-only",
	"box-sizing":      "box-border box-content",
	"table-layout":    "table-auto table-fixed",
	"border-collapse": "border-collapse border-separate",
	"numeric-spacing": "tabular-nums proportional-nums",

	// Also a prefix, and a class without a value.
	"transition": "transition",
	"grow":       "grow",
	"shrink":     "shrink",
	"blur":       "blur",
	"resize":     "resize",

	"overflow-x overflow-y text-overflow whitespace": "truncate",
	"tl tr bl br ss se es ee":                        "rounded",
	"tl tr":                                          "rounded-t",
	"bl br":                                          "rounded-b",
})

// index turns {property: "class class"} round.
func index(classes map[string]string) map[string]string {
	properties := map[string]string{}
	for property, names := range classes {
		for name := range strings.FieldsSeq(names) {
			properties[name] = property
		}
	}
	return properties
}

// prefixes come before a value that does not matter. Without one it is not a
// class of Tailwind: `start` may be one of the app's own.
var prefixes = map[string]string{
	"p": "pt pb pl pr ps pe", "px": "pl pr", "py": "pt pb",
	"pt": "pt", "pb": "pb", "pl": "pl", "pr": "pr", "ps": "ps", "pe": "pe",
	"m": "mt mb ml mr ms me", "mx": "ml mr", "my": "mt mb",
	"mt": "mt", "mb": "mb", "ml": "ml", "mr": "mr", "ms": "ms", "me": "me",
	"space-x": "space-x", "space-y": "space-y",

	"size": "w h", "w": "w", "h": "h",
	"min-w": "min-w", "max-w": "max-w", "min-h": "min-h", "max-h": "max-h",
	"aspect": "aspect", "columns": "columns",

	"inset": "top bottom left right start end", "inset-x": "left right", "inset-y": "top bottom",
	"inset-s": "start", "inset-e": "end",
	"top": "top", "bottom": "bottom", "left": "left", "right": "right", "start": "start", "end": "end",
	"z": "z", "order": "order", "float": "float", "clear": "clear",

	"grow": "grow", "shrink": "shrink", "basis": "basis",
	"grid-cols": "grid-cols", "grid-rows": "grid-rows", "grid-flow": "grid-flow",
	"auto-cols": "auto-cols", "auto-rows": "auto-rows",
	// `col-start-2 col-span-3` work together, in either order.
	"col": "col", "col-start": "col-start", "col-end": "col-end",
	"row": "row", "row-start": "row-start", "row-end": "row-end",
	"gap": "gap-x gap-y", "gap-x": "gap-x", "gap-y": "gap-y",
	"justify": "justify-content", "justify-items": "justify-items", "justify-self": "justify-self",
	"items": "align-items", "self": "align-self",
	"place-content": "justify-content align-content", "place-items": "justify-items align-items",
	"place-self": "justify-self align-self",

	"overflow": "overflow-x overflow-y", "overflow-x": "overflow-x", "overflow-y": "overflow-y",
	"overscroll": "overscroll-x overscroll-y", "overscroll-x": "overscroll-x", "overscroll-y": "overscroll-y",
	"line-clamp": "line-clamp display overflow-x overflow-y",

	"rounded": "tl tr bl br ss se es ee", "rounded-t": "tl tr", "rounded-b": "bl br",
	"rounded-l": "tl bl", "rounded-r": "tr br", "rounded-s": "ss es", "rounded-e": "se ee",
	"rounded-tl": "tl", "rounded-tr": "tr", "rounded-bl": "bl", "rounded-br": "br",
	"rounded-ss": "ss", "rounded-se": "se", "rounded-es": "es", "rounded-ee": "ee",
	"border-spacing": "border-spacing", "outline-offset": "outline-offset",

	"leading": "line-height", "tracking": "tracking", "indent": "indent", "align": "vertical-align",
	"whitespace": "whitespace", "break": "break", "hyphens": "hyphens", "underline-offset": "underline-offset",

	"opacity": "opacity", "fill": "fill", "accent": "accent", "caret": "caret",
	"from": "from", "via": "via", "to": "to", "bg-clip": "bg-clip", "bg-origin": "bg-origin",
	"bg-blend": "bg-blend", "mix-blend": "mix-blend", "blur": "blur", "backdrop-blur": "backdrop-blur",

	"transition": "transition", "duration": "duration", "delay": "delay", "ease": "ease", "animate": "animate",
	"translate": "translate-x translate-y", "translate-x": "translate-x", "translate-y": "translate-y",
	"scale": "scale-x scale-y", "scale-x": "scale-x", "scale-y": "scale-y",
	"rotate": "rotate", "origin": "origin", "will-change": "will-change",

	"cursor": "cursor", "select": "select", "pointer-events": "pointer-events", "resize": "resize",
	"appearance": "appearance", "touch": "touch",
}

// ambiguous prefixes set one thing or another, and the value tells which. Some
// have a class without a value: border, ring, outline, shadow.
var ambiguous = map[string]func(value string) string{
	"text": func(v string) string {
		switch {
		case oneOf(v, "left center right justify start end"):
			return "text-align"
		case oneOf(v, "wrap nowrap balance pretty"):
			return "text-wrap"
		case oneOf(v, "ellipsis clip"):
			return "text-overflow"
		case isSize(v) || isLength(v):
			return "font-size line-height"
		}
		return "text-colour"
	},
	"font": func(v string) string {
		if isLength(v) || oneOf(v, "thin extralight light normal medium semibold bold extrabold black") {
			return "font-weight"
		}
		return "font-family"
	},
	"bg": func(v string) string {
		first, _, _ := strings.Cut(strings.Trim(v, "[("), "-")
		switch {
		case oneOf(v, "auto cover contain"):
			return "bg-size"
		case oneOf(first, "center top bottom left right"):
			return "bg-position"
		case oneOf(v, "fixed local scroll"):
			return "bg-attachment"
		case first == "repeat" || v == "no-repeat":
			return "bg-repeat"
		case oneOf(first, "linear radial conic") && v[0] != '[':
			// A gradient is the whole background, as in the LiveView edition:
			// bg-primary does not shine through the one that replaces it.
			return "bg-colour"
		case oneOf(first, "none gradient repeating linear radial conic") ||
			strings.HasPrefix(v, "[url(") || strings.HasPrefix(v, "(image:"):
			return "bg-image"
		}
		return "bg-colour"
	},
	"border":   border("t b l r s e"),
	"border-x": border("l r s e"), "border-y": border("t b"),
	"border-t": border("t"), "border-b": border("b"), "border-l": border("l"), "border-r": border("r"),
	"border-s": border("s"), "border-e": border("e"),
	"divide-x": func(string) string { return "divide-x" },
	"divide-y": func(string) string { return "divide-y" },
	"divide":   func(v string) string { return pick(oneOf(v, lineStyles), "divide-style", "divide-colour") },
	"ring": func(v string) string {
		if v == "inset" {
			return "ring-inset"
		}
		return pick(isLength(v), "ring-width", "ring-colour")
	},
	"ring-offset": func(v string) string { return pick(isLength(v), "ring-offset-width", "ring-offset-colour") },
	"outline": func(v string) string {
		if oneOf(v, lineStyles) {
			return "outline-style"
		}
		return pick(isLength(v), "outline-width", "outline-colour")
	},
	"shadow": func(v string) string {
		shape := v == "" || v == "none" || v == "inner" || isSize(v) || strings.HasPrefix(v, "[")
		return pick(shape, "shadow", "shadow-colour")
	},
	"stroke": func(v string) string { return pick(isLength(v), "stroke-width", "stroke-colour") },
	"decoration": func(v string) string {
		if oneOf(v, lineStyles+" wavy") {
			return "decoration-style"
		}
		return pick(isLength(v) || v == "from-font", "decoration-width", "decoration-colour")
	},
	"flex": func(v string) string {
		switch {
		case oneOf(v, "row col row-reverse col-reverse"):
			return "flex-direction"
		case oneOf(v, "wrap nowrap wrap-reverse"):
			return "flex-wrap"
		}
		return "grow shrink basis"
	},
	"object": func(v string) string {
		return pick(oneOf(v, "contain cover fill none scale-down"), "object-fit", "object-position")
	},
	"content": func(v string) string {
		return pick(oneOf(v, "normal center start end between around evenly baseline stretch"), "align-content", "content")
	},
	"list": func(v string) string { return pick(oneOf(v, "inside outside"), "list-position", "list-type") },
}

const bare = "border border-x border-y border-t border-b border-l border-r border-s border-e " +
	"divide-x divide-y ring outline shadow"

const lineStyles = "solid dashed dotted double hidden none"

func border(sides string) func(string) string {
	on := func(kind string) string {
		return kind + strings.ReplaceAll(sides, " ", " "+kind)
	}
	return func(v string) string {
		if oneOf(v, lineStyles) {
			return "border-style"
		}
		return pick(isLength(v), on("border-width-"), on("border-colour-"))
	}
}

func pick(condition bool, yes, no string) string {
	if condition {
		return yes
	}
	return no
}

func oneOf(value, list string) bool {
	for word := range strings.FieldsSeq(list) {
		if word == value {
			return true
		}
	}
	return false
}

// isSize: xs, sm, base, … 9xl.
func isSize(v string) bool {
	return oneOf(strings.TrimLeft(v, "0123456789"), "xs sm base md lg xl")
}

// isLength: nothing (`border`), a number, or brackets that hold one. A variable
// alone, `(--name)`, is a colour, as it is to Tailwind.
func isLength(v string) bool {
	if v == "" || v == "px" {
		return true
	}
	v = strings.TrimLeft(v, "[(")
	for _, start := range []string{"length:", "number:", "calc(", "clamp(", "min(", "max("} {
		if strings.HasPrefix(v, start) {
			return true
		}
	}
	v = strings.TrimLeft(v, "-.")
	return v != "" && v[0] >= '0' && v[0] <= '9'
}
