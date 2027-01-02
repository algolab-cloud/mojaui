package ui

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"math"
	"net/url"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/a-h/templ"
	"github.com/algolab-cloud/mojaui/go/moja"
)

// SchedulerOff is a period during which a resource cannot be booked.
type SchedulerOff struct {
	Start  time.Time
	End    time.Time
	AllDay bool
	Label  string
}

// SchedulerResource is one row of a Scheduler board.
type SchedulerResource struct {
	Value string
	Label string
	Note  string
	Group string
	// Avatar shows initials when true and AvatarSrc is empty.
	Avatar bool
	// AvatarSrc shows an image avatar when set.
	AvatarSrc string
	Icon      string
	// Hours is the bookable [open, close] hours of the day, e.g. [2]int{8, 17}.
	// Zero means all day.
	Hours [2]int
	// Days are the bookable ISO weekdays (1=Monday .. 7=Sunday). Empty means all days.
	Days     []int
	Off      []SchedulerOff
	Capacity int
}

// SchedulerCategory defines a colour and accessible name for events.
type SchedulerCategory struct {
	Value string
	Label string
	Tone  string
}

// SchedulerEvent is one booking or unplanned item on a Scheduler board.
type SchedulerEvent struct {
	Value    string
	Label    string
	Resource string
	// Start is zero for an unplanned item in the waiting list.
	Start time.Time
	// End is zero to default to one hour after Start (or same day when AllDay).
	End    time.Time
	AllDay bool
	// Minutes is the duration of an unplanned item (default 60).
	Minutes  int
	Category string
	Tone     string
	Note     string
	Icon     string
	Badge    string
	Disabled bool
}

// SchedulerProps configures a Scheduler board.
type SchedulerProps struct {
	ID        string
	Label     string
	Resources []SchedulerResource
	Events    []SchedulerEvent
	// Date is any day in the shown period. Zero defaults to today.
	Date time.Time
	// View: day, week (default), weeks or month.
	View string
	// Views lists the view choices shown in the bar. Nil defaults to all four.
	Views []string
	// Now is the present wall-clock time. Zero defaults to moja.Now(ctx).
	Now         time.Time
	HideNowLine bool
	Categories  []SchedulerCategory
	HideLegend  bool
	// FirstHour defaults to 7 when nil.
	FirstHour *int
	// LastHour defaults to 19 when 0 (24 is midnight).
	LastHour     int
	Step         int
	SlotMinutes  int
	HideWeekends bool
	// WeekStartsOn: 0=Sunday .. 6=Saturday. Nil defaults to Sunday in English, Monday otherwise.
	WeekStartsOn *int
	// TimeFormat: "24" (default) or "12".
	TimeFormat string
	// Size: sm, default or lg.
	Size string
	// Variant: soft (default), outline or edge.
	Variant       string
	NameWidth     string
	NameLabel     string
	ColumnWidth   int
	Load          bool
	HideConflicts bool
	// Waiting: auto (default), always or none.
	Waiting          string
	WaitingLabel     string
	NoMove           bool
	NoResize         bool
	Refuse           []string
	OnNavigate       moja.JS
	OnSelect         moja.JS
	OnSlotSelect     moja.JS
	OnResourceSelect moja.JS
	OnMove           moja.JS
	Loading          bool
	Class            string
	Attrs            templ.Attributes

	ResourceSlot func(SchedulerResource) templ.Component
	EventSlot    func(SchedulerEvent) templ.Component
	Actions      templ.Component
	Empty        templ.Component
}

var (
	schedulerViews  = []string{"day", "week", "weeks", "month"}
	schedulerTones  = []string{"primary", "muted", "chart-1", "chart-2", "chart-3", "chart-4", "chart-5", "success", "warning", "info", "destructive"}
	schedulerWidths = map[string]int{"day": 72, "week": 136, "weeks": 88, "month": 40}
	schedulerSizes  = map[string]int{"sm": 26, "default": 42, "lg": 58}
	schedulerKeyRe  = regexp.MustCompile(`^[A-Za-z0-9_-]+$`)
)

const schedulerGap = 4

// SchedulerPeriod returns the first and last day shown for view and date.
// weekStartsOn is 0 for Sunday through 6 for Saturday.
func SchedulerPeriod(view string, date time.Time, weekStartsOn int) (time.Time, time.Time) {
	d := schedulerDateOnly(date)
	offset := (int(d.Weekday()) - weekStartsOn + 7) % 7
	start := d.AddDate(0, 0, -offset)
	switch view {
	case "day":
		return d, d
	case "week":
		return start, start.AddDate(0, 0, 6)
	case "weeks":
		return start, start.AddDate(0, 0, 13)
	case "month":
		first := time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, time.UTC)
		last := time.Date(d.Year(), d.Month()+1, 0, 0, 0, 0, 0, time.UTC)
		return first, last
	default:
		return start, start.AddDate(0, 0, 6)
	}
}

