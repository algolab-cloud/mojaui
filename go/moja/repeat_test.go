package moja

import (
	"slices"
	"strings"
	"testing"
	"time"
)

type repeatMeta struct {
	Value string
	Label string
}

func date(y int, m time.Month, d int) time.Time {
	return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
}

func dt(y int, m time.Month, d, hh, mm, ss int, loc *time.Location) time.Time {
	if loc == nil {
		loc = time.UTC
	}
	return time.Date(y, m, d, hh, mm, ss, 0, loc)
}

func mkEvent(start time.Time, rule *RepeatRule[repeatMeta]) RepeatEvent[repeatMeta] {
	return RepeatEvent[repeatMeta]{
		Start:  start,
		Repeat: rule,
		Data:   repeatMeta{Value: "e", Label: "E"},
	}
}

func expandDays(t *testing.T, ev RepeatEvent[repeatMeta], from, to time.Time) []time.Time {
	t.Helper()
	got, err := RepeatExpand([]RepeatEvent[repeatMeta]{ev}, from, to)
	if err != nil {
		t.Fatalf("RepeatExpand: %v", err)
	}
	days := make([]time.Time, len(got))
	for i, e := range got {
		days[i] = e.RepeatDay
	}
	return days
}

func expandStarts(t *testing.T, ev RepeatEvent[repeatMeta], from, to time.Time) []time.Time {
	t.Helper()
	got, err := RepeatExpand([]RepeatEvent[repeatMeta]{ev}, from, to)
	if err != nil {
		t.Fatalf("RepeatExpand: %v", err)
	}
	starts := make([]time.Time, len(got))
	for i, e := range got {
		starts[i] = e.Start
	}
	return starts
}

func assertTimes(t *testing.T, got, want []time.Time) {
	t.Helper()
	if !slices.EqualFunc(got, want, time.Time.Equal) {
		t.Fatalf("got  %v\nwant %v", got, want)
	}
}

func TestRepeatDaily(t *testing.T) {
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 3, 1), &RepeatRule[repeatMeta]{Every: "day"}), date(2027, 3, 30), date(2027, 4, 2)),
		[]time.Time{date(2027, 3, 30), date(2027, 3, 31), date(2027, 4, 1), date(2027, 4, 2)},
	)
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 3, 1), &RepeatRule[repeatMeta]{Every: "day", Interval: 3}), date(2027, 3, 5), date(2027, 3, 11)),
		[]time.Time{date(2027, 3, 7), date(2027, 3, 10)},
	)
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 3, 10), &RepeatRule[repeatMeta]{Every: "day"}), date(2027, 3, 1), date(2027, 3, 9)),
		nil,
	)
}

func TestRepeatUnboundedSafeCenturiesOn(t *testing.T) {
	for _, every := range []string{"day", "week", "month", "year"} {
		ev := mkEvent(date(2000, 1, 1), &RepeatRule[repeatMeta]{Every: every, Interval: 1})
		n := len(expandDays(t, ev, date(2900, 1, 1), date(2900, 12, 31)))
		if !slices.Contains([]int{365, 52, 53, 12, 1}, n) {
			t.Errorf("every=%s: got %d days in 2900", every, n)
		}
	}
	never := mkEvent(date(2027, 2, 1), &RepeatRule[repeatMeta]{Every: "month", Interval: 12, Day: 31})
	assertTimes(t, expandDays(t, never, date(2027, 1, 1), date(2900, 1, 1)), nil)
}

func TestRepeatWeekly(t *testing.T) {
	ev := mkEvent(date(2027, 3, 3), &RepeatRule[repeatMeta]{
		Every:    "week",
		Weekdays: []time.Weekday{time.Friday, time.Monday, time.Wednesday},
	})
	assertTimes(t, expandDays(t, ev, date(2027, 3, 1), date(2027, 3, 10)), []time.Time{
		date(2027, 3, 3), date(2027, 3, 5), date(2027, 3, 8), date(2027, 3, 10),
	})

	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 3, 3), &RepeatRule[repeatMeta]{Every: "week"}), date(2027, 3, 1), date(2027, 3, 17)),
		[]time.Time{date(2027, 3, 3), date(2027, 3, 10), date(2027, 3, 17)},
	)
}

