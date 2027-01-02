package moja

import (
	"cmp"
	"fmt"
	"maps"
	"slices"
	"time"
)

// RepeatRule describes when an event repeats.
//
// Every is "day", "week", "month" or "year". The zero values of the other
// fields give sensible defaults: Interval 0 means 1, WeekStartsOn nil means
// Monday, Day 0 and Month 0 take those of the event's Start, Short "" means
// "skip", and Until zero or Count nil means no end.
type RepeatRule[T any] struct {
	Every string
	// Interval is every how many units the event repeats (1 when 0).
	Interval int
	// Weekdays for "week" rules (Sunday..Saturday). Empty uses Start's weekday.
	Weekdays []time.Weekday
	// WeekStartsOn is where a week begins for multi-week intervals. Nil is Monday.
	WeekStartsOn *time.Weekday
	// Day of the month (1..31) for "month" and "year" rules. 0 uses Start's day.
	Day int
	// Nth occurrence of Weekday in the month (1..5, or -1 for the last), in place of Day.
	Nth *int
	// Weekday for Nth. Nil uses Start's weekday.
	Weekday *time.Weekday
	// Month (1..12) for "year" rules. 0 uses Start's month.
	Month time.Month
	// Short is what happens in a month without Day: "skip" (default) or "last".
	Short string
	// Until is the last day (midnight UTC) or time after which no occurrence begins.
	Until time.Time
	// Count is the maximum number of occurrences, including days in Except.
	Count *int
	// Except lists days left out of the series.
	Except []time.Time
	// Changed holds per-day overrides, keyed by the day the rule gives (midnight UTC).
	Changed map[time.Time]RepeatChange[T]
	// Location is where the wall clock counts for summer time. Nil uses Start's location.
	Location *time.Location
}

// RepeatChange holds what differs on a single day of a repeating series.
// Zero Start or End leaves the rule's time; Apply, when set, updates Data.
type RepeatChange[T any] struct {
	Start time.Time
	End   time.Time
	Apply func(T) T
}

// RepeatEvent is an event with the times and rule that Repeat needs, and Data
// for the caller's own fields. A non-zero RepeatDay marks a single expanded day
// of a series.
type RepeatEvent[T any] struct {
	Start     time.Time
	End       time.Time
	Repeat    *RepeatRule[T]
	RepeatDay time.Time
	Data      T
}

// IsSeries reports whether e stands for a repeating series rather than a single
// event or an already-expanded day.
func (e RepeatEvent[T]) IsSeries() bool {
	return e.Repeat != nil && e.RepeatDay.IsZero()
}

// RepeatExpand returns the events touching the days from..to (both included).
// Each day of a series gets its own Start, End and RepeatDay, ordered by wall
// clock start time. Events that are not a series are returned unchanged.
func RepeatExpand[T any](events []RepeatEvent[T], from, to time.Time) ([]RepeatEvent[T], error) {
	fromDay := dateOnly(from)
	toDay := dateOnly(to)
	out := make([]RepeatEvent[T], 0, len(events))
	for _, ev := range events {
		if !ev.IsSeries() {
			out = append(out, ev)
			continue
		}
		expanded, err := expandSeries(ev, fromDay, toDay)
		if err != nil {
			return nil, err
		}
		out = append(out, expanded...)
	}
	return out, nil
}

// RepeatChangeDay changes a single day of a series and leaves the others.
func RepeatChangeDay[T any](ev RepeatEvent[T], day time.Time, ch RepeatChange[T]) (RepeatEvent[T], error) {
	s, err := compileSeries(ev)
	if err != nil {
		return ev, err
	}
	d := dateOnly(day)
	fitted := ch
	if !fitted.Start.IsZero() {
		fitted.Start = backTime(fitTime(fitted.Start, s.loc), ev)
	}
	if !fitted.End.IsZero() {
		fitted.End = backTime(fitTime(fitted.End, s.loc), ev)
	}
	changed := maps.Clone(s.changed)
	if changed == nil {
		changed = map[time.Time]RepeatChange[T]{}
	}
	if prev, ok := changed[d]; ok {
		changed[d] = mergeChange(prev, fitted)
	} else {
		changed[d] = fitted
	}
	rule := cloneRule(ev.Repeat)
	rule.Changed = changed
	ev.Repeat = rule
	return ev, nil
}