// SchedulerMove returns an updated copy of events after an on_move event.
func SchedulerMove(events []SchedulerEvent, params url.Values) []SchedulerEvent {
	item := params.Get("item")
	if item == "" {
		return events
	}
	if params.Get("waiting") == "true" {
		out := slices.Clone(events)
		for i, ev := range out {
			if ev.Value == item {
				mins := ev.Minutes
				if !ev.Start.IsZero() {
					from, to := schedulerBounds(ev.Start, ev.End, ev.AllDay)
					mins = int(to.Sub(from) / time.Minute)
				}
				ev.Start = time.Time{}
				ev.End = time.Time{}
				ev.AllDay = false
				ev.Minutes = mins
				out[i] = ev
			}
		}
		return out
	}
	resource := params.Get("resource")
	startStr := params.Get("start")
	endStr := params.Get("end")
	if resource == "" || startStr == "" || endStr == "" {
		return events
	}
	whole := params.Get("all_day") == "true"
	from, ok1 := schedulerParseParam(startStr, whole)
	to, ok2 := schedulerParseParam(endStr, whole)
	if !ok1 || !ok2 {
		return events
	}
	out := slices.Clone(events)
	for i, ev := range out {
		if ev.Value == item {
			ev.Resource = resource
			ev.AllDay = whole
			ev.Start = schedulerKeepZone(from, ev, whole)
			ev.End = schedulerKeepZone(to, ev, whole)
			out[i] = ev
		}
	}
	return out
}

// SchedulerFree reports whether an on_move or on_slot_select event fits in its
// resource without exceeding capacity or overlapping off periods.
func SchedulerFree(events []SchedulerEvent, resources []SchedulerResource, params url.Values) bool {
	if params.Get("waiting") == "true" {
		return true
	}
	row := params.Get("resource")
	startStr := params.Get("start")
	endStr := params.Get("end")
	if row == "" || startStr == "" || endStr == "" {
		return false
	}
	var res *SchedulerResource
	for i := range resources {
		if resources[i].Value == row {
			res = &resources[i]
			break
		}
	}
	if res == nil {
		return false
	}
	whole := params.Get("all_day") == "true"
	from, ok1 := schedulerParseParam(startStr, whole)
	to, ok2 := schedulerParseParam(endStr, whole)
	if !ok1 || !ok2 {
		return false
	}
	ownFrom, ownTo := schedulerBounds(from, to, whole)
	own := schedulerSpan{from: ownFrom, to: ownTo}

	item := params.Get("item")
	var others []schedulerSpan
	for _, ev := range events {
		if ev.Start.IsZero() || ev.Value == item || ev.Resource != row {
			continue
		}
		f, t := schedulerBounds(ev.Start, ev.End, ev.AllDay)
		sp := schedulerSpan{from: f, to: t}
		if schedulerOver(sp, own) {
			others = append(others, sp)
		}
	}
	for _, off := range res.Off {
		f, t := schedulerBounds(off.Start, off.End, off.AllDay)
		if schedulerOver(schedulerSpan{from: f, to: t}, own) {
			return false
		}
	}
	cap := res.Capacity
	if cap <= 0 {
		cap = 1
	}
	all := append([]schedulerSpan{own}, others...)
	return schedulerMost(all) <= cap
}

func schedulerParseParam(text string, whole bool) (time.Time, bool) {
	if whole {
		t, err := time.Parse("2006-01-02", text)
		return t, err == nil
	}
	t, err := time.Parse("2006-01-02T15:04:05", text)
	if err != nil {
		t, err = time.Parse("2006-01-02 15:04:05", text)
	}
	return t, err == nil
}

func schedulerKeepZone(at time.Time, ev SchedulerEvent, whole bool) time.Time {
	if whole || ev.Start.IsZero() || ev.Start.Location() == time.UTC {
		return at
	}
	return moja.InZone(at, ev.Start.Location())
}

// -- Internal view models -----------------------------------------------------

type schedulerScale struct {
	days  []time.Time
	from  int
	span  int
	total int
}

type schedulerSpan struct {
	from, to time.Time
}