func TestRepeatBiweeklyWeekStartsOn(t *testing.T) {
	mondayRule := &RepeatRule[repeatMeta]{
		Every:    "week",
		Interval: 2,
		Weekdays: []time.Weekday{time.Sunday, time.Tuesday},
	}
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 3, 2), mondayRule), date(2027, 3, 1), date(2027, 3, 21)),
		[]time.Time{date(2027, 3, 2), date(2027, 3, 7), date(2027, 3, 16), date(2027, 3, 21)},
	)

	sundayRule := &RepeatRule[repeatMeta]{
		Every:        "week",
		Interval:     2,
		Weekdays:     []time.Weekday{time.Sunday, time.Tuesday},
		WeekStartsOn: new(time.Sunday),
	}
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 3, 2), sundayRule), date(2027, 3, 1), date(2027, 3, 21)),
		[]time.Time{date(2027, 3, 2), date(2027, 3, 14), date(2027, 3, 16)},
	)
}

func TestRepeatMonthlyShort(t *testing.T) {
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 1, 31), &RepeatRule[repeatMeta]{Every: "month"}), date(2027, 1, 1), date(2027, 5, 31)),
		[]time.Time{date(2027, 1, 31), date(2027, 3, 31), date(2027, 5, 31)},
	)
	assertTimes(t,
		expandDays(t, mkEvent(date(2027, 1, 31), &RepeatRule[repeatMeta]{Every: "month", Short: "last"}), date(2027, 1, 1), date(2027, 5, 31)),
		[]time.Time{date(2027, 1, 31), date(2027, 2, 28), date(2027, 3, 31), date(2027, 4, 30), date(2027, 5, 31)},
	)
}

func TestRepeatMonthlyNthWeekday(t *testing.T) {
	from, to := date(2027, 3, 1), date(2027, 6, 30)
	cases := []struct {
		name string
		rule *RepeatRule[repeatMeta]
		want []time.Time
	}{
		{
			"second Wednesday",
			&RepeatRule[repeatMeta]{Every: "month", Nth: new(2), Weekday: new(time.Wednesday)},
			[]time.Time{date(2027, 3, 10), date(2027, 4, 14), date(2027, 5, 12), date(2027, 6, 9)},
		},
		{
			"last Friday",
			&RepeatRule[repeatMeta]{Every: "month", Nth: new(-1), Weekday: new(time.Friday)},
			[]time.Time{date(2027, 3, 26), date(2027, 4, 30), date(2027, 5, 28), date(2027, 6, 25)},
		},
		{
			"fifth Monday",
			&RepeatRule[repeatMeta]{Every: "month", Nth: new(5), Weekday: new(time.Monday)},
			[]time.Time{date(2027, 3, 29), date(2027, 5, 31)},
		},
		{
			"first of start weekday",
			&RepeatRule[repeatMeta]{Every: "month", Nth: new(1)},
			[]time.Time{date(2027, 3, 1), date(2027, 4, 5), date(2027, 5, 3), date(2027, 6, 7)},
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			assertTimes(t, expandDays(t, mkEvent(date(2027, 3, 1), tc.rule), from, to), tc.want)
		})
	}
}

func TestRepeatLeapYearAndYearlyNth(t *testing.T) {
	ev := mkEvent(date(2024, 2, 29), &RepeatRule[repeatMeta]{Every: "year"})
	assertTimes(t, expandDays(t, ev, date(2024, 1, 1), date(2032, 12, 31)), []time.Time{
		date(2024, 2, 29), date(2028, 2, 29), date(2032, 2, 29),
	})
	// 2100 has no leap day.
	assertTimes(t, expandDays(t, ev, date(2097, 1, 1), date(2104, 12, 31)), []time.Time{date(2104, 2, 29)})

	evLast := mkEvent(date(2024, 2, 29), &RepeatRule[repeatMeta]{Every: "year", Short: "last"})
	assertTimes(t, expandDays(t, evLast, date(2025, 1, 1), date(2028, 12, 31)), []time.Time{
		date(2025, 2, 28), date(2026, 2, 28), date(2027, 2, 28), date(2028, 2, 29),
	})

	thanksgiving := mkEvent(date(2027, 12, 5), &RepeatRule[repeatMeta]{
		Every: "year", Month: time.November, Nth: new(4), Weekday: new(time.Thursday),
	})
	assertTimes(t, expandDays(t, thanksgiving, date(2027, 1, 1), date(2029, 12, 31)), []time.Time{
		date(2028, 11, 23), date(2029, 11, 22),
	})
}

