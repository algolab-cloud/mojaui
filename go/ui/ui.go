// Package ui holds the components. Each file stands on its own beside the
// package moja, so that it can be copied into an app and changed there.
package ui

import (
	"context"
	"io"
	"math/big"
	"strconv"
	"strings"

	"github.com/a-h/templ"
)

//go:generate go run ../internal/icons
//go:generate go run github.com/a-h/templ/cmd/templ@v0.3.1118 generate -path ..

// failed is a component that only reports a mistake in its props. templ gives
// the error to whoever renders the page.
func failed(err error) templ.Component {
	return templ.ComponentFunc(func(context.Context, io.Writer) error { return err })
}

// What more than one component needs. The names that are one component's own
// begin with its name: dialogContent, numberStyles.

// or is value, or fallback when there is none.
func or(value, fallback string) string {
	if value != "" {
		return value
	}
	return fallback
}

// decimal writes a number as a person would: 2, 2.5.
func decimal(n float64) string { return strconv.FormatFloat(n, 'f', -1, 64) }

// precise is decimal with one place at least, as the LiveView edition writes the
// numbers of a style or a drawing: 2.0, 2.5.
func precise(n float64) string {
	if text := decimal(n); strings.Contains(text, ".") {
		return text
	}
	return decimal(n) + ".0"
}

// rounded is decimal with so many places at the most.
func rounded(n float64, places int) string { return decimal(roundTo(n, places)) }

// roundTo rounds the number that is there, as Elixir does. To multiply it first
// would round it once more: 29.595 is a little less than that.
func roundTo(n float64, places int) float64 {
	exact := new(big.Rat).SetFloat64(n)
	if exact == nil {
		return n // no number, or without end
	}
	rounded, _ := strconv.ParseFloat(exact.FloatString(places), 64)
	if rounded == 0 {
		return 0 // and not -0
	}
	return rounded
}

// grouped puts the commas in a number that is written: 1234.5 is 1,234.5.
func grouped(number string) string {
	from, to := 0, strings.IndexByte(number, '.')
	if strings.HasPrefix(number, "-") {
		from = 1
	}
	if to < 0 {
		to = len(number)
	}
	for at := to - 3; at > from; at -= 3 {
		number = number[:at] + "," + number[at:]
	}
	return number
}

// when is class if the condition holds.
func when(condition bool, class string) string {
	if condition {
		return class
	}
	return ""
}

// picture is the address of an image. templ lets no data: address through, and
// in an img one that holds a picture can do nothing.
func picture(src string) templ.SafeURL {
	if strings.HasPrefix(src, "data:image/") {
		return templ.SafeURL(src)
	}
	return templ.URL(src)
}

// sound is the address of a recording: one of the page's own, which the browser
// has just made, or one written out in the address, can only be played.
func sound(src string) templ.SafeURL {
	if strings.HasPrefix(src, "data:audio/") || strings.HasPrefix(src, "blob:") {
		return templ.SafeURL(src)
	}
	return templ.URL(src)
}