type schedulerShade struct {
	from, until time.Time
	at, to      int
	label       string
}

type schedulerEventView struct {
	source   SchedulerEvent
	value    string
	key      string
	label    string
	note     string
	icon     string
	badge    string
	disabled bool
	category string
	tone     string
	resource string
	whole    bool
	start    time.Time
	finish   time.Time
	until    time.Time
	at       int
	to       int
	first    bool
	last     bool
	line     int
	conflict bool
	minutes  int
}

type schedulerRowView struct {
	source    SchedulerResource
	value     string
	key       string
	label     string
	note      string
	group     string
	avatar    bool
	avatarSrc string
	icon      string
	capacity  int
	events    []schedulerEventView
	height    int
	shade     []schedulerShade
	closed    string
	off       string
	hasOpen   bool
	open      int
	load      *int
}

type schedulerGroupView struct {
	name  string
	index int
	rows  []schedulerRowView
}

type schedulerColumnView struct {
	label string
	above string
	now   bool
}

type schedulerUI struct {
	id        string
	onSelect  moja.JS
	moves     bool
	stretches bool
	format    string
	variant   string
	size      string
	height    int
	view      string
}

type schedulerBoard struct {
	p         SchedulerProps
	ui        schedulerUI
	date      time.Time
	today     time.Time
	now       time.Time
	scale     schedulerScale
	columns   []schedulerColumnView
	width     int
	groups    []schedulerGroupView
	lastValue string
	lastIndex int
	waits     []schedulerEventView
	tray      bool
	hasNowAt  bool
	nowAt     float64
	title     string
	snap      int
	daysJSON  string
	textJSON  string
}

func schedulerBuild(ctx context.Context, p SchedulerProps) schedulerBoard {
	now := p.Now
	if now.IsZero() {
		now = moja.Now(ctx)
	}
	now = schedulerWall(now)
	today := schedulerDateOnly(now)
	date := today
	if !p.Date.IsZero() {
		date = schedulerDateOnly(p.Date)
	}
	weekStart := 1
	if p.WeekStartsOn != nil {
		weekStart = *p.WeekStartsOn
	} else if strings.HasPrefix(moja.Locale(ctx), "en") {
		weekStart = 0
	}
	first, last := SchedulerPeriod(p.View, date, weekStart)

	var days []time.Time
	for d := first; !d.After(last); d = d.AddDate(0, 0, 1) {
		if p.View == "day" || !p.HideWeekends || schedulerISOWeekday(d) < 6 {
			days = append(days, d)
		}
	}

	firstHour := 7
	if p.FirstHour != nil {
		firstHour = *p.FirstHour
	}
	lastHour := p.LastHour
	if lastHour == 0 {
		lastHour = 19
	}
	from := firstHour * 60
	span := lastHour*60 - from
	scale := schedulerScale{days: days, from: from, span: span, total: span * len(days)}

	catMap := make(map[string]SchedulerCategory, len(p.Categories))
	for _, c := range p.Categories {
		catMap[c.Value] = c
	}

	var waitingSrc, plannedSrc []SchedulerEvent
	for _, ev := range p.Events {
		if ev.Start.IsZero() {
			waitingSrc = append(waitingSrc, ev)
		} else {
			plannedSrc = append(plannedSrc, ev)
		}
	}

	byRow := map[string][]schedulerEventView{}
	for _, src := range plannedSrc {
		ev := schedulerMakeEvent(src, catMap, scale)
		if ev.to > ev.at {
			byRow[ev.resource] = append(byRow[ev.resource], ev)
		}
	}

	height := schedulerSizes[p.Size]
	rows := make([]schedulerRowView, len(p.Resources))
	for i, res := range p.Resources {
		rows[i] = schedulerMakeRow(res, byRow[res.Value], scale, height, p)
	}

	groups := schedulerMakeGroups(rows)
	lastVal := ""
	lastIdx := -1
	if len(groups) > 0 {
		lg := groups[len(groups)-1]
		if len(lg.rows) > 0 {
			lastVal = lg.rows[len(lg.rows)-1].value
			lastIdx = lg.index
		}
	}

	waits := make([]schedulerEventView, len(waitingSrc))
	for i, src := range waitingSrc {
		waits[i] = schedulerMakeWait(src, catMap)
	}

	var columns []schedulerColumnView
	if p.View == "day" {
		for h := firstHour; h < lastHour; h++ {
			columns = append(columns, schedulerColumnView{label: schedulerClock(ctx, h*60, p.TimeFormat)})
		}
	} else {
		for _, d := range days {
			if p.View == "month" {
				columns = append(columns, schedulerColumnView{
					label: strconv.Itoa(d.Day()),
					above: schedulerShortDay(ctx, schedulerISOWeekday(d)),
					now:   d.Equal(today),
				})
			} else {
				columns = append(columns, schedulerColumnView{
					label: schedulerShortDay(ctx, schedulerISOWeekday(d)) + " " + strconv.Itoa(d.Day()),
					now:   d.Equal(today),
				})
			}
		}
	}

	width := p.ColumnWidth
	if width <= 0 {
		width = schedulerWidths[p.View]
	}

	moves := !p.OnMove.IsZero()
	ui := schedulerUI{
		id:        p.ID,
		onSelect:  p.OnSelect,
		moves:     moves && !p.NoMove,
		stretches: moves && !p.NoResize,
		format:    p.TimeFormat,
		variant:   p.Variant,
		size:      p.Size,
		height:    height,
		view:      p.View,
	}

	hasNowAt := !p.HideNowLine && schedulerHasDate(days, today)
	var nowAt float64
	if hasNowAt && scale.total > 0 {
		nowAt = float64(schedulerAt(now, scale)) / float64(scale.total)
	}

	dayStrs := make([]string, len(days))
	for i, d := range days {
		dayStrs[i] = d.Format("2006-01-02")
	}
	daysBytes, _ := json.Marshal(dayStrs)

	return schedulerBoard{
		p:         p,
		ui:        ui,
		date:      date,
		today:     today,
		now:       now,
		scale:     scale,
		columns:   columns,
		width:     width,
		groups:    groups,
		lastValue: lastVal,
		lastIndex: lastIdx,
		waits:     waits,
		tray:      p.Waiting == "always" || (p.Waiting == "auto" && len(waits) > 0),
		hasNowAt:  hasNowAt,
		nowAt:     nowAt,
		title:     schedulerTitle(ctx, p.View, days),
		snap:      schedulerSnap(p.View, p.Step, span),
		daysJSON:  string(daysBytes),
		textJSON:  schedulerTextsJSON(ctx),
	}
}

