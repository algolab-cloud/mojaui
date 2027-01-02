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

	"github.com/a-h/templ"
	"github.com/algolab-cloud/mojaui/go/moja"
)

// EventCalendarAvatar is one person shown on an event.
type EventCalendarAvatar struct {
	Name string
	Src  string
	Tone string
}

// EventCalendarCategory defines a colour and legend entry.
type EventCalendarCategory struct {
	Value string
	Label string
	Tone  string
}

// EventCalendarLane defines a column in the lanes view (or split days).
type EventCalendarLane struct {
	Value string
	Label string
	Note  string
	// Extra carries caller-defined data for LaneSlot.
	Extra any
}

// EventCalendarEvent is one event or repeating series on an EventCalendar.
type EventCalendarEvent struct {
	Value  string
	Label  string
	Start  time.Time
	End    time.Time
	AllDay bool
	// Zoned marks Start/End as UTC instants that should be converted to TimeZone.
	Zoned    bool
	Category string
	Tone     string
	Note     string
	Icon     string
	Badge    string
	Avatars  []EventCalendarAvatar
	Disabled bool
	Lane     string
	// Repeat defines a repeating series. Leave RepeatDay zero on the series itself.
	Repeat    *moja.RepeatRule[EventCalendarEvent]
	RepeatDay time.Time
	// Extra carries caller-defined data for EventSlot.
	Extra any
}

// EventCalendarTimeZone is one option in the settings time zone picker.
type EventCalendarTimeZone struct {
	Value string
	Label string
}

// EventCalendarSettings holds user-chosen overrides from OnSettings.
type EventCalendarSettings struct {
	Weekends     *bool
	WeekNumbers  *bool
	NowLine      *bool
	MarkDaysOff  *bool
	AddButton    *bool
	Movable      *bool
	Resizable    *bool
	Drawable     *bool
	WeekStartsOn *int
	TimeFormat   string
	FirstHour    *int
	LastHour     *int
	Interval     *int
	SlotMinutes  *int
	Step         *int
	TimeZone     string
}

// EventCalendarProps configures an EventCalendar.
type EventCalendarProps struct {
	ID            string
	Label         string
	Events        []EventCalendarEvent
	Date          time.Time
	View          string
	Views         []string
	HideShortcuts bool
	Now           time.Time
	NowZoned      bool
	Categories    []EventCalendarCategory
	Marker        string
	MaxEvents     int
	WeekStartsOn  *int
	HideWeekends  bool
	WeekNumbers   bool
	HideNowLine   bool
	MarkDaysOff   bool
	// DaysOff lists ISO weekdays (1=Mon..7=Sun). Nil defaults to [6, 7]; empty slice for none.
	DaysOff       []int
	DaysOffDates  []time.Time
	AddButton     bool
	VariableWeeks bool
	TimeFormat    string
	FirstHour     *int
	LastHour      int
	ScrollTo      *int
	HourHeight    int
	Interval      int
	SlotMinutes   int
	Step          int
	DayCount      int
	AgendaDays    int
	Lanes         []EventCalendarLane
	LanesIn       []string
	LaneWidth     int
	TimeZone      string
	TimeZones     []EventCalendarTimeZone
	OnNavigate    moja.JS
	OnSelect      moja.JS
	OnSlotSelect  moja.JS
	OnMove        moja.JS
	OnSettings    moja.JS
	NoMove        bool
	NoResize      bool
	NoDraw        bool
	NoOverlap     bool
	Loading       bool
	Class         string
	Attrs         templ.Attributes

	Actions   templ.Component
	Footer    templ.Component
	EventSlot func(EventCalendarEvent) templ.Component
	LaneSlot  func(EventCalendarLane) templ.Component
}

type eventCalendarTone struct {
	dot   string
	token string
}

var (
	ecViews = []string{"month", "week", "day", "days", "agenda", "lanes"}
	ecTones = map[string]eventCalendarTone{
		"primary":     {dot: "bg-primary", token: "primary"},
		"muted":       {dot: "bg-muted-foreground", token: "muted-foreground"},
		"chart-1":     {dot: "bg-chart-1", token: "chart-1"},
		"chart-2":     {dot: "bg-chart-2", token: "chart-2"},
		"chart-3":     {dot: "bg-chart-3", token: "chart-3"},
		"chart-4":     {dot: "bg-chart-4", token: "chart-4"},
		"chart-5":     {dot: "bg-chart-5", token: "chart-5"},
		"success":     {dot: "bg-success", token: "success"},
		"warning":     {dot: "bg-warning", token: "warning"},
		"info":        {dot: "bg-info", token: "info"},
		"destructive": {dot: "bg-destructive", token: "destructive"},
	}
	ecKeyRe = regexp.MustCompile(`^[A-Za-z0-9_-]*$`)
)

const (
	ecControl  = "h-7 px-2.5 text-[0.8125rem] pointer-coarse:h-9"
	ecSquare   = "size-7 pointer-coarse:size-9"
	ecControls = "**:data-[slot=button]:h-7 **:data-[slot=button]:gap-1.5 **:data-[slot=button]:px-2.5 " +
		"**:data-[slot=button]:text-[0.8125rem] pointer-coarse:**:data-[slot=button]:h-9"
	ecPopup = "fixed inset-auto m-0 max-h-[calc(100dvh-1rem)] max-w-[calc(100vw-1rem)] overflow-y-auto " +
		"rounded-md border bg-popover text-popover-foreground shadow-md open:animate-enter"
	ecBox = "border border-(color:--tone)/20 bg-(color:--tone)/15 transition-colors duration-(--motion-fast) " +
		"hover:bg-(color:--tone)/25 active:bg-(color:--tone)/30 dark:border-(color:--tone)/40 dark:bg-(color:--tone)/25 dark:hover:bg-(color:--tone)/35"
	ecGripBase = "absolute after:absolute after:rounded-full after:bg-(--tone) after:opacity-0 " +
		"after:transition-opacity after:duration-(--motion-fast) group-hover/event:after:opacity-70 " +
		"group-focus-visible/event:after:opacity-70 "
)

// -- Exported host helpers ----------------------------------------------------