// RepeatSkip leaves a single day out of a series.
func RepeatSkip[T any](ev RepeatEvent[T], day time.Time) (RepeatEvent[T], error) {
	if ev.Repeat == nil {
		return ev, fmt.Errorf("moja: the event has no repeat rule")
	}
	d := dateOnly(day)
	rule := cloneRule(ev.Repeat)
	except := make([]time.Time, 0, len(rule.Except)+1)
	seen := false
	for _, ex := range rule.Except {
		ed := dateOnly(ex)
		if !slices.Contains(except, ed) {
			except = append(except, ed)
		}
		if ed.Equal(d) {
			seen = true
		}
	}
	if !seen {
		except = append(except, d)
	}
	rule.Except = except
	ev.Repeat = rule
	return ev, nil
}

// RepeatShift moves a whole series given where one day of it goes.
func RepeatShift[T any](ev RepeatEvent[T], day, start, end time.Time) (RepeatEvent[T], error) {
	s, err := compileSeries(ev)
	if err != nil {
		return ev, err
	}
	d := dateOnly(day)
	start = fitTime(start, s.loc)
	if !end.IsZero() {
		end = fitTime(end, s.loc)
	}
	to := dateOnly(start)
	by := daysDiff(to, d)

	rule := cloneRule(ev.Repeat)
	first, goDay := shiftRule(s, rule, d, to, by)
	move := func(at time.Time) time.Time { return addDays(at, daysDiff(first, to)) }

	changed := map[time.Time]RepeatChange[T]{}
	for k, v := range s.changed {
		if k.Equal(d) {
			continue
		}
		if nk, ok := goDay(k); ok {
			changed[nk] = v
		}
	}
	rule.Changed = changed

	except := make([]time.Time, 0, len(s.except))
	for _, k := range s.except {
		if nk, ok := goDay(k); ok {
			except = append(except, nk)
		}
	}
	rule.Except = except

	if !s.until.IsZero() {
		rule.Until = addDays(s.until, by)
	}

	ev.Start = backTime(onDate(start, move, s.loc), ev)
	if !end.IsZero() {
		ev.End = backTime(onDate(end, move, s.loc), ev)
	} else {
		ev.End = time.Time{}
	}
	ev.Repeat = rule
	return ev, nil
}

// InZone places the wall-clock date and time of at in loc. A time left out when
// clocks spring forward moves on by as much as the clocks do; one that comes
// twice in autumn is the first of the two. To show an instant in another zone,
// use at.In(loc).
func InZone(at time.Time, loc *time.Location) time.Time {
	if loc == nil {
		loc = time.UTC
	}
	y, m, d := at.Date()
	hh, mm, ss := at.Clock()
	ns := at.Nanosecond()

	t := time.Date(y, m, d, hh, mm, ss, ns, loc)
	// Go's time.Date moves spring-forward gaps forward already, but picks the
	// second occurrence of an autumn fold. Check whether the zone just before
	// this zone's start yields the same wall clock.
	_, off := t.Zone()
	start, _ := t.ZoneBounds()
	if !start.IsZero() {
		_, prevOff := start.Add(-time.Nanosecond).In(loc).Zone()
		if prevOff > off {
			earlier := t.Add(-time.Duration(prevOff-off) * time.Second)
			ey, em, ed := earlier.Date()
			eh, emm, es := earlier.Clock()
			if ey == y && em == m && ed == d && eh == hh && emm == mm && es == ss && earlier.Nanosecond() == ns {
				return earlier
			}
		}
	}
	return t
}

// -- Compiled series ----------------------------------------------------------

type ruleKind int

const (
	ruleDay ruleKind = iota
	ruleWeek
	ruleMonth
)

type monthPick struct {
	isNth   bool
	nth     int
	weekday int // ISO 1..7
	day     int
	short   string
}

type series[T any] struct {
	loc     *time.Location
	start   time.Time
	end     time.Time
	first   time.Time // midnight UTC
	span    int
	kind    ruleKind
	step    int
	days    []int // ISO weekdays 1..7 for ruleWeek
	starts  int   // ISO weekday 1..7 for ruleWeek
	begin   time.Time
	pick    monthPick
	yearly  bool
	until   time.Time // zero if none
	count   *int
	except  []time.Time
	changed map[time.Time]RepeatChange[T]
}