func schedulerMakeEvent(src SchedulerEvent, cats map[string]SchedulerCategory, scale schedulerScale) schedulerEventView {
	cat, hasCat := cats[src.Category]
	tone := src.Tone
	if tone == "" && hasCat {
		tone = cat.Tone
	}
	from, until := schedulerBounds(src.Start, src.End, src.AllDay)
	finish := until
	if src.AllDay {
		finish = until.AddDate(0, 0, -1)
	}
	catLabel := ""
	if hasCat {
		catLabel = cat.Label
	}
	return schedulerEventView{
		source:   src,
		value:    src.Value,
		key:      schedulerKey(src.Value),
		label:    src.Label,
		note:     src.Note,
		icon:     src.Icon,
		badge:    src.Badge,
		disabled: src.Disabled,
		category: catLabel,
		tone:     schedulerToken(tone),
		resource: src.Resource,
		whole:    src.AllDay,
		start:    from,
		finish:   finish,
		until:    until,
		at:       schedulerAt(from, scale),
		to:       schedulerAt(until, scale),
		first:    schedulerHasDate(scale.days, schedulerDateOnly(from)),
		last:     schedulerHasDate(scale.days, schedulerDateOnly(until.Add(-time.Second))),
	}
}

func schedulerMakeWait(src SchedulerEvent, cats map[string]SchedulerCategory) schedulerEventView {
	cat, hasCat := cats[src.Category]
	tone := src.Tone
	if tone == "" && hasCat {
		tone = cat.Tone
	}
	catLabel := ""
	if hasCat {
		catLabel = cat.Label
	}
	mins := src.Minutes
	if mins <= 0 {
		mins = 60
	}
	return schedulerEventView{
		source:   src,
		value:    src.Value,
		key:      schedulerKey(src.Value),
		label:    src.Label,
		note:     src.Note,
		icon:     src.Icon,
		badge:    src.Badge,
		disabled: src.Disabled,
		category: catLabel,
		tone:     schedulerToken(tone),
		minutes:  mins,
	}
}