func TestRepeatUntil(t *testing.T) {
	start := dt(2027, 3, 1, 9, 0, 0, time.UTC)
	if got := expandDays(t, mkEvent(start, &RepeatRule[repeatMeta]{Every: "day", Until: date(2027, 3, 3)}), date(2027, 3, 1), date(2027, 4, 1)); len(got) != 3 {
		t.Fatalf("date until: got %d days, want 3", len(got))
	}
	got := expandDays(t, mkEvent(start, &RepeatRule[repeatMeta]{Every: "day", Until: dt(2027, 3, 3, 9, 0, 0, time.UTC)}), date(2027, 3, 1), date(2027, 4, 1))
	if last := got[len(got)-1]; !last.Equal(date(2027, 3, 3)) {
		t.Fatalf("exact time until: last=%v", last)
	}
	got = expandDays(t, mkEvent(start, &RepeatRule[repeatMeta]{Every: "day", Until: dt(2027, 3, 3, 8, 59, 0, time.UTC)}), date(2027, 3, 1), date(2027, 4, 1))
	if last := got[len(got)-1]; !last.Equal(date(2027, 3, 2)) {
		t.Fatalf("earlier time until: last=%v", last)
	}
}

func TestRepeatCountAndExcept(t *testing.T) {
	cases := []struct {
		every string
		all   []time.Time
	}{
		{"day", []time.Time{date(2027, 3, 1), date(2027, 3, 2), date(2027, 3, 3), date(2027, 3, 4)}},
		{"week", []time.Time{date(2027, 3, 1), date(2027, 3, 8), date(2027, 3, 15), date(2027, 3, 22)}},
		{"month", []time.Time{date(2027, 3, 1), date(2027, 4, 1), date(2027, 5, 1), date(2027, 6, 1)}},
		{"year", []time.Time{date(2027, 3, 1), date(2028, 3, 1), date(2029, 3, 1), date(2030, 3, 1)}},
	}
	for _, tc := range cases {
		ev := mkEvent(date(2027, 3, 1), &RepeatRule[repeatMeta]{
			Every: tc.every, Count: new(4), Except: []time.Time{tc.all[1]},
		})
		assertTimes(t, expandDays(t, ev, date(2027, 1, 1), date(2040, 1, 1)), []time.Time{tc.all[0], tc.all[2], tc.all[3]})
		assertTimes(t, expandDays(t, ev, tc.all[2], date(2040, 1, 1)), []time.Time{tc.all[2], tc.all[3]})
	}

	ev31 := mkEvent(date(2027, 1, 31), &RepeatRule[repeatMeta]{Every: "month", Count: new(3)})
	assertTimes(t, expandDays(t, ev31, date(2027, 1, 1), date(2028, 1, 1)), []time.Time{
		date(2027, 1, 31), date(2027, 3, 31), date(2027, 5, 31),
	})
	evZero := mkEvent(date(2027, 1, 31), &RepeatRule[repeatMeta]{Every: "day", Count: new(0)})
	assertTimes(t, expandDays(t, evZero, date(2027, 1, 1), date(2028, 1, 1)), nil)

	// A weekday before start is not part of the series and is not counted.
	evMid := mkEvent(date(2027, 3, 3), &RepeatRule[repeatMeta]{
		Every: "week", Weekdays: []time.Weekday{time.Monday, time.Wednesday}, Count: new(3),
	})
	assertTimes(t, expandDays(t, evMid, date(2027, 3, 1), date(2027, 4, 1)), []time.Time{
		date(2027, 3, 3), date(2027, 3, 8), date(2027, 3, 10),
	})
}

