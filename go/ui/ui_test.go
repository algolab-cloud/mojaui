package ui

import "testing"

func TestRounded(t *testing.T) {
	for _, c := range []struct {
		n      float64
		places int
		want   string
	}{
		{29.595, 2, "29.59"}, // what Elixir's Float.round(29.595, 2) gives
		{0.125, 2, "0.13"},
		{-0.125, 2, "-0.13"},
		{-0.001, 2, "0"},
		{1234567, 2, "1234567"},
	} {
		if got := rounded(c.n, c.places); got != c.want {
			t.Errorf("rounded(%v, %d) = %s, want %s", c.n, c.places, got, c.want)
		}
	}
}