// EventCalendarApplySettings applies user-chosen settings onto props.
func EventCalendarApplySettings(p *EventCalendarProps, s EventCalendarSettings) {
	if s.Weekends != nil {
		p.HideWeekends = !*s.Weekends
	}
	if s.WeekNumbers != nil {
		p.WeekNumbers = *s.WeekNumbers
	}
	if s.NowLine != nil {
		p.HideNowLine = !*s.NowLine
	}
	if s.MarkDaysOff != nil {
		p.MarkDaysOff = *s.MarkDaysOff
	}
	if s.AddButton != nil {
		p.AddButton = *s.AddButton
	}
	if s.Movable != nil {
		p.NoMove = !*s.Movable
	}
	if s.Resizable != nil {
		p.NoResize = !*s.Resizable
	}
	if s.Drawable != nil {
		p.NoDraw = !*s.Drawable
	}
	if s.WeekStartsOn != nil {
		v := *s.WeekStartsOn
		p.WeekStartsOn = &v
	}
	if s.TimeFormat != "" {
		p.TimeFormat = s.TimeFormat
	}
	if s.FirstHour != nil {
		v := *s.FirstHour
		p.FirstHour = &v
	}
	if s.LastHour != nil {
		p.LastHour = *s.LastHour
	}
	if s.Interval != nil {
		p.Interval = *s.Interval
	}
	if s.SlotMinutes != nil {
		p.SlotMinutes = *s.SlotMinutes
	}
	if s.Step != nil {
		p.Step = *s.Step
	}
	if s.TimeZone != "" {
		p.TimeZone = s.TimeZone
	}
}

// EventCalendarSettingsUpdate applies an on_settings event to current settings.
func EventCalendarSettingsUpdate(current EventCalendarSettings, params url.Values) EventCalendarSettings {
	if params.Has("reset") {
		return EventCalendarSettings{}
	}
	name := params.Get("setting")
	to := params.Get("to")
	switch name {
	case "weekends":
		if b, ok := ecParseBool(to); ok {
			current.Weekends = &b
		}
	case "week_numbers":
		if b, ok := ecParseBool(to); ok {
			current.WeekNumbers = &b
		}
	case "now_line":
		if b, ok := ecParseBool(to); ok {
			current.NowLine = &b
		}
	case "mark_days_off":
		if b, ok := ecParseBool(to); ok {
			current.MarkDaysOff = &b
		}
	case "add_button":
		if b, ok := ecParseBool(to); ok {
			current.AddButton = &b
		}
	case "movable":
		if b, ok := ecParseBool(to); ok {
			current.Movable = &b
		}
	case "resizable":
		if b, ok := ecParseBool(to); ok {
			current.Resizable = &b
		}
	case "drawable":
		if b, ok := ecParseBool(to); ok {
			current.Drawable = &b
		}
	case "week_starts_on":
		if n, err := strconv.Atoi(to); err == nil && n >= 0 && n <= 6 {
			current.WeekStartsOn = &n
		}
	case "time_format":
		if to == "24" || to == "12" {
			current.TimeFormat = to
		}
	case "first_hour":
		if n, err := strconv.Atoi(to); err == nil && n >= 0 && n <= 23 {
			current.FirstHour = &n
		}
	case "last_hour":
		if n, err := strconv.Atoi(to); err == nil && n >= 1 && n <= 24 {
			current.LastHour = &n
		}
	case "interval":
		if n, err := strconv.Atoi(to); err == nil && (n == 15 || n == 30 || n == 60) {
			current.Interval = &n
		}
	case "slot_minutes":
		if n, err := strconv.Atoi(to); err == nil && (n == 15 || n == 30 || n == 60) {
			current.SlotMinutes = &n
		}
	case "step":
		if n, err := strconv.Atoi(to); err == nil && (n == 5 || n == 10 || n == 15 || n == 30 || n == 60) {
			current.Step = &n
		}
	case "time_zone":
		if to == "Etc/UTC" {
			current.TimeZone = to
		} else if _, err := time.LoadLocation(to); err == nil && to != "" {
			current.TimeZone = to
		}
	}
	return current
}

func ecParseBool(s string) (bool, bool) {
	if s == "true" {
		return true, true
	}
	if s == "false" {
		return false, true
	}
	return false, false
}

// EventCalendarPeriod returns the first and last day shown for view and date.
func EventCalendarPeriod(view string, date time.Time, weekStartsOn, dayCount int, hideWeekends bool, agendaDays int) (time.Time, time.Time) {
	d := ecDateOnly(date)
	if dayCount <= 0 {
		dayCount = 5
	}
	if agendaDays <= 0 {
		agendaDays = 30
	}
	switch view {
	case "month":
		first := ecWeekStart(time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, time.UTC), weekStartsOn)
		return first, first.AddDate(0, 0, 41)
	case "week":
		first := ecWeekStart(d, weekStartsOn)
		return first, first.AddDate(0, 0, 6)
	case "days":
		days := ecSomeDays(d, dayCount, !hideWeekends)
		return days[0], days[len(days)-1]
	case "day", "lanes":
		return d, d
	case "agenda":
		return d, d.AddDate(0, 0, agendaDays-1)
	default:
		first := ecWeekStart(time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, time.UTC), weekStartsOn)
		return first, first.AddDate(0, 0, 41)
	}
}

// EventCalendarMove updates the moved event (or repeating occurrence/series) in events.
func EventCalendarMove(events []EventCalendarEvent, params url.Values, repeatAll bool) []EventCalendarEvent {
	item := params.Get("item")
	startStr := params.Get("start")
	endStr := params.Get("end")
	if item == "" || startStr == "" || endStr == "" {
		return events
	}
	whole := params.Get("all_day") == "true"
	start, ok1 := ecParseTimeParam(startStr, whole)
	finish, ok2 := ecParseTimeParam(endStr, whole)
	if !ok1 || !ok2 {
		return events
	}
	var repDay time.Time
	if rd := params.Get("repeat_day"); rd != "" {
		d, err := time.Parse("2006-01-02", rd)
		if err != nil {
			return events
		}
		repDay = d
	}
	zoneName := params.Get("time_zone")
	var zoneLoc *time.Location
	if !whole && zoneName != "" {
		loc, err := time.LoadLocation(zoneName)
		if err != nil {
			return events
		}
		zoneLoc = loc
	}
	hasLane := params.Has("lane")
	laneVal := params.Get("lane")

	out := slices.Clone(events)
	for i, ev := range out {
		if ev.Value != item {
			continue
		}
		if !ev.RepeatDay.IsZero() && !ev.RepeatDay.Equal(repDay) {
			continue
		}
		keptStart := ecKeptTime(start, ev, zoneLoc, whole)
		keptEnd := ecKeptTime(finish, ev, zoneLoc, whole)
		if repDay.IsZero() || ev.Repeat == nil || !ev.RepeatDay.IsZero() {
			ev.Start = keptStart
			ev.End = keptEnd
			ev.AllDay = whole
			if hasLane {
				ev.Lane = laneVal
			}
			out[i] = ev
			continue
		}
		re := moja.RepeatEvent[EventCalendarEvent]{
			Start:  ev.Start,
			End:    ev.End,
			Repeat: ev.Repeat,
			Data:   ev,
		}
		if repeatAll {
			shifted, err := moja.RepeatShift(re, repDay, keptStart, keptEnd)
			if err == nil {
				ev.Start = shifted.Start
				ev.End = shifted.End
				ev.Repeat = shifted.Repeat
				ev.AllDay = whole
				if hasLane {
					ev.Lane = laneVal
				}
				out[i] = ev
			}
		} else {
			ch := moja.RepeatChange[EventCalendarEvent]{
				Start: keptStart,
				End:   keptEnd,
				Apply: func(d EventCalendarEvent) EventCalendarEvent {
					d.AllDay = whole
					if hasLane {
						d.Lane = laneVal
					}
					return d
				},
			}
			changed, err := moja.RepeatChangeDay(re, repDay, ch)
			if err == nil {
				ev.Repeat = changed.Repeat
				out[i] = ev
			}
		}
	}
	return out
}

