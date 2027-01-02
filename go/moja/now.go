package moja

import (
	"context"
	"time"
)

type nowKey struct{}

// WithNow sets the time that components take for now, and with its zone the day
// that is today. Set it for a request to show the person's own day; without it
// it is the time of the server, in UTC.
func WithNow(ctx context.Context, now time.Time) context.Context {
	return context.WithValue(ctx, nowKey{}, now)
}

// Now is the time set with WithNow, or the time of the server.
func Now(ctx context.Context) time.Time {
	if now, ok := ctx.Value(nowKey{}).(time.Time); ok {
		return now
	}
	return time.Now().UTC()
}