func compileSeries[T any](ev RepeatEvent[T]) (*series[T], error) {
	if ev.Repeat == nil {
		return nil, fmt.Errorf("moja: the event has no repeat rule")
	}
	if ev.Start.IsZero() {
		return nil, fmt.Errorf("moja: a repeating event has no start")
	}
	r := ev.Repeat
	loc := r.Location
	if loc == nil {
		loc = ev.Start.Location()
	}
	start := fitTime(ev.Start, loc)
	var end time.Time
	if !ev.End.IsZero() {
		end = fitTime(ev.End, loc)
	}
	first := dateOnly(start)
	span := 0
	if !end.IsZero() {
		span = max(daysDiff(dateOnly(end), first), 0)
	}

	step := r.Interval
	if step == 0 {
		step = 1
	}
	if step < 1 || step > 1_000_000 {
		return nil, fmt.Errorf("moja: a repeating event cannot have interval: %d", r.Interval)
	}

	if r.Count != nil && (*r.Count < 0 || *r.Count > 1_000_000_000) {
		return nil, fmt.Errorf("moja: a repeating event cannot have count: %d", *r.Count)
	}

	s := &series[T]{
		loc:    loc,
		start:  start,
		end:    end,
		first:  first,
		span:   span,
		step:   step,
		yearly: r.Every == "year",
		count:  r.Count,
	}

	switch r.Every {
	case "day":
		s.kind = ruleDay
	case "week":
		s.kind = ruleWeek
		if len(r.Weekdays) == 0 {
			s.days = []int{isoWeekday(first)}
		} else {
			s.days = make([]int, len(r.Weekdays))
			for i, w := range r.Weekdays {
				iso, err := toISOWeekday(w, "weekdays")
				if err != nil {
					return nil, err
				}
				s.days[i] = iso
			}
		}
		if r.WeekStartsOn == nil {
			s.starts = 1
		} else {
			iso, err := toISOWeekday(*r.WeekStartsOn, "week_starts_on")
			if err != nil {
				return nil, err
			}
			s.starts = iso
		}
	case "month":
		s.kind = ruleMonth
		s.begin = time.Date(first.Year(), first.Month(), 1, 0, 0, 0, 0, time.UTC)
		pick, err := compilePick(r, first)
		if err != nil {
			return nil, err
		}
		s.pick = pick
	case "year":
		s.kind = ruleMonth
		s.step = step * 12
		m := r.Month
		if m == 0 {
			m = first.Month()
		}
		if m < time.January || m > time.December {
			return nil, fmt.Errorf("moja: a repeating event cannot have month: %d", r.Month)
		}
		s.begin = time.Date(first.Year(), m, 1, 0, 0, 0, 0, time.UTC)
		pick, err := compilePick(r, first)
		if err != nil {
			return nil, err
		}
		s.pick = pick
	default:
		return nil, fmt.Errorf("moja: a rule repeats every day, week, month, year, not %q", r.Every)
	}

	if !r.Until.IsZero() {
		s.until = compileUntil(r.Until, start, loc)
	}

	if len(r.Except) > 0 {
		s.except = make([]time.Time, len(r.Except))
		for i, d := range r.Except {
			s.except[i] = dateOnly(d)
		}
	}
	if len(r.Changed) > 0 {
		s.changed = make(map[time.Time]RepeatChange[T], len(r.Changed))
		for d, ch := range r.Changed {
			s.changed[dateOnly(d)] = ch
		}
	}
	return s, nil
}

func compilePick[T any](r *RepeatRule[T], first time.Time) (monthPick, error) {
	if r.Nth != nil {
		nth := *r.Nth
		if nth < -1 || nth == 0 || nth > 5 {
			return monthPick{}, fmt.Errorf("moja: a repeating event cannot have nth: %d", nth)
		}
		var wd int
		if r.Weekday == nil {
			wd = isoWeekday(first)
		} else {
			var err error
			wd, err = toISOWeekday(*r.Weekday, "weekday")
			if err != nil {
				return monthPick{}, err
			}
		}
		return monthPick{isNth: true, nth: nth, weekday: wd}, nil
	}
	short := cmp.Or(r.Short, "skip")
	if short != "skip" && short != "last" {
		return monthPick{}, fmt.Errorf("moja: a repeating event cannot have short: %q", r.Short)
	}
	day := r.Day
	if day == 0 {
		day = first.Day()
	}
	if day < 1 || day > 31 {
		return monthPick{}, fmt.Errorf("moja: a repeating event cannot have day: %d", r.Day)
	}
	return monthPick{day: day, short: short}, nil
}

func compileUntil(until, start time.Time, loc *time.Location) time.Time {
	if isDateOnly(until) {
		return dateOnly(until)
	}
	at := fitTime(until, loc)
	day := dateOnly(at)
	if wallClockAfter(start, at) {
		return addDays(day, -1)
	}
	return day
}