func ecParseTimeParam(s string, whole bool) (time.Time, bool) {
	if whole {
		t, err := time.Parse("2006-01-02", s)
		return t, err == nil
	}
	t, err := time.Parse("2006-01-02T15:04:05", s)
	if err != nil {
		t, err = time.Parse("2006-01-02 15:04:05", s)
	}
	return t, err == nil
}

func ecKeptTime(at time.Time, ev EventCalendarEvent, zoneLoc *time.Location, whole bool) time.Time {
	if whole || zoneLoc == nil {
		return at
	}
	if ev.Zoned || (ev.Start.Location() != time.UTC && ev.Start.Location() != nil) {
		inZ := moja.InZone(at, zoneLoc)
		return inZ.In(ev.Start.Location())
	}
	if ev.AllDay {
		return moja.InZone(at, zoneLoc)
	}
	if ev.Repeat != nil && ev.Repeat.Location != nil {
		inRule := moja.InZone(at, zoneLoc).In(ev.Repeat.Location)
		return time.Date(inRule.Year(), inRule.Month(), inRule.Day(), inRule.Hour(), inRule.Minute(), inRule.Second(), 0, time.UTC)
	}
	return at
}

// -- Internal view models -----------------------------------------------------

type ecAvatarView struct {
	name     string
	src      string
	token    string
	initials string
}

type ecLaneView struct {
	value  string
	key    string
	label  string
	note   string
	hasSrc bool
	source EventCalendarLane
}

type ecEventView struct {
	source    EventCalendarEvent
	value     string
	key       string
	repeatDay string
	repeats   bool
	hasLane   bool
	lane      string
	laneName  string
	label     string
	note      string
	icon      string
	badge     string
	avatars   []ecAvatarView
	disabled  bool
	category  string
	tone      eventCalendarTone
	whole     bool
	start     time.Time
	finish    time.Time
	first     time.Time
	last      time.Time
	bar       bool
	long      bool
}

type ecUI struct {
	id        string
	format    string
	marker    string
	onSelect  moja.JS
	moves     bool
	stretches bool
}

type ecSpot struct {
	event  ecEventView
	lane   int
	column int
	span   int
	first  bool
	last   bool
}

type ecWeekView struct {
	days  []time.Time
	spots []ecSpot
}

type ecColumnView struct {
	index   int
	day     time.Time
	hasLane bool
	lane    ecLaneView
	first   bool
	only    bool
	key     string
}

type ecBlockView struct {
	event  ecEventView
	top    float64
	height float64
	start  float64
	width  float64
	onTop  bool
	short  bool
	lines  int
	first  bool
	last   bool
}

type ecLegendItem struct {
	label string
	dot   string
}

type ecCalendar struct {
	p           EventCalendarProps
	now         time.Time
	today       time.Time
	date        time.Time
	starts      int
	lanes       []ecLaneView
	zoneName    string
	zoneLoc     *time.Location
	firstHour   int
	lastHour    int
	views       []string
	daysOff     []int
	daysOffDate map[time.Time]bool
	list        []ecEventView
	legend      []ecLegendItem
	pushGo      string
	pushMove    string
	pushSlot    string
	textJSON    string
	ui          ecUI
	title       string
	previous    time.Time
	next        time.Time
	viewBtnCls  string
	setBtnCls   string
}

func ecBuild(ctx context.Context, p EventCalendarProps) (ecCalendar, error) {
	var zoneLoc *time.Location
	if p.TimeZone != "" {
		loc, err := time.LoadLocation(p.TimeZone)
		if err != nil {
			return ecCalendar{}, fmt.Errorf("EventCalendar %q: unknown time zone %q", p.ID, p.TimeZone)
		}
		zoneLoc = loc
	}

	var now time.Time
	if !p.Now.IsZero() {
		now = ecToNaive(p.Now, p.NowZoned, zoneLoc)
	} else {
		n := moja.Now(ctx)
		if zoneLoc != nil {
			n = n.In(zoneLoc)
		}
		now = ecWall(n)
	}
	today := ecDateOnly(now)

	date := today
	if !p.Date.IsZero() {
		if zoneLoc != nil && (p.Date.Location() != time.UTC && p.Date.Location() != nil) {
			date = ecDateOnly(p.Date.In(zoneLoc))
		} else {
			date = ecDateOnly(p.Date)
		}
	}

	starts := 1
	if p.WeekStartsOn != nil {
		starts = *p.WeekStartsOn
	} else if strings.HasPrefix(moja.Locale(ctx), "en") {
		starts = 0
	}

	lanes := make([]ecLaneView, len(p.Lanes))
	laneMap := make(map[string]ecLaneView, len(p.Lanes))
	for i, l := range p.Lanes {
		lv := ecLaneView{
			value:  l.Value,
			key:    ecKey(l.Value),
			label:  l.Label,
			note:   l.Note,
			hasSrc: true,
			source: l,
		}
		lanes[i] = lv
		laneMap[l.Value] = lv
	}

	catMap := make(map[string]EventCalendarCategory, len(p.Categories))
	legend := make([]ecLegendItem, len(p.Categories))
	for i, c := range p.Categories {
		catMap[c.Value] = c
		t, ok := ecTones[or(c.Tone, "primary")]
		if !ok {
			return ecCalendar{}, fmt.Errorf("EventCalendar %q: unknown tone %q", p.ID, c.Tone)
		}
		legend[i] = ecLegendItem{label: c.Label, dot: t.dot}
	}

	firstHour := 0
	if p.FirstHour != nil {
		firstHour = max(0, min(23, *p.FirstHour))
	}
	lastHour := p.LastHour
	if lastHour <= 0 {
		lastHour = 24
	}
	lastHour = max(firstHour+1, min(24, lastHour))

	views := p.Views
	if views == nil {
		if len(lanes) == 0 {
			views = []string{"month", "week", "day", "days", "agenda"}
		} else {
			views = ecViews
		}
	}

	var daysOff []int
	daysOffDate := map[time.Time]bool{}
	if p.MarkDaysOff {
		daysOff = p.DaysOff
		for _, d := range p.DaysOffDates {
			daysOffDate[ecDateOnly(d)] = true
		}
	}

	expanded, err := ecExpandSeries(p, date, starts)
	if err != nil {
		return ecCalendar{}, err
	}

	list := make([]ecEventView, 0, len(expanded))
	for _, ev := range expanded {
		v, err := ecMakeEvent(ctx, ev, zoneLoc, catMap, laneMap, len(lanes) > 0)
		if err != nil {
			return ecCalendar{}, err
		}
		list = append(list, v)
	}
	slices.SortStableFunc(list, ecCompareEvent)

	pushSlot := ""
	if !p.NoDraw && !p.OnSlotSelect.IsZero() {
		pushSlot = p.OnSlotSelect.String()
	}

	ui := ecUI{
		id:        p.ID,
		format:    p.TimeFormat,
		marker:    p.Marker,
		onSelect:  p.OnSelect,
		moves:     !p.OnMove.IsZero() && !p.NoMove,
		stretches: !p.OnMove.IsZero() && !p.NoResize,
	}

	viewBtnBase, _ := ButtonClasses("ghost", "sm")
	setBtnBase, _ := ButtonClasses("outline", "sm")

	cal := ecCalendar{
		p:           p,
		now:         now,
		today:       today,
		date:        date,
		starts:      starts,
		lanes:       lanes,
		zoneName:    p.TimeZone,
		zoneLoc:     zoneLoc,
		firstHour:   firstHour,
		lastHour:    lastHour,
		views:       views,
		daysOff:     daysOff,
		daysOffDate: daysOffDate,
		list:        list,
		legend:      legend,
		pushGo:      p.OnNavigate.String(),
		pushMove:    p.OnMove.String(),
		pushSlot:    pushSlot,
		textJSON:    ecAnnouncementsJSON(ctx),
		ui:          ui,
		viewBtnCls:  moja.CN(viewBtnBase, ecControl, "gap-1"),
		setBtnCls:   moja.CN(setBtnBase, ecControl),
	}
	cal.title = ecTitle(ctx, cal)
	cal.previous = ecStep(cal, -1)
	cal.next = ecStep(cal, 1)
	return cal, nil
}