func schedulerMakeRow(src SchedulerResource, rawEvents []schedulerEventView, scale schedulerScale, height int, p SchedulerProps) schedulerRowView {
	cap := src.Capacity
	if cap <= 0 {
		cap = 1
	}
	events, lines := schedulerStack(rawEvents)
	if !p.HideConflicts {
		for i := range events {
			events[i].conflict = schedulerHasConflict(events[i], events, cap)
		}
	}
	closed := schedulerClosed(src, scale)
	off := make([]schedulerShade, 0, len(src.Off))
	for _, one := range src.Off {
		from, until := schedulerBounds(one.Start, one.End, one.AllDay)
		off = append(off, schedulerShade{
			from:  from,
			until: until,
			at:    schedulerAt(from, scale),
			to:    schedulerAt(until, scale),
			label: one.Label,
		})
	}
	var shade []schedulerShade
	for _, part := range closed {
		coveredByOff := false
		for _, o := range off {
			if o.at <= part.at && o.to >= part.to {
				coveredByOff = true
				break
			}
		}
		if !coveredByOff && part.to > part.at {
			shade = append(shade, part)
		}
	}
	for _, o := range off {
		if o.to > o.at {
			shade = append(shade, o)
		}
	}

	minHeight := 50
	if p.Load {
		minHeight = 56
	} else if p.Size == "sm" {
		minHeight = 34
	}
	rowHeight := max(max(lines, 1)*(height+schedulerGap)+schedulerGap, minHeight)

	closedPairs := make([][2]string, len(closed))
	for i, c := range closed {
		closedPairs[i] = [2]string{schedulerISO(c.from, false), schedulerISO(c.until, false)}
	}
	closedJSON, _ := json.Marshal(closedPairs)

	offPairs := make([][2]string, len(off))
	for i, o := range off {
		offPairs[i] = [2]string{schedulerISO(o.from, false), schedulerISO(o.until, false)}
	}
	offJSON, _ := json.Marshal(offPairs)

	hasOpen := src.Hours != [2]int{}
	openMins := src.Hours[0] * 60

	allShade := make([]schedulerShade, 0, len(closed)+len(off))
	allShade = append(allShade, closed...)
	allShade = append(allShade, off...)
	load := schedulerLoad(events, allShade, scale, cap)

	return schedulerRowView{
		source:    src,
		value:     src.Value,
		key:       schedulerKey(src.Value),
		label:     src.Label,
		note:      src.Note,
		group:     src.Group,
		avatar:    src.Avatar,
		avatarSrc: src.AvatarSrc,
		icon:      src.Icon,
		capacity:  cap,
		events:    events,
		height:    rowHeight,
		shade:     shade,
		closed:    string(closedJSON),
		off:       string(offJSON),
		hasOpen:   hasOpen,
		open:      openMins,
		load:      load,
	}
}

func schedulerClosed(src SchedulerResource, scale schedulerScale) []schedulerShade {
	openH, closeH := 0, 24
	if src.Hours != [2]int{} {
		openH, closeH = src.Hours[0], src.Hours[1]
	}
	var out []schedulerShade
	for i, day := range scale.days {
		var intervals [][2]int
		if len(src.Days) > 0 && !slices.Contains(src.Days, schedulerISOWeekday(day)) {
			intervals = [][2]int{{0, 24}}
		} else {
			intervals = [][2]int{{0, openH}, {closeH, 24}}
		}
		begins := i*scale.span - scale.from
		for _, iv := range intervals {
			from := max(iv[0]*60, scale.from)
			to := min(iv[1]*60, scale.from+scale.span)
			if to > from {
				out = append(out, schedulerShade{
					from:  day.Add(time.Duration(from) * time.Minute),
					until: day.Add(time.Duration(to) * time.Minute),
					at:    begins + from,
					to:    begins + to,
				})
			}
		}
	}
	return out
}

func schedulerStack(events []schedulerEventView) ([]schedulerEventView, int) {
	sorted := slices.Clone(events)
	slices.SortStableFunc(sorted, func(a, b schedulerEventView) int {
		if a.at != b.at {
			return a.at - b.at
		}
		if a.to != b.to {
			return b.to - a.to
		}
		return strings.Compare(a.label, b.label)
	})
	var ends []int
	for i := range sorted {
		placed := false
		for line, end := range ends {
			if end <= sorted[i].at {
				sorted[i].line = line
				ends[line] = sorted[i].to
				placed = true
				break
			}
		}
		if !placed {
			sorted[i].line = len(ends)
			ends = append(ends, sorted[i].to)
		}
	}
	return sorted, len(ends)
}

func schedulerHasConflict(ev schedulerEventView, all []schedulerEventView, capacity int) bool {
	own := schedulerSpan{from: ev.start, to: ev.until}
	var near []schedulerSpan
	for _, one := range all {
		sp := schedulerSpan{from: one.start, to: one.until}
		if schedulerOver(sp, own) {
			start := sp.from
			if start.Before(ev.start) {
				start = ev.start
			}
			near = append(near, schedulerSpan{from: start, to: sp.to})
		}
	}
	return schedulerMost(near) > capacity
}