// -- Expansion ----------------------------------------------------------------

func expandSeries[T any](ev RepeatEvent[T], from, to time.Time) ([]RepeatEvent[T], error) {
	s, err := compileSeries(ev)
	if err != nil {
		return nil, err
	}
	var out []RepeatEvent[T]
	for _, day := range seriesDates(s, addDays(from, -s.span), to) {
		if slices.Contains(s.except, day) {
			continue
		}
		if _, changed := s.changed[day]; changed {
			continue
		}
		out = append(out, occurrence(ev, s, day))
	}
	for day, ch := range s.changed {
		if slices.Contains(s.except, day) {
			continue
		}
		if matched := seriesDates(s, day, day); len(matched) != 1 || !matched[0].Equal(day) {
			continue
		}
		one := applyChange(occurrence(ev, s, day), ch, s.loc)
		if touchesRange(one, from, to) {
			out = append(out, one)
		}
	}
	slices.SortStableFunc(out, func(a, b RepeatEvent[T]) int {
		return compareWall(a.Start, b.Start)
	})
	return out, nil
}

func applyChange[T any](ev RepeatEvent[T], ch RepeatChange[T], loc *time.Location) RepeatEvent[T] {
	if !ch.Start.IsZero() {
		ev.Start = fitTime(ch.Start, loc)
	}
	if !ch.End.IsZero() {
		ev.End = fitTime(ch.End, loc)
	}
	if ch.Apply != nil {
		ev.Data = ch.Apply(ev.Data)
	}
	return ev
}

func mergeChange[T any](prev, next RepeatChange[T]) RepeatChange[T] {
	if !next.Start.IsZero() {
		prev.Start = next.Start
	}
	if !next.End.IsZero() {
		prev.End = next.End
	}
	if next.Apply != nil {
		if prev.Apply == nil {
			prev.Apply = next.Apply
		} else {
			a, b := prev.Apply, next.Apply
			prev.Apply = func(d T) T { return b(a(d)) }
		}
	}
	return prev
}

func touchesRange[T any](ev RepeatEvent[T], from, to time.Time) bool {
	first := dateOnly(ev.Start)
	last := first
	if !ev.End.IsZero() {
		if ed := dateOnly(ev.End); ed.After(last) {
			last = ed
		}
	}
	return !first.After(to) && !last.Before(from)
}

func occurrence[T any](ev RepeatEvent[T], s *series[T], day time.Time) RepeatEvent[T] {
	by := daysDiff(day, s.first)
	move := func(d time.Time) time.Time { return addDays(d, by) }
	start := onDate(s.start, move, s.loc)
	var end time.Time
	if !s.end.IsZero() {
		end = onDate(s.end, move, s.loc)
		if compareWall(end, start) < 0 {
			dur := max(wallDiffSeconds(s.end, s.start), 0)
			end = InZone(wallAddSeconds(start, dur), s.loc)
		}
	}
	ev.Start = start
	ev.End = end
	ev.RepeatDay = day
	return ev
}

func onDate(at time.Time, move func(time.Time) time.Time, loc *time.Location) time.Time {
	day := dateOnly(at)
	to := move(day)
	if to.Equal(day) {
		return at
	}
	hh, mm, ss := at.Clock()
	wall := time.Date(to.Year(), to.Month(), to.Day(), hh, mm, ss, at.Nanosecond(), time.UTC)
	return InZone(wall, loc)
}

func seriesDates[T any](s *series[T], lo, hi time.Time) []time.Time {
	if !s.until.IsZero() && s.until.Before(hi) {
		hi = s.until
	}
	if s.first.After(lo) {
		lo = s.first
	}
	if lo.After(hi) {
		return nil
	}
	switch s.kind {
	case ruleDay:
		first := (daysDiff(lo, s.first) + s.step - 1) / s.step
		last := daysDiff(hi, s.first) / s.step
		if s.count != nil {
			last = min(last, *s.count-1)
		}
		if first > last {
			return nil
		}
		out := make([]time.Time, 0, last-first+1)
		for i := first; i <= last; i++ {
			out = append(out, addDays(s.first, i*s.step))
		}
		return out

	case ruleWeek:
		week := addDays(s.first, -weekdayOffset(isoWeekday(s.first), s.starts))
		offsets := make([]int, 0, len(s.days))
		for _, wd := range s.days {
			o := weekdayOffset(wd, s.starts)
			if !slices.Contains(offsets, o) {
				offsets = append(offsets, o)
			}
		}
		slices.Sort(offsets)
		first := daysDiff(lo, week) / (7 * s.step)
		last := daysDiff(hi, week) / (7 * s.step)
		return gatherDates(s, lo, hi, first, last, func(index int) []time.Time {
			base := index * 7 * s.step
			row := make([]time.Time, len(offsets))
			for i, o := range offsets {
				row[i] = addDays(week, base+o)
			}
			return row
		})

	case ruleMonth:
		first := monthsDiff(s.begin, lo) / s.step
		last := monthsDiff(s.begin, hi) / s.step
		return gatherDates(s, lo, hi, first, last, func(index int) []time.Time {
			m := shiftMonth(s.begin, index*s.step)
			if d, ok := pickDay(m, s.pick); ok {
				return []time.Time{d}
			}
			return nil
		})
	}
	return nil
}