func ecExpandSeries(p EventCalendarProps, date time.Time, starts int) ([]EventCalendarEvent, error) {
	hasSeries := false
	for _, ev := range p.Events {
		if ev.Repeat != nil && ev.RepeatDay.IsZero() {
			hasSeries = true
			break
		}
	}
	if !hasSeries {
		return p.Events, nil
	}
	from, to := EventCalendarPeriod(p.View, date, starts, p.DayCount, p.HideWeekends, p.AgendaDays)
	wrapped := make([]moja.RepeatEvent[EventCalendarEvent], len(p.Events))
	for i, ev := range p.Events {
		wrapped[i] = moja.RepeatEvent[EventCalendarEvent]{
			Start:     ev.Start,
			End:       ev.End,
			Repeat:    ev.Repeat,
			RepeatDay: ev.RepeatDay,
			Data:      ev,
		}
	}
	expanded, err := moja.RepeatExpand(wrapped, from.AddDate(0, 0, -2), to.AddDate(0, 0, 2))
	if err != nil {
		return nil, err
	}
	out := make([]EventCalendarEvent, len(expanded))
	for i, re := range expanded {
		ev := re.Data
		ev.Start = re.Start
		ev.End = re.End
		ev.RepeatDay = re.RepeatDay
		out[i] = ev
	}
	return out, nil
}

func ecMakeEvent(
	ctx context.Context,
	src EventCalendarEvent,
	zoneLoc *time.Location,
	cats map[string]EventCalendarCategory,
	lanes map[string]ecLaneView,
	hasLanes bool,
) (ecEventView, error) {
	if src.Start.IsZero() {
		return ecEventView{}, fmt.Errorf("EventCalendar: event %q has no Start", src.Value)
	}
	cat, hasCat := cats[src.Category]
	toneName := src.Tone
	if toneName == "" && hasCat {
		toneName = cat.Tone
	}
	tone, ok := ecTones[or(toneName, "primary")]
	if !ok {
		return ecEventView{}, fmt.Errorf("EventCalendar: unknown tone %q", toneName)
	}
	start := ecToNaive(src.Start, src.Zoned, zoneLoc)
	if src.AllDay {
		start = ecDateOnly(start)
	}
	var finish time.Time
	if src.End.IsZero() {
		if src.AllDay {
			finish = start
		} else {
			finish = start.Add(time.Hour)
		}
	} else {
		finish = ecToNaive(src.End, src.Zoned, zoneLoc)
		if src.AllDay {
			finish = ecDateOnly(finish)
		}
	}
	if finish.Before(start) {
		finish = start
	}
	first := ecDateOnly(start)
	var last time.Time
	if src.AllDay || finish.Equal(start) {
		last = ecDateOnly(finish)
	} else {
		last = ecDateOnly(finish.Add(-time.Second))
	}

	var avatars []ecAvatarView
	for _, a := range src.Avatars {
		tok := tone.token
		if a.Tone != "" {
			at, ok := ecTones[a.Tone]
			if !ok {
				return ecEventView{}, fmt.Errorf("EventCalendar: unknown tone %q", a.Tone)
			}
			tok = at.token
		}
		avatars = append(avatars, ecAvatarView{
			name:     a.Name,
			src:      a.Src,
			token:    tok,
			initials: ecInitials(a.Name),
		})
	}

	repDay := ""
	key := ecKey(src.Value)
	if !src.RepeatDay.IsZero() {
		repDay = src.RepeatDay.Format("2006-01-02")
		key = key + "-" + repDay
	}

	laneVal, laneName := "", ""
	if hasLanes {
		if lv, ok := lanes[src.Lane]; ok {
			laneVal = lv.value
			laneName = lv.label
		} else {
			laneName = moja.T(ctx, "Not assigned")
		}
	}

	catLabel := ""
	if hasCat {
		catLabel = cat.Label
	}

	return ecEventView{
		source:    src,
		value:     src.Value,
		key:       key,
		repeatDay: repDay,
		repeats:   !src.RepeatDay.IsZero(),
		hasLane:   hasLanes,
		lane:      laneVal,
		laneName:  laneName,
		label:     src.Label,
		note:      src.Note,
		icon:      src.Icon,
		badge:     src.Badge,
		avatars:   avatars,
		disabled:  src.Disabled,
		category:  catLabel,
		tone:      tone,
		whole:     src.AllDay,
		start:     start,
		finish:    finish,
		first:     first,
		last:      last,
		bar:       src.AllDay || !first.Equal(last),
		long:      src.AllDay || finish.Sub(start) >= 24*time.Hour,
	}, nil
}

func ecCompareEvent(a, b ecEventView) int {
	if !a.first.Equal(b.first) {
		if a.first.Before(b.first) {
			return -1
		}
		return 1
	}
	ab, bb := 1, 1
	if a.bar {
		ab = 0
	}
	if b.bar {
		bb = 0
	}
	if ab != bb {
		return ab - bb
	}
	da := ecDaysDiff(a.first, a.last)
	db := ecDaysDiff(b.first, b.last)
	if da != db {
		return da - db
	}
	sa, sb := ecISO(a.start, false), ecISO(b.start, false)
	if sa != sb {
		return strings.Compare(sa, sb)
	}
	return strings.Compare(a.label, b.label)
}