func schedulerLoad(events []schedulerEventView, shade []schedulerShade, scale schedulerScale, capacity int) *int {
	free := scale.total - schedulerCovered(shade)
	if free <= 0 {
		return nil
	}
	booked := 0
	for _, ev := range events {
		booked += ev.to - ev.at
	}
	pct := int(math.Round(float64(booked*100) / float64(free*capacity)))
	return &pct
}

func schedulerCovered(shade []schedulerShade) int {
	if len(shade) == 0 {
		return 0
	}
	ranges := make([][2]int, len(shade))
	for i, s := range shade {
		ranges[i] = [2]int{s.at, s.to}
	}
	slices.SortFunc(ranges, func(a, b [2]int) int {
		if a[0] != b[0] {
			return a[0] - b[0]
		}
		return a[1] - b[1]
	})
	sum, last := 0, 0
	for _, r := range ranges {
		sum += max(r[1]-max(r[0], last), 0)
		last = max(r[1], last)
	}
	return sum
}

func schedulerMakeGroups(rows []schedulerRowView) []schedulerGroupView {
	var order []string
	for _, r := range rows {
		if !slices.Contains(order, r.group) {
			order = append(order, r.group)
		}
	}
	groups := make([]schedulerGroupView, len(order))
	for i, name := range order {
		var list []schedulerRowView
		for _, r := range rows {
			if r.group == name {
				list = append(list, r)
			}
		}
		groups[i] = schedulerGroupView{name: name, index: i, rows: list}
	}
	return groups
}

// -- Time helpers -------------------------------------------------------------

func schedulerWall(t time.Time) time.Time {
	y, m, d := t.Date()
	hh, mm, ss := t.Clock()
	return time.Date(y, m, d, hh, mm, ss, 0, time.UTC)
}

func schedulerDateOnly(t time.Time) time.Time {
	y, m, d := t.Date()
	return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
}

func schedulerBounds(start, end time.Time, allDay bool) (time.Time, time.Time) {
	var from, to time.Time
	if allDay {
		from = schedulerDateOnly(start)
		if end.IsZero() {
			to = from.AddDate(0, 0, 1)
		} else {
			to = schedulerDateOnly(end).AddDate(0, 0, 1)
		}
	} else {
		from = schedulerWall(start)
		if end.IsZero() {
			to = from.Add(time.Hour)
		} else {
			to = schedulerWall(end)
		}
	}
	if to.Before(from) {
		return from, from
	}
	return from, to
}

func schedulerOver(a, b schedulerSpan) bool {
	return a.from.Before(b.to) && b.from.Before(a.to)
}

func schedulerMost(ranges []schedulerSpan) int {
	best := 0
	for _, r := range ranges {
		count := 0
		for _, other := range ranges {
			if !other.from.After(r.from) && other.to.After(r.from) {
				count++
			}
		}
		if count > best {
			best = count
		}
	}
	return best
}

func schedulerAt(at time.Time, scale schedulerScale) int {
	day := schedulerDateOnly(at)
	before := 0
	inDays := false
	for _, d := range scale.days {
		if d.Before(day) {
			before++
		} else if d.Equal(day) {
			inDays = true
		}
	}
	if !inDays {
		return before * scale.span
	}
	mins := at.Hour()*60 + at.Minute()
	pos := before*scale.span + (mins - scale.from)
	return min(max(pos, before*scale.span), (before+1)*scale.span)
}

func schedulerHasDate(days []time.Time, target time.Time) bool {
	for _, d := range days {
		if d.Equal(target) {
			return true
		}
	}
	return false
}

func schedulerISOWeekday(t time.Time) int {
	if w := t.Weekday(); w == time.Sunday {
		return 7
	} else {
		return int(w)
	}
}

func schedulerISO(at time.Time, whole bool) string {
	if whole {
		return at.Format("2006-01-02")
	}
	return at.Format("2006-01-02T15:04:05")
}

func schedulerOther(view string, date time.Time, by int) time.Time {
	switch view {
	case "day":
		return date.AddDate(0, 0, by)
	case "week":
		return date.AddDate(0, 0, 7*by)
	case "weeks":
		return date.AddDate(0, 0, 14*by)
	case "month":
		if by > 0 {
			return time.Date(date.Year(), date.Month()+1, 1, 0, 0, 0, 0, time.UTC)
		}
		return time.Date(date.Year(), date.Month()-1, 1, 0, 0, 0, 0, time.UTC)
	default:
		return date
	}
}