func TestRepeatChangedDay(t *testing.T) {
	ev := mkEvent(dt(2027, 3, 1, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{
		Every: "week",
		Changed: map[time.Time]RepeatChange[repeatMeta]{
			date(2027, 3, 8): {
				Start: dt(2027, 3, 20, 14, 0, 0, time.UTC),
				Apply: func(m repeatMeta) repeatMeta { m.Label = "Late"; return m },
			},
			date(2027, 3, 15): {
				Start: dt(2027, 3, 2, 7, 0, 0, time.UTC),
				End:   dt(2027, 3, 2, 8, 0, 0, time.UTC),
			},
			// Not a day of the series.
			date(2027, 3, 16): {
				Start: dt(2027, 3, 16, 7, 0, 0, time.UTC),
			},
		},
	})

	got, err := RepeatExpand([]RepeatEvent[repeatMeta]{ev}, date(2027, 3, 19), date(2027, 3, 21))
	if err != nil {
		t.Fatal(err)
	}
	if len(got) != 1 || got[0].Data.Label != "Late" || !got[0].RepeatDay.Equal(date(2027, 3, 8)) || !got[0].Start.Equal(dt(2027, 3, 20, 14, 0, 0, time.UTC)) {
		t.Fatalf("unexpected changed day: %+v", got)
	}
	assertTimes(t, expandDays(t, ev, date(2027, 3, 8), date(2027, 3, 16)), nil)
	assertTimes(t, expandStarts(t, ev, date(2027, 3, 1), date(2027, 3, 7)), []time.Time{
		dt(2027, 3, 1, 9, 0, 0, time.UTC),
		dt(2027, 3, 2, 7, 0, 0, time.UTC),
	})
}

func TestRepeatSpanAndNonSeries(t *testing.T) {
	multi := mkEvent(date(2027, 3, 1), &RepeatRule[repeatMeta]{Every: "week"})
	multi.End = date(2027, 3, 3)
	got, err := RepeatExpand([]RepeatEvent[repeatMeta]{multi}, date(2027, 3, 10), date(2027, 3, 11))
	if err != nil {
		t.Fatal(err)
	}
	if len(got) != 1 || !got[0].Start.Equal(date(2027, 3, 8)) || !got[0].End.Equal(date(2027, 3, 10)) {
		t.Fatalf("span into range: %+v", got)
	}

	night := mkEvent(dt(2027, 3, 1, 22, 0, 0, time.UTC), &RepeatRule[repeatMeta]{Every: "day"})
	night.End = dt(2027, 3, 2, 6, 0, 0, time.UTC)
	if n := len(expandDays(t, night, date(2027, 3, 10), date(2027, 3, 10))); n != 2 {
		t.Fatalf("overnight: got %d, want 2", n)
	}

	plain := RepeatEvent[repeatMeta]{Start: date(2020, 1, 1), Data: repeatMeta{Value: "p"}}
	made := mkEvent(date(2027, 3, 1), &RepeatRule[repeatMeta]{Every: "day"})
	made.RepeatDay = date(2027, 3, 1)
	if plain.IsSeries() || made.IsSeries() {
		t.Fatal("plain and already-expanded must not be series")
	}
	out, err := RepeatExpand([]RepeatEvent[repeatMeta]{plain, made}, date(2027, 3, 1), date(2027, 3, 31))
	if err != nil {
		t.Fatal(err)
	}
	if len(out) != 2 || out[0].Data.Value != "p" || !out[1].RepeatDay.Equal(date(2027, 3, 1)) {
		t.Fatalf("unchanged non-series: %+v", out)
	}
}

func TestRepeatDSTAndZones(t *testing.T) {
	london, err := time.LoadLocation("Europe/London")
	if err != nil {
		t.Skipf("Europe/London tzdata unavailable: %v", err)
	}
	nairobi, err := time.LoadLocation("Africa/Nairobi")
	if err != nil {
		t.Skipf("Africa/Nairobi tzdata unavailable: %v", err)
	}

	start := InZone(dt(2027, 3, 27, 9, 0, 0, time.UTC), london)
	ev := mkEvent(start, &RepeatRule[repeatMeta]{Every: "day"})
	ev.End = start.Add(time.Hour)
	got, err := RepeatExpand([]RepeatEvent[repeatMeta]{ev}, date(2027, 3, 27), date(2027, 3, 28))
	if err != nil {
		t.Fatal(err)
	}
	if got[0].Start.Format(time.RFC3339) != "2027-03-27T09:00:00Z" && got[0].Start.Format(time.RFC3339) != "2027-03-27T09:00:00+00:00" {
		t.Fatalf("before DST: %s", got[0].Start.Format(time.RFC3339))
	}
	if got[1].Start.Format(time.RFC3339) != "2027-03-28T09:00:00+01:00" {
		t.Fatalf("after DST start: %s", got[1].Start.Format(time.RFC3339))
	}
	if got[1].End.Format(time.RFC3339) != "2027-03-28T10:00:00+01:00" {
		t.Fatalf("after DST end: %s", got[1].End.Format(time.RFC3339))
	}

	// Stored in UTC with rule Location.
	utcEv := mkEvent(dt(2027, 3, 27, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{Every: "day", Location: london})
	starts := expandStarts(t, utcEv, date(2027, 3, 28), date(2027, 3, 28))
	if !starts[0].UTC().Equal(dt(2027, 3, 28, 8, 0, 0, time.UTC)) {
		t.Fatalf("UTC with rule Location: %v", starts[0].UTC())
	}

	// Without Location it stays in UTC.
	utcPlain := mkEvent(dt(2027, 3, 27, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{Every: "day"})
	assertTimes(t, expandStarts(t, utcPlain, date(2027, 3, 28), date(2027, 3, 28)), []time.Time{dt(2027, 3, 28, 9, 0, 0, time.UTC)})

	// Spring gap and autumn fold.
	gapEv := mkEvent(InZone(dt(2027, 3, 27, 1, 30, 0, time.UTC), london), &RepeatRule[repeatMeta]{Every: "day"})
	gapEv.End = InZone(dt(2027, 3, 27, 2, 0, 0, time.UTC), london)
	spring, err := RepeatExpand([]RepeatEvent[repeatMeta]{gapEv}, date(2027, 3, 28), date(2027, 3, 28))
	if err != nil {
		t.Fatal(err)
	}
	if spring[0].Start.Format(time.RFC3339) != "2027-03-28T02:30:00+01:00" {
		t.Fatalf("spring gap start: %s", spring[0].Start.Format(time.RFC3339))
	}
	if spring[0].End.Format(time.RFC3339) != "2027-03-28T03:00:00+01:00" {
		t.Fatalf("spring gap end: %s", spring[0].End.Format(time.RFC3339))
	}

	autumn := expandStarts(t, gapEv, date(2027, 10, 31), date(2027, 10, 31))
	if autumn[0].Format(time.RFC3339) != "2027-10-31T01:30:00+01:00" {
		t.Fatalf("autumn fold: %s", autumn[0].Format(time.RFC3339))
	}

	if dt(2027, 3, 10, 8, 0, 0, time.UTC).In(nairobi).Hour() != 11 {
		t.Fatal("Nairobi offset")
	}
}

func TestRepeatChangeAndSkip(t *testing.T) {
	ev := mkEvent(dt(2027, 3, 1, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{
		Every:  "week",
		Except: []time.Time{date(2027, 3, 22)},
	})
	var err error
	ev, err = RepeatChangeDay(ev, date(2027, 3, 8), RepeatChange[repeatMeta]{Start: dt(2027, 3, 9, 10, 0, 0, time.UTC)})
	if err != nil {
		t.Fatal(err)
	}
	ev, err = RepeatChangeDay(ev, date(2027, 3, 8), RepeatChange[repeatMeta]{
		Apply: func(m repeatMeta) repeatMeta { m.Label = "Other"; return m },
	})
	if err != nil {
		t.Fatal(err)
	}
	ev, err = RepeatSkip(ev, date(2027, 3, 15))
	if err != nil {
		t.Fatal(err)
	}

	got, err := RepeatExpand([]RepeatEvent[repeatMeta]{ev}, date(2027, 3, 1), date(2027, 3, 31))
	if err != nil {
		t.Fatal(err)
	}
	if len(got) != 3 ||
		!got[1].Start.Equal(dt(2027, 3, 9, 10, 0, 0, time.UTC)) ||
		got[1].Data.Label != "Other" ||
		!got[2].RepeatDay.Equal(date(2027, 3, 29)) {
		t.Fatalf("change & skip: %+v", got)
	}

	// Changed day kept in UTC when event Start is UTC, shown in rule Location.
	london, err := time.LoadLocation("Europe/London")
	if err != nil {
		t.Skip(err)
	}
	at := InZone(dt(2027, 3, 29, 14, 0, 0, time.UTC), london)
	utcEv := mkEvent(dt(2027, 3, 26, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{Every: "day", Location: london})
	utcEv, err = RepeatChangeDay(utcEv, date(2027, 3, 29), RepeatChange[repeatMeta]{Start: at})
	if err != nil {
		t.Fatal(err)
	}
	if kept := utcEv.Repeat.Changed[date(2027, 3, 29)].Start; !kept.Equal(dt(2027, 3, 29, 13, 0, 0, time.UTC)) || kept.Location() != time.UTC {
		t.Fatalf("kept changed start: %v (%v)", kept, kept.Location())
	}
	expanded, err := RepeatExpand([]RepeatEvent[repeatMeta]{utcEv}, date(2027, 3, 29), date(2027, 3, 29))
	if err != nil {
		t.Fatal(err)
	}
	if expanded[0].Start.Hour() != 14 || expanded[0].Start.Location() != london {
		t.Fatalf("shown changed start: %v", expanded[0].Start)
	}
}

func TestRepeatShift(t *testing.T) {
	ev := mkEvent(dt(2027, 3, 1, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{
		Every:    "week",
		Interval: 2,
		Weekdays: []time.Weekday{time.Monday, time.Sunday},
		Until:    date(2027, 3, 28),
		Except:   []time.Time{date(2027, 3, 15)},
		Changed: map[time.Time]RepeatChange[repeatMeta]{
			date(2027, 3, 7):  {Apply: func(m repeatMeta) repeatMeta { m.Label = "Gone"; return m }},
			date(2027, 3, 21): {Apply: func(m repeatMeta) repeatMeta { m.Label = "Kept"; return m }},
		},
	})
	ev.End = dt(2027, 3, 1, 10, 0, 0, time.UTC)

	before := expandDays(t, ev, date(2027, 3, 1), date(2027, 5, 1))
	assertTimes(t, before, []time.Time{date(2027, 3, 1), date(2027, 3, 7), date(2027, 3, 21)})

	moved, err := RepeatShift(ev, date(2027, 3, 7), dt(2027, 3, 8, 11, 0, 0, time.UTC), dt(2027, 3, 8, 13, 0, 0, time.UTC))
	if err != nil {
		t.Fatal(err)
	}
	all, err := RepeatExpand([]RepeatEvent[repeatMeta]{moved}, date(2027, 3, 1), date(2027, 5, 1))
	if err != nil {
		t.Fatal(err)
	}
	wantDays := []time.Time{date(2027, 3, 2), date(2027, 3, 8), date(2027, 3, 22)}
	gotDays := []time.Time{all[0].RepeatDay, all[1].RepeatDay, all[2].RepeatDay}
	assertTimes(t, gotDays, wantDays)
	if all[0].Data.Label != "E" || all[1].Data.Label != "E" || all[2].Data.Label != "Kept" {
		t.Fatalf("labels: %v %v %v", all[0].Data.Label, all[1].Data.Label, all[2].Data.Label)
	}
	if !all[0].Start.Equal(dt(2027, 3, 2, 11, 0, 0, time.UTC)) || !all[0].End.Equal(dt(2027, 3, 2, 13, 0, 0, time.UTC)) {
		t.Fatalf("first shifted times: %v .. %v", all[0].Start, all[0].End)
	}

	// Monthly by day and by nth weekday.
	mEv := mkEvent(dt(2027, 3, 10, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{
		Every: "month", Except: []time.Time{date(2027, 5, 10)},
	})
	mMoved, err := RepeatShift(mEv, date(2027, 4, 10), dt(2027, 4, 12, 9, 0, 0, time.UTC), dt(2027, 4, 12, 10, 0, 0, time.UTC))
	if err != nil {
		t.Fatal(err)
	}
	assertTimes(t, expandDays(t, mMoved, date(2027, 3, 1), date(2027, 6, 30)), []time.Time{
		date(2027, 3, 12), date(2027, 4, 12), date(2027, 6, 12),
	})

	nthEv := mkEvent(date(2027, 3, 10), &RepeatRule[repeatMeta]{Every: "month", Nth: new(2), Weekday: new(time.Wednesday)})
	nthMoved, err := RepeatShift(nthEv, date(2027, 4, 14), date(2027, 4, 15), date(2027, 4, 15))
	if err != nil {
		t.Fatal(err)
	}
	assertTimes(t, expandDays(t, nthMoved, date(2027, 3, 1), date(2027, 5, 31)), []time.Time{
		date(2027, 3, 18), date(2027, 4, 15), date(2027, 5, 20),
	})

	// Over the end of a year.
	yEv := mkEvent(date(2027, 12, 31), &RepeatRule[repeatMeta]{Every: "year", Count: new(3)})
	yMoved, err := RepeatShift(yEv, date(2028, 12, 31), date(2029, 1, 2), date(2029, 1, 2))
	if err != nil {
		t.Fatal(err)
	}
	assertTimes(t, expandDays(t, yMoved, date(2027, 1, 1), date(2035, 1, 1)), []time.Time{
		date(2028, 1, 2), date(2029, 1, 2), date(2030, 1, 2),
	})

	// An event kept in UTC stays in UTC.
	london, err := time.LoadLocation("Europe/London")
	if err != nil {
		t.Skip(err)
	}
	utcEv := mkEvent(dt(2027, 3, 26, 9, 0, 0, time.UTC), &RepeatRule[repeatMeta]{Every: "day", Location: london})
	utcMoved, err := RepeatShift(
		utcEv,
		date(2027, 3, 29),
		InZone(dt(2027, 3, 29, 10, 0, 0, time.UTC), london),
		InZone(dt(2027, 3, 29, 11, 0, 0, time.UTC), london),
	)
	if err != nil {
		t.Fatal(err)
	}
	if !utcMoved.Start.Equal(dt(2027, 3, 26, 10, 0, 0, time.UTC)) || utcMoved.Start.Location() != time.UTC {
		t.Fatalf("shifted UTC start: %v", utcMoved.Start)
	}
	if !utcMoved.End.Equal(dt(2027, 3, 26, 11, 0, 0, time.UTC)) || utcMoved.End.Location() != time.UTC {
		t.Fatalf("shifted UTC end: %v", utcMoved.End)
	}
}

func TestRepeatInvalidRules(t *testing.T) {
	cases := []struct {
		name string
		rule *RepeatRule[repeatMeta]
		want string
	}{
		{"bad every", &RepeatRule[repeatMeta]{Every: "hour"}, "day, week, month, year"},
		{"negative interval", &RepeatRule[repeatMeta]{Every: "day", Interval: -1}, "interval: -1"},
		{"bad weekday", &RepeatRule[repeatMeta]{Every: "week", Weekdays: []time.Weekday{8}}, "weekdays: 8"},
		{"nth zero", &RepeatRule[repeatMeta]{Every: "month", Nth: new(0)}, "nth: 0"},
		{"day 32", &RepeatRule[repeatMeta]{Every: "month", Day: 32}, "day: 32"},
		{"bad short", &RepeatRule[repeatMeta]{Every: "month", Short: "next"}, `short: "next"`},
		{"negative count", &RepeatRule[repeatMeta]{Every: "day", Count: new(-1)}, "count: -1"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, err := RepeatExpand([]RepeatEvent[repeatMeta]{mkEvent(date(2027, 3, 1), tc.rule)}, date(2027, 3, 1), date(2027, 3, 2))
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("got err=%v, want substring %q", err, tc.want)
			}
		})
	}
}
