package moja

import (
	"context"
	"fmt"
	"maps"
	"strings"
)

//go:generate go run ../internal/messages
//go:generate go run ../internal/hooks
//go:generate go run ../internal/widgets

type localeKey struct{}

// WithLocale sets the language of the texts that components say by themselves.
// Set it once for a request, in a middleware. English and Kiswahili ("sw") are
// built in.
func WithLocale(ctx context.Context, locale string) context.Context {
	return context.WithValue(ctx, localeKey{}, locale)
}

// Locale is the language set with WithLocale, or "en".
func Locale(ctx context.Context) string {
	if locale, _ := ctx.Value(localeKey{}).(string); locale != "" {
		return locale
	}
	return "en"
}

// Messages are the texts of one language, by the English text.
type Messages map[string]string

// Plural is the text for a count: the key of Messages for a text with a count
// is the English text for one.
//
//	moja.Messages{"1 row": moja.Plural("1 ligne", "%{count} lignes")}
func Plural(one, other string) string { return one + "\x00" + other }

// AddMessages adds a language, or changes texts of one. Call it before the
// server starts: it is not safe beside a render.
func AddMessages(locale string, texts Messages) {
	if messages[locale] == nil {
		messages[locale] = Messages{}
	}
	maps.Copy(messages[locale], texts)
}

// T is a built-in text in the language of ctx. A text with no translation
// shows in English. The pairs fill it in: T(ctx, "Page %{page}", "page", 3).
func T(ctx context.Context, text string, pairs ...any) string {
	return messages[Locale(ctx)].text(text, pairs)
}

// TN is T for a count, which also fills in %{count}.
func TN(ctx context.Context, one, other string, count int, pairs ...any) string {
	return messages[Locale(ctx)].count(one, other, count, pairs)
}

func (m Messages) text(text string, pairs []any) string {
	if translated := m[text]; translated != "" {
		text = translated
	}
	return fill(text, pairs)
}

func (m Messages) count(one, other string, count int, pairs []any) string {
	if a, b, ok := strings.Cut(m[one], "\x00"); ok {
		one, other = a, b
	}
	if count != 1 {
		one = other
	}
	return fill(one, append([]any{"count", count}, pairs...))
}

// Text and Count are T and TN for the texts of an app.
func (m Messages) Text(text string, pairs ...any) string { return m.text(text, pairs) }

func (m Messages) Count(one, other string, count int, pairs ...any) string {
	return m.count(one, other, count, pairs)
}

func fill(text string, pairs []any) string {
	for i := 0; i+1 < len(pairs); i += 2 {
		text = strings.ReplaceAll(text, fmt.Sprintf("%%{%v}", pairs[i]), fmt.Sprint(pairs[i+1]))
	}
	return text
}