func schedulerSnap(view string, step, span int) int {
	switch view {
	case "day":
		return step
	case "week":
		return max(step, 30)
	default:
		return span
	}
}

func schedulerPlace(at, to int, scale schedulerScale) string {
	atPct := roundTo(float64(at)*100/float64(scale.total), 4)
	widePct := roundTo(float64(to-at)*100/float64(scale.total), 4)
	return "--at:" + precise(atPct) + "%;--wide:" + precise(widePct) + "%"
}

func schedulerToken(tone string) string {
	if tone == "" {
		return "primary"
	}
	if tone == "muted" {
		return "muted-foreground"
	}
	return tone
}

func schedulerKey(value string) string {
	if schedulerKeyRe.MatchString(value) {
		return value
	}
	return base64.RawURLEncoding.EncodeToString([]byte(value))
}

func schedulerInitials(name string) string {
	fields := strings.Fields(name)
	if len(fields) > 2 {
		fields = fields[:2]
	}
	var b strings.Builder
	for _, w := range fields {
		r, _ := utf8.DecodeRuneInString(w)
		if r != utf8.RuneError {
			b.WriteRune(r)
		}
	}
	return strings.ToUpper(b.String())
}

// -- Formatting and i18n ------------------------------------------------------

func schedulerViewName(ctx context.Context, view string) string {
	switch view {
	case "day":
		return moja.T(ctx, "Day")
	case "week":
		return moja.T(ctx, "Week")
	case "weeks":
		return moja.T(ctx, "2 weeks")
	case "month":
		return moja.T(ctx, "Month")
	default:
		return view
	}
}

func schedulerTitle(ctx context.Context, view string, days []time.Time) string {
	if len(days) == 0 {
		return ""
	}
	switch view {
	case "month":
		d := days[0]
		return moja.T(ctx, "%{month} %{year}", "month", schedulerMonthName(ctx, int(d.Month())), "year", d.Year())
	case "day":
		d := days[0]
		return moja.T(ctx, "%{weekday} %{day} %{month} %{year}",
			"weekday", schedulerDayName(ctx, schedulerISOWeekday(d)),
			"day", d.Day(),
			"month", schedulerMonthName(ctx, int(d.Month())),
			"year", d.Year(),
		)
	default:
		return schedulerBetween(ctx, days[0], days[len(days)-1])
	}
}

func schedulerBetween(ctx context.Context, from, to time.Time) string {
	fromStr := schedulerFullDate(ctx, from)
	if from.Year() == to.Year() {
		fromStr = schedulerShortDate(ctx, from)
	}
	return moja.T(ctx, "%{from} to %{to}", "from", fromStr, "to", schedulerFullDate(ctx, to))
}

func schedulerShortDate(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{day} %{month}", "day", d.Day(), "month", schedulerMonthName(ctx, int(d.Month())))
}

func schedulerFullDate(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{day} %{month} %{year}", "day", d.Day(), "month", schedulerMonthName(ctx, int(d.Month())), "year", d.Year())
}

func schedulerLongDay(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{weekday} %{day} %{month}",
		"weekday", schedulerDayName(ctx, schedulerISOWeekday(d)),
		"day", d.Day(),
		"month", schedulerMonthName(ctx, int(d.Month())),
	)
}

func schedulerMoment(ctx context.Context, ev schedulerEventView, format string) string {
	first := schedulerDateOnly(ev.start)
	last := schedulerDateOnly(ev.finish)
	switch {
	case ev.whole && first.Equal(last):
		return schedulerLongDay(ctx, first)
	case ev.whole:
		return schedulerBetween(ctx, first, last)
	case first.Equal(last):
		return schedulerLongDay(ctx, first) + ", " + schedulerHoursOf(ctx, ev, format)
	default:
		return schedulerLongDay(ctx, first) + ", " + schedulerTime(ctx, ev.start, format) + " – " +
			schedulerLongDay(ctx, last) + ", " + schedulerTime(ctx, ev.finish, format)
	}
}

func schedulerShortTime(ctx context.Context, ev schedulerEventView, format string) string {
	if ev.whole {
		first := schedulerDateOnly(ev.start)
		last := schedulerDateOnly(ev.finish)
		if first.Equal(last) {
			return schedulerShortDate(ctx, first)
		}
		return strconv.Itoa(first.Day()) + " – " + schedulerShortDate(ctx, last)
	}
	return schedulerHoursOf(ctx, ev, format)
}