func gatherDates[T any](s *series[T], lo, hi time.Time, first, last int, gen func(int) []time.Time) []time.Time {
	if s.count != nil {
		first = 0
	} else if first < 0 {
		first = 0
	}
	var out []time.Time
	seen := 0
	for i := first; i <= last; i++ {
		for _, d := range gen(i) {
			if d.Before(s.first) {
				continue
			}
			if s.count != nil {
				if seen >= *s.count {
					return out
				}
				seen++
			}
			if d.After(hi) {
				return out
			}
			if !d.Before(lo) {
				out = append(out, d)
			}
		}
	}
	return out
}

func pickDay(month time.Time, p monthPick) (time.Time, bool) {
	dim := daysInMonth(month.Year(), month.Month())
	if !p.isNth {
		if p.day <= dim {
			return time.Date(month.Year(), month.Month(), p.day, 0, 0, 0, 0, time.UTC), true
		}
		if p.short == "last" {
			return time.Date(month.Year(), month.Month(), dim, 0, 0, 0, 0, time.UTC), true
		}
		return time.Time{}, false
	}
	if p.nth == -1 {
		last := time.Date(month.Year(), month.Month(), dim, 0, 0, 0, 0, time.UTC)
		return addDays(last, -floorMod(isoWeekday(last)-p.weekday, 7)), true
	}
	day := 1 + floorMod(p.weekday-isoWeekday(month), 7) + (p.nth-1)*7
	if day <= dim {
		return time.Date(month.Year(), month.Month(), day, 0, 0, 0, 0, time.UTC), true
	}
	return time.Time{}, false
}

// -- Shift --------------------------------------------------------------------

func shiftRule[T any](s *series[T], rule *RepeatRule[T], day, to time.Time, by int) (time.Time, func(time.Time) (time.Time, bool)) {
	switch s.kind {
	case ruleDay:
		return addDays(s.first, by), func(d time.Time) (time.Time, bool) {
			return addDays(d, by), true
		}

	case ruleWeek:
		if by%7 != 0 {
			turn := func(w int) time.Weekday {
				iso := floorMod(w+by-1, 7) + 1
				if iso == 7 {
					return time.Sunday
				}
				return time.Weekday(iso)
			}
			wds := make([]time.Weekday, len(s.days))
			for i, w := range s.days {
				wds[i] = turn(w)
			}
			slices.Sort(wds)
			rule.Weekdays = wds
			starts := turn(s.starts)
			rule.WeekStartsOn = &starts
		}
		return addDays(s.first, by), func(d time.Time) (time.Time, bool) {
			return addDays(d, by), true
		}

	case ruleMonth:
		np := s.pick
		if !np.isNth {
			np.day = to.Day()
		} else {
			dim := daysInMonth(to.Year(), to.Month())
			last := to.Day()+7 > dim
			if last && (np.nth == -1 || to.Day() > 28) {
				np.nth = -1
			} else {
				np.nth = (to.Day()-1)/7 + 1
			}
			np.weekday = isoWeekday(to)
		}
		mby := monthsDiff(day, to)
		goDay := func(d time.Time) (time.Time, bool) {
			m := shiftMonth(time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, time.UTC), mby)
			return pickDay(m, np)
		}
		old := s.begin
		for i := range 1201 {
			if d, ok := pickDay(shiftMonth(s.begin, i*s.step), s.pick); ok && !d.Before(s.first) {
				old = d
				break
			}
		}
		first, ok := goDay(old)
		if !ok {
			first = shiftMonth(time.Date(old.Year(), old.Month(), 1, 0, 0, 0, 0, time.UTC), mby)
		}
		if !np.isNth {
			rule.Day = np.day
		} else {
			nth := np.nth
			rule.Nth = &nth
			wd := fromISOWeekday(np.weekday)
			rule.Weekday = &wd
		}
		if s.yearly {
			rule.Month = first.Month()
		}
		return first, goDay
	}
	return s.first, func(d time.Time) (time.Time, bool) { return d, true }
}