// -- Month layout -------------------------------------------------------------

func ecWeeks(date time.Time, starts int, weekends, fixed bool) [][]time.Time {
	first := ecWeekStart(time.Date(date.Year(), date.Month(), 1, 0, 0, 0, 0, time.UTC), starts)
	last := time.Date(date.Year(), date.Month()+1, 0, 0, 0, 0, 0, time.UTC)
	count := 6
	if !fixed {
		count = ecDaysDiff(last, first)/7 + 1
	}
	out := make([][]time.Time, count)
	for w := range count {
		out[w] = ecWeek(first.AddDate(0, 0, w*7), starts, weekends)
	}
	return out
}

func ecWeek(date time.Time, starts int, weekends bool) []time.Time {
	first := ecWeekStart(date, starts)
	out := make([]time.Time, 0, 7)
	for i := range 7 {
		d := first.AddDate(0, 0, i)
		if weekends || ecISOWeekday(d) < 6 {
			out = append(out, d)
		}
	}
	return out
}

func ecLanes(events []ecEventView, days []time.Time) []ecSpot {
	type cell struct{ lane, col int }
	taken := map[cell]bool{}
	var spots []ecSpot
	for _, ev := range events {
		var cols []int
		for i, d := range days {
			if ecOnDay(ev, d) {
				cols = append(cols, i)
			}
		}
		if len(cols) == 0 {
			continue
		}
		lane := 0
		for {
			free := true
			for _, col := range cols {
				if taken[cell{lane, col}] {
					free = false
					break
				}
			}
			if free {
				break
			}
			lane++
		}
		for _, col := range cols {
			taken[cell{lane, col}] = true
		}
		spots = append(spots, ecSpot{
			event:  ev,
			lane:   lane,
			column: cols[0],
			span:   len(cols),
			first:  days[cols[0]].Equal(ev.first),
			last:   days[cols[len(cols)-1]].Equal(ev.last),
		})
	}
	return spots
}

func ecPart(ev ecEventView, weekFirst time.Time) int {
	return (max(ecDaysDiff(weekFirst, ev.first), 0) + 6) / 7
}

func ecHiddenCount(spots []ecSpot, col, maxLines int) int {
	n := 0
	for _, s := range spots {
		if s.lane >= maxLines && col >= s.column && col <= s.column+s.span-1 {
			n++
		}
	}
	return n
}

func ecHasSpotInCol(spots []ecSpot, col int) bool {
	for _, s := range spots {
		if s.column == col {
			return true
		}
	}
	return false
}

func ecDayEvents(list []ecEventView, day time.Time) []ecEventView {
	var out []ecEventView
	for _, ev := range list {
		if ecOnDay(ev, day) {
			out = append(out, ev)
		}
	}
	return out
}

// -- Hours layout -------------------------------------------------------------

func ecShownDays(c ecCalendar) []time.Time {
	switch c.p.View {
	case "week":
		return ecWeek(c.date, c.starts, !c.p.HideWeekends)
	case "days":
		return ecSomeDays(c.date, c.p.DayCount, !c.p.HideWeekends)
	default:
		return []time.Time{c.date}
	}
}

func ecSomeDays(date time.Time, count int, weekends bool) []time.Time {
	n := max(count, 1)
	out := make([]time.Time, 0, n)
	for d := date; len(out) < n; d = d.AddDate(0, 0, 1) {
		if weekends || ecISOWeekday(d) < 6 {
			out = append(out, d)
		}
	}
	return out
}

func ecShownLanes(ctx context.Context, lanes []ecLaneView, events []ecEventView, days []time.Time) []ecLaneView {
	if len(lanes) == 0 {
		return nil
	}
	hasEmpty := false
	for _, l := range lanes {
		if l.value == "" {
			hasEmpty = true
			break
		}
	}
	if !hasEmpty {
		needUnassigned := false
		for _, ev := range events {
			if ev.lane == "" {
				for _, d := range days {
					if ecOnDay(ev, d) {
						needUnassigned = true
						break
					}
				}
			}
			if needUnassigned {
				break
			}
		}
		if needUnassigned {
			return append(slices.Clone(lanes), ecLaneView{
				value: "",
				key:   "",
				label: moja.T(ctx, "Not assigned"),
			})
		}
	}
	return lanes
}

func ecDayColumns(days []time.Time, lanes []ecLaneView) []ecColumnView {
	var cols []ecColumnView
	idx := 0
	for _, d := range days {
		if len(lanes) == 0 {
			cols = append(cols, ecColumnView{
				index: idx,
				day:   d,
				first: true,
				only:  len(days) == 1,
				key:   d.Format("2006-01-02"),
			})
			idx++
			continue
		}
		for li, l := range lanes {
			cols = append(cols, ecColumnView{
				index:   idx,
				day:     d,
				hasLane: true,
				lane:    l,
				first:   li == 0,
				only:    len(days) == 1,
				key:     d.Format("2006-01-02") + "-" + l.key,
			})
			idx++
		}
	}
	return cols
}

func ecInLane(events []ecEventView, col ecColumnView) []ecEventView {
	if !col.hasLane {
		return events
	}
	var out []ecEventView
	for _, ev := range events {
		if ev.lane == col.lane.value {
			out = append(out, ev)
		}
	}
	return out
}

func ecColumnLine(col ecColumnView) string {
	if col.index == 0 {
		return ""
	}
	if col.only || col.first {
		return "border-s"
	}
	return "border-s border-border/60"
}

func ecColumnName(ctx context.Context, col ecColumnView) string {
	if !col.hasLane {
		return ecLongDay(ctx, col.day)
	}
	return col.lane.label + ", " + ecLongDay(ctx, col.day)
}

type ecRawBlock struct {
	event  ecEventView
	begin  int
	finish int
}

type ecPlacedBlock struct {
	event  ecEventView
	begin  int
	finish int
	col    int
}

func ecBlocks(events []ecEventView, day time.Time, from, until, hour int) []ecBlockView {
	least := min(30, int(math.Ceil(24.0*60.0/float64(hour))))
	var items []ecRawBlock
	for _, ev := range events {
		if !ecOnDay(ev, day) {
			continue
		}
		begin := 0
		if ev.first.Equal(day) {
			begin = ecMinutes(ev.start)
		}
		finish := 1440
		if ev.last.Equal(day) {
			finish = ecMinutesUntil(ev.finish, day)
		}
		b := max(begin, from)
		f := min(max(finish, begin+least), until)
		if f > b {
			items = append(items, ecRawBlock{event: ev, begin: b, finish: f})
		}
	}
	slices.SortStableFunc(items, func(a, b ecRawBlock) int {
		if a.begin != b.begin {
			return a.begin - b.begin
		}
		return b.finish - a.finish
	})

	var groups [][]ecRawBlock
	var cur []ecRawBlock
	curEnd := 0
	for _, it := range items {
		if len(cur) > 0 && it.begin >= curEnd {
			groups = append(groups, cur)
			cur = []ecRawBlock{it}
			curEnd = it.finish
		} else {
			cur = append(cur, it)
			if it.finish > curEnd {
				curEnd = it.finish
			}
		}
	}
	if len(cur) > 0 {
		groups = append(groups, cur)
	}

	var out []ecBlockView
	for _, g := range groups {
		for _, blk := range ecBeside(g, from, until, hour) {
			blk.first = blk.event.first.Equal(day)
			blk.last = blk.event.last.Equal(day)
			out = append(out, blk)
		}
	}
	return out
}