func schedulerHoursOf(ctx context.Context, ev schedulerEventView, format string) string {
	return schedulerTime(ctx, ev.start, format) + " – " + schedulerTime(ctx, ev.finish, format)
}

func schedulerTime(ctx context.Context, at time.Time, format string) string {
	return schedulerClock(ctx, at.Hour()*60+at.Minute(), format)
}

func schedulerClock(ctx context.Context, minute int, format string) string {
	hour := minute / 60
	rest := fmt.Sprintf("%02d", minute%60)
	if format == "12" {
		h := hour % 12
		if h == 0 {
			h = 12
		}
		half := moja.T(ctx, "PM")
		if hour%24 < 12 {
			half = moja.T(ctx, "AM")
		}
		return fmt.Sprintf("%d:%s %s", h, rest, half)
	}
	return fmt.Sprintf("%02d:%s", hour, rest)
}

func schedulerLong(ctx context.Context, minutes int) string {
	switch {
	case minutes%1440 == 0:
		d := minutes / 1440
		return moja.TN(ctx, "1 day", "%{count} days", d, "count", d)
	case minutes >= 60 && minutes%60 == 0:
		return moja.T(ctx, "%{count} h", "count", minutes/60)
	case minutes > 60:
		return moja.T(ctx, "%{hours} h %{minutes} min", "hours", minutes/60, "minutes", minutes%60)
	default:
		return moja.T(ctx, "%{count} min", "count", minutes)
	}
}

func schedulerTextsJSON(ctx context.Context) string {
	days := make([]string, 7)
	short := make([]string, 7)
	for i := range 7 {
		days[i] = schedulerDayName(ctx, i+1)
		short[i] = schedulerShortDay(ctx, i+1)
	}
	months := make([]string, 12)
	for i := range 12 {
		months[i] = schedulerMonthName(ctx, i+1)
	}
	payload := map[string]any{
		"taken":   moja.T(ctx, "{name} is taken at that time."),
		"away":    moja.T(ctx, "{name} cannot be booked at that time."),
		"full":    moja.T(ctx, "No row has room for it."),
		"waiting": moja.T(ctx, "Back to the list"),
		"moved":   moja.T(ctx, "{label} moved: {when}"),
		"refused": moja.T(ctx, "{label} was not moved."),
		"am":      moja.T(ctx, "AM"),
		"pm":      moja.T(ctx, "PM"),
		"days":    days,
		"short":   short,
		"months":  months,
		"day":     moja.T(ctx, "%{weekday} %{day} %{month}", "weekday", "{weekday}", "day", "{day}", "month", "{month}"),
	}
	b, _ := json.Marshal(payload)
	return string(b)
}

func schedulerDayName(ctx context.Context, iso int) string {
	names := [7]string{"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"}
	return moja.T(ctx, names[iso-1])
}

func schedulerShortDay(ctx context.Context, iso int) string {
	names := [7]string{"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"}
	return moja.T(ctx, names[iso-1])
}

func schedulerMonthName(ctx context.Context, month int) string {
	names := [12]string{"January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"}
	return moja.T(ctx, names[month-1])
}

func schedulerLook(variant string) string {
	switch variant {
	case "outline":
		return "border bg-card shadow-xs"
	case "edge":
		return "border-s-[3px] border-(--tone) bg-[color-mix(in_oklab,var(--muted)_85%,var(--card))]"
	default:
		return "border border-(color:--tone)/40 bg-[color-mix(in_oklab,var(--tone)_16%,var(--card))]"
	}
}

func schedulerGoAttrs(onNav moja.JS, date time.Time, view string) templ.Attributes {
	return moja.Attrs(
		moja.OnClick(onNav),
		templ.Attributes{
			"phx-value-date": date.Format("2006-01-02"),
			"phx-value-view": view,
		},
	)
}

func schedulerBookingSR(ctx context.Context, moment string, ev schedulerEventView) string {
	parts := []string{moment}
	if ev.category != "" {
		parts = append(parts, ev.category)
	}
	if ev.conflict {
		parts = append(parts, moja.T(ctx, "Does not fit here"))
	}
	return ", " + strings.Join(parts, ", ")
}

func schedulerWaitingSub(ctx context.Context, ev schedulerEventView) string {
	parts := []string{schedulerLong(ctx, ev.minutes)}
	if ev.note != "" {
		parts = append(parts, ev.note)
	}
	return strings.Join(parts, " · ")
}