// -- Helpers ------------------------------------------------------------------

func cloneRule[T any](r *RepeatRule[T]) *RepeatRule[T] {
	cp := *r
	cp.Weekdays = slices.Clone(r.Weekdays)
	cp.Except = slices.Clone(r.Except)
	cp.Changed = maps.Clone(r.Changed)
	return &cp
}

func fitTime(at time.Time, loc *time.Location) time.Time {
	if loc == nil || at.Location() == loc {
		return at
	}
	return at.In(loc)
}

func backTime[T any](at time.Time, ev RepeatEvent[T]) time.Time {
	if ev.Start.Location() == time.UTC {
		return at.UTC()
	}
	return at
}

func dateOnly(t time.Time) time.Time {
	y, m, d := t.Date()
	return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
}

func isDateOnly(t time.Time) bool {
	return t.Location() == time.UTC && t.Hour() == 0 && t.Minute() == 0 && t.Second() == 0 && t.Nanosecond() == 0
}

func daysDiff(a, b time.Time) int {
	return int((a.Unix() - b.Unix()) / 86400)
}

func addDays(d time.Time, n int) time.Time {
	return d.AddDate(0, 0, n)
}

func monthsDiff(from, to time.Time) int {
	return (to.Year()-from.Year())*12 + int(to.Month()-from.Month())
}

func shiftMonth(begin time.Time, delta int) time.Time {
	return time.Date(begin.Year(), begin.Month()+time.Month(delta), 1, 0, 0, 0, 0, time.UTC)
}

func daysInMonth(year int, month time.Month) int {
	return time.Date(year, month+1, 0, 0, 0, 0, 0, time.UTC).Day()
}

func isoWeekday(t time.Time) int {
	if w := t.Weekday(); w == time.Sunday {
		return 7
	} else {
		return int(w)
	}
}

func fromISOWeekday(iso int) time.Weekday {
	if iso == 7 {
		return time.Sunday
	}
	return time.Weekday(iso)
}

func toISOWeekday(w time.Weekday, key string) (int, error) {
	if w == 0 || w == 7 {
		return 7, nil
	}
	if w >= 1 && w <= 6 {
		return int(w), nil
	}
	return 0, fmt.Errorf("moja: a repeating event cannot have %s: %d", key, w)
}

func weekdayOffset(weekday, starts int) int { return floorMod(weekday-starts, 7) }

func floorMod(a, b int) int { return ((a % b) + b) % b }

func compareWall(a, b time.Time) int {
	ay, am, ad := a.Date()
	by, bm, bd := b.Date()
	if c := cmp.Compare(ay, by); c != 0 {
		return c
	}
	if c := cmp.Compare(am, bm); c != 0 {
		return c
	}
	if c := cmp.Compare(ad, bd); c != 0 {
		return c
	}
	ah, amm, as := a.Clock()
	bh, bmm, bs := b.Clock()
	if c := cmp.Compare(ah, bh); c != 0 {
		return c
	}
	if c := cmp.Compare(amm, bmm); c != 0 {
		return c
	}
	if c := cmp.Compare(as, bs); c != 0 {
		return c
	}
	return cmp.Compare(a.Nanosecond(), b.Nanosecond())
}

func wallClockAfter(a, b time.Time) bool {
	ah, am, as := a.Clock()
	bh, bm, bs := b.Clock()
	if ah != bh {
		return ah > bh
	}
	if am != bm {
		return am > bm
	}
	if as != bs {
		return as > bs
	}
	return a.Nanosecond() > b.Nanosecond()
}

func wallDiffSeconds(a, b time.Time) int64 {
	au := time.Date(a.Year(), a.Month(), a.Day(), a.Hour(), a.Minute(), a.Second(), 0, time.UTC)
	bu := time.Date(b.Year(), b.Month(), b.Day(), b.Hour(), b.Minute(), b.Second(), 0, time.UTC)
	return au.Unix() - bu.Unix()
}

func wallAddSeconds(a time.Time, seconds int64) time.Time {
	u := time.Date(a.Year(), a.Month(), a.Day(), a.Hour(), a.Minute(), a.Second(), a.Nanosecond(), time.UTC)
	return u.Add(time.Duration(seconds) * time.Second)
}