func ecBeside(group []ecRawBlock, from, until, hour int) []ecBlockView {
	if len(group) == 0 {
		return nil
	}
	var placed []ecPlacedBlock
	var ends []int
	for _, it := range group {
		col := -1
		for i, e := range ends {
			if e <= it.begin {
				col = i
				break
			}
		}
		if col == -1 {
			col = len(ends)
			ends = append(ends, it.finish)
		} else {
			ends[col] = it.finish
		}
		placed = append(placed, ecPlacedBlock{event: it.event, begin: it.begin, finish: it.finish, col: col})
	}
	count := len(ends)
	line := int(math.Ceil(21.0 * 60.0 / float64(hour)))

	afterIt := func(one ecPlacedBlock) []ecPlacedBlock {
		var res []ecPlacedBlock
		for _, other := range placed {
			if other.col > one.col && other.begin < one.finish && other.finish > one.begin {
				res = append(res, other)
			}
		}
		return res
	}

	stacked := count > 1
	if stacked {
		for _, one := range placed {
			for _, other := range afterIt(one) {
				diff := other.begin - one.begin
				if diff < 0 {
					diff = -diff
				}
				if diff < line {
					stacked = false
					break
				}
			}
			if !stacked {
				break
			}
		}
	}

	step := 100.0 / float64(count)
	if stacked {
		step = min(100.0/3.0, 50.0/float64(count-1))
	}

	out := make([]ecBlockView, len(placed))
	for i, one := range placed {
		others := afterIt(one)
		minOver := one.finish
		next := 100.0 / step
		for _, other := range others {
			if stacked && other.begin > one.begin && other.begin < minOver {
				minOver = other.begin
			}
			if !stacked || other.begin < one.begin {
				if float64(other.col) < next {
					next = float64(other.col)
				}
			}
		}
		seen := float64(minOver-one.begin) * float64(hour) / 60.0
		durPx := float64(one.finish-one.begin) * float64(hour) / 60.0
		out[i] = ecBlockView{
			event:  one.event,
			top:    ecShare(one.begin-from, until-from),
			height: ecShare(one.finish-one.begin, until-from),
			start:  roundTo(float64(one.col)*step, 4),
			width:  roundTo((next-float64(one.col))*step, 4),
			onTop:  stacked && one.col > 0,
			short:  durPx < 40,
			lines:  max(1, int(math.Floor((seen-5)/18))),
		}
	}
	return out
}

func ecFirstFree(slots []int, blocks map[int][]ecBlockView, cols []ecColumnView, date time.Time, scrollTo, slotMins, from, until int) int {
	begin := max(from, scrollTo*60)
	var taken []ecBlockView
	for _, c := range cols {
		if c.day.Equal(date) && c.first {
			taken = blocks[c.index]
			break
		}
	}
	for _, minute := range slots {
		if minute < begin {
			continue
		}
		top := ecShare(minute-from, until-from)
		bottom := ecShare(minute+slotMins-from, until-from)
		hit := false
		for _, b := range taken {
			if b.top < bottom-0.01 && b.top+b.height > top+0.01 {
				hit = true
				break
			}
		}
		if !hit {
			return minute
		}
	}
	return begin
}

func ecPlaceholderStyle(index, begin, all int) string {
	table := [5][2]int{{60, 90}, {210, 60}, {30, 120}, {150, 90}, {270, 60}}
	pair := table[index%5]
	return fmt.Sprintf("top: %s%%; height: %s%%", precise(ecShare(max(begin, 0)+pair[0], all)), precise(ecShare(pair[1], all)))
}

func ecTextLines(b ecBlockView) string {
	lines := b.lines
	if len(b.event.avatars) > 0 {
		lines = max(1, lines-1)
	}
	rest := 1
	if b.event.note != "" && lines > 2 {
		rest = 2
	}
	return fmt.Sprintf("--lines: %d; --title: %d", lines, max(1, lines-rest))
}

func ecWideTitle(format string) string {
	if format == "12" {
		return "@min-[8.5rem]:line-clamp-(--title)"
	}
	return "@min-[5.5rem]:line-clamp-(--title)"
}

func ecWideTime(format string) string {
	if format == "12" {
		return "@min-[8.5rem]:block"
	}
	return "@min-[5.5rem]:block"
}

func ecSigned(ev ecEventView) bool {
	return len(ev.avatars) > 0 || ev.icon != "" || ev.badge != ""
}

func ecGrip(stretch, edge string) string {
	switch stretch + ":" + edge {
	case "side:start":
		return ecGripBase + "inset-y-0 start-0 w-2 cursor-ew-resize after:inset-y-1.5 after:start-0.5 after:w-0.5"
	case "side:end":
		return ecGripBase + "inset-y-0 end-0 w-2 cursor-ew-resize after:inset-y-1.5 after:end-0.5 after:w-0.5"
	case "height:start":
		return ecGripBase + "inset-x-0 top-0 h-1.5 cursor-ns-resize after:inset-x-0 after:top-0.5 after:mx-auto after:h-0.5 after:w-5 pointer-coarse:h-2.5"
	default:
		return ecGripBase + "inset-x-0 bottom-0 h-1.5 cursor-ns-resize after:inset-x-0 after:bottom-0.5 after:mx-auto after:h-0.5 after:w-5 pointer-coarse:h-2.5"
	}
}

// -- Dates, time and formatting -----------------------------------------------

func ecDateOnly(t time.Time) time.Time {
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC)
}

func ecWall(t time.Time) time.Time {
	return time.Date(t.Year(), t.Month(), t.Day(), t.Hour(), t.Minute(), t.Second(), 0, time.UTC)
}

func ecToNaive(t time.Time, zoned bool, zoneLoc *time.Location) time.Time {
	if zoneLoc != nil && (zoned || (t.Location() != time.UTC && t.Location() != nil)) {
		t = t.In(zoneLoc)
	}
	return ecWall(t)
}

func ecDaysDiff(a, b time.Time) int {
	return int(ecDateOnly(a).Sub(ecDateOnly(b)) / (24 * time.Hour))
}

func ecISOWeekday(d time.Time) int {
	if w := d.Weekday(); w == time.Sunday {
		return 7
	} else {
		return int(w)
	}
}

func ecWeekStart(d time.Time, starts int) time.Time {
	dow := ecISOWeekday(d)
	mod := ((dow-starts)%7 + 7) % 7
	return d.AddDate(0, 0, -mod)
}

func ecISOWeek(days []time.Time) int {
	if len(days) == 0 {
		return 1
	}
	first := days[0]
	offset := ((4-ecISOWeekday(first))%7 + 7) % 7
	thu := first.AddDate(0, 0, offset)
	_, week := thu.ISOWeek()
	return week
}

func ecOnDay(ev ecEventView, day time.Time) bool {
	return !ev.first.After(day) && !ev.last.Before(day)
}

func ecOff(c ecCalendar, day time.Time) bool {
	if c.daysOffDate[day] {
		return true
	}
	return slices.Contains(c.daysOff, ecISOWeekday(day))
}

func ecStep(c ecCalendar, by int) time.Time {
	switch c.p.View {
	case "month":
		return time.Date(c.date.Year(), c.date.Month()+time.Month(by), 1, 0, 0, 0, 0, time.UTC)
	case "week":
		return c.date.AddDate(0, 0, 7*by)
	case "agenda":
		return c.date.AddDate(0, 0, c.p.AgendaDays*by)
	case "days":
		d := c.date
		for range max(c.p.DayCount, 1) {
			d = ecNextDay(d, by, !c.p.HideWeekends)
		}
		return d
	default:
		return ecNextDay(c.date, by, !c.p.HideWeekends)
	}
}

func ecNextDay(d time.Time, by int, weekends bool) time.Time {
	for {
		d = d.AddDate(0, 0, by)
		if weekends || ecISOWeekday(d) < 6 {
			return d
		}
	}
}

func ecKey(v string) string {
	if ecKeyRe.MatchString(v) {
		return v
	}
	return base64.RawURLEncoding.EncodeToString([]byte(v))
}

func ecInitials(name string) string {
	fields := strings.Fields(name)
	if len(fields) > 2 {
		fields = fields[:2]
	}
	var b strings.Builder
	for _, f := range fields {
		for _, r := range f {
			b.WriteRune(r)
			break
		}
	}
	return strings.ToUpper(b.String())
}

func ecMinutes(t time.Time) int { return t.Hour()*60 + t.Minute() }

func ecMinutesUntil(t time.Time, day time.Time) int {
	if ecDateOnly(t).Equal(day) {
		return ecMinutes(t)
	}
	return 1440
}

func ecAt(day time.Time, minute int) time.Time {
	return day.Add(time.Duration(minute) * time.Minute)
}

func ecShare(part, whole int) float64 {
	if whole == 0 {
		return 0
	}
	return roundTo(float64(part)*100/float64(whole), 4)
}

func ecISO(t time.Time, whole bool) string {
	if whole {
		return t.Format("2006-01-02")
	}
	return t.Format("2006-01-02T15:04:05")
}

func ecZoneAbbr(loc *time.Location, date time.Time) string {
	t := time.Date(date.Year(), date.Month(), date.Day(), 12, 0, 0, 0, loc)
	abbr, _ := t.Zone()
	return abbr
}

// -- Names and words ----------------------------------------------------------

func ecTitle(ctx context.Context, c ecCalendar) string {
	switch c.p.View {
	case "month":
		return moja.T(ctx, "%{month} %{year}", "month", ecMonthName(ctx, c.date.Month()), "year", c.date.Year())
	case "week", "days":
		days := ecShownDays(c)
		return ecBetween(ctx, days[0], days[len(days)-1])
	case "agenda":
		return ecBetween(ctx, c.date, c.date.AddDate(0, 0, c.p.AgendaDays-1))
	default:
		return moja.T(ctx, "%{weekday} %{day} %{month} %{year}",
			"weekday", ecDayName(ctx, ecISOWeekday(c.date)),
			"day", c.date.Day(),
			"month", ecMonthName(ctx, c.date.Month()),
			"year", c.date.Year(),
		)
	}
}

func ecBetween(ctx context.Context, from, to time.Time) string {
	f := ecFullDate(ctx, from)
	if from.Year() == to.Year() {
		f = ecShortDate(ctx, from)
	}
	return moja.T(ctx, "%{from} to %{to}", "from", f, "to", ecFullDate(ctx, to))
}

func ecShortDate(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{day} %{month}", "day", d.Day(), "month", ecShortMonth(ctx, d.Month()))
}

func ecFullDate(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{day} %{month} %{year}", "day", d.Day(), "month", ecShortMonth(ctx, d.Month()), "year", d.Year())
}

func ecWholeDate(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{day} %{month} %{year}", "day", d.Day(), "month", ecMonthName(ctx, d.Month()), "year", d.Year())
}

func ecDayHeading(ctx context.Context, d time.Time) string {
	return ecShortDayName(ctx, ecISOWeekday(d)) + " " + strconv.Itoa(d.Day())
}

func ecLongDay(ctx context.Context, d time.Time) string {
	return moja.T(ctx, "%{weekday} %{day} %{month}",
		"weekday", ecDayName(ctx, ecISOWeekday(d)),
		"day", d.Day(),
		"month", ecMonthName(ctx, d.Month()),
	)
}

func ecDayNumberName(ctx context.Context, day time.Time, count int) string {
	base := ecLongDay(ctx, day)
	if count > 0 {
		return base + ", " + moja.TN(ctx, "1 event", "%{count} events", count, "count", count)
	}
	return base
}

func ecMoreWords(ctx context.Context, ev ecEventView, format string) string {
	parts := []string{ecMoment(ctx, ev, format)}
	if ev.laneName != "" {
		parts = append(parts, ev.laneName)
	}
	if ev.category != "" {
		parts = append(parts, ev.category)
	}
	if len(ev.avatars) > 0 {
		names := make([]string, len(ev.avatars))
		for i, a := range ev.avatars {
			names[i] = a.name
		}
		parts = append(parts, moja.T(ctx, "With %{names}", "names", strings.Join(names, ", ")))
	}
	if ev.repeats {
		parts = append(parts, moja.T(ctx, "Repeats"))
	}
	return strings.Join(parts, ", ")
}

func ecPlace(ctx context.Context, ev ecEventView, format string) string {
	if ev.laneName == "" {
		return ecMoment(ctx, ev, format)
	}
	return ev.laneName + ", " + ecMoment(ctx, ev, format)
}

func ecMoment(ctx context.Context, ev ecEventView, format string) string {
	var days string
	if ev.first.Equal(ev.last) {
		days = ecLongDay(ctx, ev.first)
	} else {
		days = ecBetween(ctx, ev.first, ev.last)
	}
	if ev.whole {
		return days
	}
	return days + ", " + ecRangeText(ctx, ev, format)
}

func ecRangeText(ctx context.Context, ev ecEventView, format string) string {
	return ecClock(ctx, ecMinutes(ev.start), format) + " – " + ecClock(ctx, ecMinutes(ev.finish), format)
}

func ecClock(ctx context.Context, minute int, format string) string {
	hour := minute / 60
	rest := minute % 60
	if format == "12" {
		return fmt.Sprintf("%d:%02d %s", ecTwelve(hour), rest, ecHalf(ctx, hour))
	}
	return fmt.Sprintf("%02d:%02d", hour, rest)
}

func ecHourName(ctx context.Context, minute, interval int, format string) string {
	if interval == 60 && format == "12" && minute%60 == 0 {
		h := minute / 60
		return fmt.Sprintf("%d %s", ecTwelve(h), ecHalf(ctx, h))
	}
	return ecClock(ctx, minute, format)
}

func ecTwelve(hour int) int {
	if hour%12 == 0 {
		return 12
	}
	return hour % 12
}

func ecHalf(ctx context.Context, hour int) string {
	if hour%24 < 12 {
		return moja.T(ctx, "AM")
	}
	return moja.T(ctx, "PM")
}

func ecAgendaTime(ctx context.Context, ev ecEventView, day time.Time, format string) string {
	if ev.whole || (!ev.first.Equal(day) && !ev.last.Equal(day)) {
		return moja.T(ctx, "All day")
	}
	if ev.first.Equal(ev.last) {
		return ecRangeText(ctx, ev, format)
	}
	if ev.first.Equal(day) {
		return moja.T(ctx, "From %{time}", "time", ecClock(ctx, ecMinutes(ev.start), format))
	}
	return moja.T(ctx, "Until %{time}", "time", ecClock(ctx, ecMinutes(ev.finish), format))
}

func ecStepNames(ctx context.Context, view string) (string, string) {
	switch view {
	case "month":
		return moja.T(ctx, "Previous month"), moja.T(ctx, "Next month")
	case "week":
		return moja.T(ctx, "Previous week"), moja.T(ctx, "Next week")
	case "day", "lanes":
		return moja.T(ctx, "Previous day"), moja.T(ctx, "Next day")
	default:
		return moja.T(ctx, "Previous"), moja.T(ctx, "Next")
	}
}

func ecViewName(ctx context.Context, view string, dayCount int) string {
	switch view {
	case "month":
		return moja.T(ctx, "Month")
	case "week":
		return moja.T(ctx, "Week")
	case "day":
		return moja.T(ctx, "Day")
	case "agenda":
		return moja.T(ctx, "Agenda")
	case "lanes":
		return moja.T(ctx, "Lanes")
	case "days":
		return moja.TN(ctx, "1 day", "%{count} days", dayCount, "count", dayCount)
	default:
		return view
	}
}

func ecViewKey(view string, dayCount int) string {
	switch view {
	case "month":
		return "M"
	case "week":
		return "W"
	case "day":
		return "D"
	case "agenda":
		return "A"
	case "lanes":
		return "G"
	case "days":
		if dayCount >= 1 && dayCount <= 9 {
			return strconv.Itoa(dayCount)
		}
		return ""
	default:
		return ""
	}
}

func ecLengths(ctx context.Context, mins []int, own int) []SelectOption {
	all := slices.Clone(mins)
	if !slices.Contains(all, own) {
		all = append(all, own)
	}
	slices.Sort(all)
	out := make([]SelectOption, len(all))
	for i, m := range all {
		name := moja.T(ctx, "%{count} minutes", "count", m)
		if m == 60 {
			name = moja.T(ctx, "1 hour")
		}
		out[i] = SelectOption{Label: name, Value: strconv.Itoa(m)}
	}
	return out
}

func ecGoAttrs(nav moja.JS, date time.Time, view string) templ.Attributes {
	return moja.Attrs(
		moja.OnClick(nav),
		templ.Attributes{
			"phx-value-date": date.Format("2006-01-02"),
			"phx-value-view": view,
		},
	)
}

func ecFreeDayAttrs(slot moja.JS, day time.Time) templ.Attributes {
	s := day.Format("2006-01-02")
	return moja.Attrs(
		moja.OnClick(slot),
		templ.Attributes{
			"phx-value-start":   s,
			"phx-value-end":     s,
			"phx-value-all_day": "true",
		},
	)
}

func ecAnnouncementsJSON(ctx context.Context) string {
	b, _ := json.Marshal(map[string]string{
		"moved":     moja.T(ctx, "%{label} moved to %{when}.", "label", "{label}", "when", "{when}"),
		"stretched": moja.T(ctx, "%{label} is now %{when}.", "label", "{label}", "when", "{when}"),
		"refused":   moja.T(ctx, "%{label} was not moved.", "label", "{label}"),
		"taken":     moja.T(ctx, "This time is taken"),
		"more":      moja.T(ctx, "+%{count} more", "count", "{count}"),
		"more_on":   moja.T(ctx, "%{count} more on %{day}", "count", "{count}", "day", "{day}"),
		"am":        moja.T(ctx, "AM"),
		"pm":        moja.T(ctx, "PM"),
		"whole":     moja.T(ctx, "All day"),
	})
	return string(b)
}

func ecDayName(ctx context.Context, iso int) string {
	names := [7]string{
		moja.T(ctx, "Monday"), moja.T(ctx, "Tuesday"), moja.T(ctx, "Wednesday"),
		moja.T(ctx, "Thursday"), moja.T(ctx, "Friday"), moja.T(ctx, "Saturday"), moja.T(ctx, "Sunday"),
	}
	return names[(iso-1+7)%7]
}

func ecShortDayName(ctx context.Context, iso int) string {
	names := [7]string{
		moja.T(ctx, "Mon"), moja.T(ctx, "Tue"), moja.T(ctx, "Wed"),
		moja.T(ctx, "Thu"), moja.T(ctx, "Fri"), moja.T(ctx, "Sat"), moja.T(ctx, "Sun"),
	}
	return names[(iso-1+7)%7]
}

func ecMonthName(ctx context.Context, m time.Month) string {
	names := [12]string{
		moja.T(ctx, "January"), moja.T(ctx, "February"), moja.T(ctx, "March"),
		moja.T(ctx, "April"), moja.T(ctx, "May"), moja.T(ctx, "June"),
		moja.T(ctx, "July"), moja.T(ctx, "August"), moja.T(ctx, "September"),
		moja.T(ctx, "October"), moja.T(ctx, "November"), moja.T(ctx, "December"),
	}
	return names[m-1]
}

func ecShortMonth(ctx context.Context, m time.Month) string {
	names := [12]string{
		moja.T(ctx, "Jan"), moja.T(ctx, "Feb"), moja.T(ctx, "Mar"),
		moja.T(ctx, "Apr"), moja.T(ctx, "May"), moja.T(ctx, "Jun"),
		moja.T(ctx, "Jul"), moja.T(ctx, "Aug"), moja.T(ctx, "Sep"),
		moja.T(ctx, "Oct"), moja.T(ctx, "Nov"), moja.T(ctx, "Dec"),
	}
	return names[m-1]
}
