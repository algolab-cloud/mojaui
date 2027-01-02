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

// GanttTask is one task, summary group, milestone or multi-bar row in a Gantt chart.
type GanttTask struct {
	ID        string
	Label     string
	Start     time.Time
	End       time.Time
	Progress  *int
	Milestone bool
	Tone      string
	Tentative bool
	Locked    bool
	After     []string
	// Planned holds [start, end] as originally planned, drawn when Baseline is true.
	Planned  [2]time.Time
	Children []GanttTask
	Bars     []GanttTask
	// Extra carries caller-defined data for NameSlot, BarSlot, TooltipSlot and Cols.
	Extra any
}

// GanttItem is passed to NameSlot, BarSlot, TooltipSlot and Cols.
type GanttItem struct {
	Task      GanttTask
	Label     string
	Start     time.Time
	End       time.Time
	Progress  *int
	Summary   bool
	Milestone bool
	Notes     []string
}

// GanttCol defines an extra column beside the task names.
type GanttCol struct {
	Label  string
	Width  string
	Class  string
	Render func(GanttItem) templ.Component
}

// GanttProps configures a Gantt chart.
type GanttProps struct {
	ID    string
	Label string
	Tasks []GanttTask
	// Scale: day, week (default), month or quarter.
	Scale string
	// From and To bound the shown timeline. Zero values derive from Tasks.
	From time.Time
	To   time.Time
	// Today is the day of the today line. Zero uses moja.Now(ctx); set HideToday for none.
	Today     time.Time
	HideToday bool
	// ScrollTo: "" or "today", "start", or an ISO date "YYYY-MM-DD".
	ScrollTo string
	// DaysOff lists shaded ISO weekdays (1=Mon..7=Sun). Nil defaults to [6, 7]; empty slice for none.
	DaysOff      []int
	Holidays     []time.Time
	WeekStartsOn *int
	DayWidth     int
	// Size: sm, default or lg.
	Size string
	// Variant: soft (default) or solid.
	Variant string
	// BarLabel: auto (default), inside, beside or none.
	BarLabel    string
	Baseline    bool
	HideLinks   bool
	HideMarks   bool
	HideTooltip bool
	// Narrow: list (default) or timeline.
	Narrow    string
	NameLabel string
	NameWidth string
	// Open holds controlled open row IDs; nil starts with all branches open.
	Open         []string
	OnOpenChange moja.JS
	Value        string
	OnSelect     moja.JS
	OnChange     moja.JS
	// Editable lists allowed edits with OnChange: move, resize, progress. Nil allows all three.
	Editable      []string
	Snap          int
	HideControls  bool
	Scales        []string
	HideShortcuts bool
	OnScaleChange moja.JS
	Loading       bool
	Class         string
	Attrs         templ.Attributes

	NameSlot    func(GanttItem) templ.Component
	BarSlot     func(GanttItem) templ.Component
	TooltipSlot func(GanttItem) templ.Component
	Cols        []GanttCol
	Actions     templ.Component
	Empty       templ.Component
}

var (
	ganttScales    = []string{"day", "week", "month", "quarter"}
	ganttEdits     = []string{"move", "resize", "progress"}
	ganttDayWidths = map[string]int{"day": 40, "week": 16, "month": 5, "quarter": 2}
	ganttSizes     = map[string][2]int{"sm": {32, 18}, "default": {40, 24}, "lg": {48, 28}}
	ganttTones     = map[string]string{
		"chart-1":     "[--tone:var(--chart-1)]",
		"chart-2":     "[--tone:var(--chart-2)]",
		"chart-3":     "[--tone:var(--chart-3)]",
		"chart-4":     "[--tone:var(--chart-4)]",
		"chart-5":     "[--tone:var(--chart-5)]",
		"primary":     "[--tone:var(--primary)]",
		"success":     "[--tone:var(--success)]",
		"destructive": "[--tone:var(--destructive)]",
		"muted":       "[--tone:var(--muted-foreground)]",
	}
	ganttKeyRe = regexp.MustCompile(`^[A-Za-z0-9_-]+$`)
)

const (
	ganttMinWidth = 960
	ganttControl  = "h-7 px-2.5 text-[0.8125rem] pointer-coarse:h-9"
	ganttSquare   = "size-7 pointer-coarse:size-9"
	ganttControls = "**:data-[slot=button]:h-7 **:data-[slot=button]:gap-1.5 **:data-[slot=button]:px-2.5 " +
		"**:data-[slot=button]:text-[0.8125rem] pointer-coarse:**:data-[slot=button]:h-9"
	ganttPopup   = "fixed inset-auto m-0 max-h-[calc(100dvh-1rem)] max-w-[calc(100vw-1rem)] overflow-y-auto rounded-md border bg-popover text-popover-foreground shadow-md open:animate-enter"
	ganttStripes = "bg-[repeating-linear-gradient(-45deg_in_srgb,color-mix(in_oklab,var(--tone)_30%,var(--gantt-surface))_0_4px,var(--gantt-surface)_4px_9px)]"
)

// GanttShow returns a JS command that scrolls the chart to a date ("today" or ISO) or task ID.
func GanttShow(id, date, value string) moja.JS {
	detail := map[string]any{}
	if date != "" {
		detail["date"] = date
	}
	if value != "" {
		detail["value"] = value
	}
	return moja.Dispatch("moja:show", "#"+id, detail)
}

// GanttPutChange applies an on_change event to tasks, returning a new slice.
func GanttPutChange(tasks []GanttTask, params url.Values) []GanttTask {
	id := params.Get("value")
	from, err1 := time.Parse("2006-01-02", params.Get("start"))
	to, err2 := time.Parse("2006-01-02", params.Get("end"))
	if id == "" || err1 != nil || err2 != nil || from.After(to) {
		return tasks
	}
	var progress *int
	if ps := params.Get("progress"); ps != "" {
		if n, err := strconv.Atoi(ps); err == nil && n >= 0 && n <= 100 {
			progress = &n
		}
	}
	return ganttPut(tasks, id, from, to, progress)
}

func ganttPut(tasks []GanttTask, id string, from, to time.Time, progress *int) []GanttTask {
	out := slices.Clone(tasks)
	for i, task := range out {
		if task.ID == id && len(task.Children) == 0 {
			task.Start = from
			if !task.Milestone {
				task.End = to
			}
			if progress != nil {
				p := *progress
				task.Progress = &p
			}
			out[i] = task
		} else {
			if len(task.Children) > 0 {
				task.Children = ganttPut(task.Children, id, from, to, progress)
			}
			if len(task.Bars) > 0 {
				task.Bars = ganttPut(task.Bars, id, from, to, progress)
			}
			out[i] = task
		}
	}
	return out
}

// -- Internal view models -----------------------------------------------------

type ganttRange struct {
	first, last time.Time
}

func (r ganttRange) days() int {
	return ganttDaysDiff(r.last, r.first) + 1
}

func (r ganttRange) contains(d time.Time) bool {
	return !d.Before(r.first) && !d.After(r.last)
}

type ganttLook struct {
	day      int
	lane     int
	bar      int
	top      int
	baseline bool
	radius   string
	label    string
	variant  string
	list     bool
	edits    []string
	selects  bool
	tooltip  bool
	tree     bool
}

type ganttNote struct {
	kind string // "conflict", "late", "over"
	text string
}

type ganttBarView struct {
	id        string
	label     string
	task      GanttTask
	start     time.Time
	end       time.Time
	progress  *int
	milestone bool
	summary   bool
	tone      string
	tentative bool
	locked    bool
	after     []string
	planned   *ganttRange
	before    []string
	notes     []ganttNote
	lane      int
}

type ganttRowView struct {
	id       string
	label    string
	task     GanttTask
	level    int
	position int
	count    int
	branch   bool
	bars     []ganttBarView
	hidden   bool
	open     bool
	height   int
}

type ganttPart struct {
	date  time.Time
	at    int
	days  int
	label string
}

type ganttLinkView struct {
	from     string
	to       string
	conflict bool
	hidden   bool
	path     string
	head     string
}

type ganttChart struct {
	p             GanttProps
	labelledby    string
	rest          templ.Attributes
	look          ganttLook
	rows          []ganttRowView
	rng           ganttRange
	hasToday      bool
	today         time.Time
	height        int
	snap          int
	names         string
	textJSON      string
	openJSON      string
	scrollTo      string
	pushChange    string
	pushSelect    string
	pushOpen      string
	scaleBtnClass string
	scales        []string
	chooseScale   moja.JS
	groups        []ganttPart
	units         []ganttPart
	off           []ganttPart
	links         []ganttLinkView
	title         string
}

func ganttDateOnly(t time.Time) time.Time {
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC)
}

func ganttDaysDiff(a, b time.Time) int {
	return int(ganttDateOnly(a).Sub(ganttDateOnly(b)) / (24 * time.Hour))
}

func ganttISOWeekday(d time.Time) int {
	if w := d.Weekday(); w == time.Sunday {
		return 7
	} else {
		return int(w)
	}
}

func ganttPartID(root, part, id string) string {
	if ganttKeyRe.MatchString(id) {
		return root + "-" + part + "-" + id
	}
	return root + "-" + part + "-" + base64.RawURLEncoding.EncodeToString([]byte(id))
}

func ganttBuild(ctx context.Context, p GanttProps) (ganttChart, error) {
	rest := templ.Attributes{}
	var labelledby string
	for k, v := range p.Attrs {
		if k == "aria-labelledby" {
			if s, ok := v.(string); ok {
				labelledby = s
			}
			continue
		}
		rest[k] = v
	}

	var edits []string
	if !p.OnChange.IsZero() {
		edits = p.Editable
	}
	sz := ganttSizes[p.Size]
	lane, barH := sz[0], sz[1]
	day := p.DayWidth
	if day <= 0 {
		day = ganttDayWidths[p.Scale]
	}

	var today time.Time
	hasToday := !p.HideToday
	if hasToday {
		if !p.Today.IsZero() {
			today = ganttDateOnly(p.Today)
		} else {
			today = ganttDateOnly(moja.Now(ctx))
		}
	}

	basePad := 0
	if p.Baseline {
		basePad = 8
	}
	radius := "rounded-sm"
	if p.Size == "sm" {
		radius = "rounded-xs"
	}
	barLabel := p.BarLabel
	if p.Variant == "solid" {
		barLabel = "beside"
	}
	look := ganttLook{
		day:      day,
		lane:     lane,
		bar:      barH,
		top:      (lane - barH - basePad) / 2,
		baseline: p.Baseline,
		radius:   radius,
		label:    barLabel,
		variant:  p.Variant,
		list:     p.Narrow == "list",
		edits:    edits,
		selects:  !p.OnSelect.IsZero(),
		tooltip:  !p.HideTooltip,
	}

	rows, err := ganttRows(p.Tasks, 1)
	if err != nil {
		return ganttChart{}, err
	}
	rows = ganttAnnotate(ctx, rows, !p.HideMarks, hasToday, today)
	var openSet map[string]bool
	if p.Open != nil {
		openSet = make(map[string]bool, len(p.Open))
		for _, id := range p.Open {
			openSet[id] = true
		}
	}
	rows = ganttLay(rows, openSet, lane)
	for _, r := range rows {
		if r.branch {
			look.tree = true
			break
		}
	}

	rng, err := ganttBuildRange(ctx, rows, p, look)
	if err != nil {
		return ganttChart{}, err
	}
	todayInRange := hasToday && rng.contains(today)

	height := 0
	for _, r := range rows {
		if !r.hidden {
			height += r.height
		}
	}

	snap := p.Snap
	if snap <= 0 {
		if p.Scale == "day" || p.Scale == "week" {
			snap = 1
		} else {
			snap = 7
		}
	}

	names := p.NameWidth
	if len(p.Cols) > 0 {
		widths := make([]string, 0, len(p.Cols)+1)
		widths = append(widths, p.NameWidth)
		for _, c := range p.Cols {
			widths = append(widths, or(c.Width, "6rem"))
		}
		names = "calc(" + strings.Join(widths, " + ") + ")"
	}

	openJSON := ""
	if p.Open != nil {
		b, _ := json.Marshal(p.Open)
		openJSON = string(b)
	}

	scrollTo := "today"
	if p.ScrollTo == "start" {
		scrollTo = ""
	} else if p.ScrollTo != "" && p.ScrollTo != "today" {
		d, err := time.Parse("2006-01-02", p.ScrollTo)
		if err != nil {
			return ganttChart{}, fmt.Errorf("Gantt %q: invalid ScrollTo %q", p.ID, p.ScrollTo)
		}
		scrollTo = d.Format("2006-01-02")
	}

	scaleBtnBase, _ := ButtonClasses("ghost", "sm")
	scaleBtnClass := moja.CN(scaleBtnBase, ganttControl, "gap-1", when(look.list, "@max-lg:hidden"))

	var scales []string
	var chooseScale moja.JS
	if !p.OnScaleChange.IsZero() && len(p.Scales) > 1 {
		scales = p.Scales
		chooseScale = ganttScaleJS(p.OnScaleChange, p.ID)
	}

	var groups, units, off []ganttPart
	var links []ganttLinkView
	if len(rows) > 0 {
		groups = ganttGroups(ctx, p.Scale, rng, look.day)
		units = ganttUnits(ctx, p.Scale, rng, p.WeekStartsOn)
		off = ganttOff(p.Scale, rng, p.DaysOff, p.Holidays)
		if !p.HideLinks {
			links = ganttLinks(rows, rng, look)
		}
	}

	return ganttChart{
		p:             p,
		labelledby:    labelledby,
		rest:          rest,
		look:          look,
		rows:          rows,
		rng:           rng,
		hasToday:      todayInRange,
		today:         today,
		height:        height,
		snap:          snap,
		names:         names,
		textJSON:      ganttTextsJSON(ctx),
		openJSON:      openJSON,
		scrollTo:      scrollTo,
		pushChange:    p.OnChange.String(),
		pushSelect:    p.OnSelect.String(),
		pushOpen:      p.OnOpenChange.String(),
		scaleBtnClass: scaleBtnClass,
		scales:        scales,
		chooseScale:   chooseScale,
		groups:        groups,
		units:         units,
		off:           off,
		links:         links,
		title:         ganttMonthsBetween(ctx, rng.first, rng.last),
	}, nil
}

func ganttScaleJS(js moja.JS, id string) moja.JS {
	s := js.String()
	if strings.HasPrefix(s, `[["push",{"event":`) && strings.HasSuffix(s, `"}]]`) {
		return js.Value("id", id)
	}
	return js
}

func ganttRows(tasks []GanttTask, level int) ([]ganttRowView, error) {
	count := len(tasks)
	var out []ganttRowView
	for i, task := range tasks {
		if task.ID == "" {
			return nil, fmt.Errorf("Gantt: a task has no ID")
		}
		below, err := ganttRows(task.Children, level+1)
		if err != nil {
			return nil, err
		}
		var bars []ganttBarView
		switch {
		case len(task.Children) > 0:
			var direct []ganttRowView
			for _, b := range below {
				if b.level == level+1 {
					direct = append(direct, b)
				}
			}
			bars = ganttSummary(task, direct)
		case len(task.Bars) > 0:
			bars = make([]ganttBarView, len(task.Bars))
			for j, b := range task.Bars {
				bv, err := ganttMakeBar(b)
				if err != nil {
					return nil, err
				}
				bars[j] = bv
			}
		case !task.Start.IsZero():
			bv, err := ganttMakeBar(task)
			if err != nil {
				return nil, err
			}
			bars = []ganttBarView{bv}
		}
		row := ganttRowView{
			id:       task.ID,
			label:    task.Label,
			task:     task,
			level:    level,
			position: i + 1,
			count:    count,
			branch:   len(task.Children) > 0,
			bars:     bars,
		}
		out = append(out, row)
		out = append(out, below...)
	}
	return out, nil
}

func ganttMakeBar(task GanttTask) (ganttBarView, error) {
	if task.ID == "" {
		return ganttBarView{}, fmt.Errorf("Gantt: a task has no ID")
	}
	if task.Start.IsZero() {
		return ganttBarView{}, fmt.Errorf("Gantt: task %q has no Start", task.ID)
	}
	from := ganttDateOnly(task.Start)
	to := from
	if !task.Milestone && !task.End.IsZero() {
		to = ganttDateOnly(task.End)
	}
	if to.Before(from) {
		return ganttBarView{}, fmt.Errorf("Gantt: task %q ends before it starts", task.ID)
	}
	tone := or(task.Tone, "chart-1")
	if _, ok := ganttTones[tone]; !ok {
		return ganttBarView{}, fmt.Errorf("Gantt: unknown tone %q", tone)
	}
	var prog *int
	if task.Progress != nil {
		v := max(0, min(100, *task.Progress))
		prog = &v
	}
	var planned *ganttRange
	if !task.Planned[0].IsZero() && !task.Planned[1].IsZero() {
		planned = &ganttRange{first: ganttDateOnly(task.Planned[0]), last: ganttDateOnly(task.Planned[1])}
	}
	return ganttBarView{
		id:        task.ID,
		label:     task.Label,
		task:      task,
		start:     from,
		end:       to,
		progress:  prog,
		milestone: task.Milestone,
		tone:      tone,
		tentative: task.Tentative,
		locked:    task.Locked,
		after:     task.After,
		planned:   planned,
	}, nil
}

func ganttSummary(task GanttTask, children []ganttRowView) []ganttBarView {
	var bars []ganttBarView
	for _, r := range children {
		bars = append(bars, r.bars...)
	}
	if len(bars) == 0 {
		return nil
	}
	firstStart, lastEnd := bars[0].start, bars[0].end
	allDays, doneWeighted := 0, 0
	anyProg := false
	var plans []ganttRange
	for _, b := range bars {
		if b.start.Before(firstStart) {
			firstStart = b.start
		}
		if b.end.After(lastEnd) {
			lastEnd = b.end
		}
		if !b.milestone {
			d := ganttDaysDiff(b.end, b.start) + 1
			allDays += d
			if b.progress != nil {
				anyProg = true
				doneWeighted += d * (*b.progress)
			}
		}
		if b.planned != nil {
			plans = append(plans, *b.planned)
		}
	}
	var prog *int
	if anyProg && allDays > 0 {
		v := int(math.Round(float64(doneWeighted) / float64(allDays)))
		prog = &v
	}
	var planned *ganttRange
	if !task.Planned[0].IsZero() && !task.Planned[1].IsZero() {
		planned = &ganttRange{first: ganttDateOnly(task.Planned[0]), last: ganttDateOnly(task.Planned[1])}
	} else if len(plans) > 0 {
		pf, pl := plans[0].first, plans[0].last
		for _, pln := range plans[1:] {
			if pln.first.Before(pf) {
				pf = pln.first
			}
			if pln.last.After(pl) {
				pl = pln.last
			}
		}
		planned = &ganttRange{first: pf, last: pl}
	}
	return []ganttBarView{{
		id:       task.ID,
		label:    task.Label,
		task:     task,
		start:    firstStart,
		end:      lastEnd,
		progress: prog,
		summary:  true,
		tone:     or(task.Tone, "primary"),
		locked:   true,
		after:    task.After,
		planned:  planned,
	}}
}

func ganttAnnotate(ctx context.Context, rows []ganttRowView, marks, hasToday bool, today time.Time) []ganttRowView {
	known := map[string]ganttBarView{}
	for _, r := range rows {
		for _, b := range r.bars {
			known[b.id] = b
		}
	}
	for i := range rows {
		for j := range rows[i].bars {
			b := &rows[i].bars[j]
			var before []ganttBarView
			for _, id := range b.after {
				if other, ok := known[id]; ok {
					before = append(before, other)
					b.before = append(b.before, other.label)
				}
			}
			if marks {
				b.notes = ganttBarNotes(ctx, *b, before, hasToday, today)
			}
		}
	}
	return rows
}

func ganttBarNotes(ctx context.Context, bar ganttBarView, before []ganttBarView, hasToday bool, today time.Time) []ganttNote {
	var notes []ganttNote
	for _, other := range before {
		if !bar.start.After(other.end) {
			notes = append(notes, ganttNote{
				kind: "conflict",
				text: moja.T(ctx, "Starts before %{label} has ended", "label", other.label),
			})
		}
	}
	if bar.planned != nil {
		if late := ganttDaysDiff(bar.end, bar.planned.last); late > 0 {
			notes = append(notes, ganttNote{
				kind: "late",
				text: moja.TN(ctx, "1 day later than planned", "%{count} days later than planned", late, "count", late),
			})
		}
	}
	if hasToday && !bar.summary && bar.progress != nil && *bar.progress < 100 && bar.end.Before(today) {
		notes = append(notes, ganttNote{
			kind: "over",
			text: moja.T(ctx, "Should have ended"),
		})
	}
	return notes
}

func ganttLay(rows []ganttRowView, openSet map[string]bool, lane int) []ganttRowView {
	cut := math.MaxInt
	for i := range rows {
		hidden := rows[i].level > cut
		opened := openSet == nil || openSet[rows[i].id]
		if !hidden {
			if rows[i].branch && !opened {
				cut = rows[i].level
			} else {
				cut = math.MaxInt
			}
		}
		bars, laneCount := ganttAssignLanes(rows[i].bars)
		rows[i].hidden = hidden
		rows[i].open = opened
		rows[i].bars = bars
		rows[i].height = laneCount * lane
	}
	return rows
}

func ganttAssignLanes(bars []ganttBarView) ([]ganttBarView, int) {
	sorted := slices.Clone(bars)
	slices.SortStableFunc(sorted, func(a, b ganttBarView) int {
		if a.start.Before(b.start) {
			return -1
		}
		if a.start.After(b.start) {
			return 1
		}
		return 0
	})
	var ends []time.Time
	for i := range sorted {
		placed := false
		for l, end := range ends {
			if end.Before(sorted[i].start) {
				sorted[i].lane = l
				ends[l] = sorted[i].end
				placed = true
				break
			}
		}
		if !placed {
			sorted[i].lane = len(ends)
			ends = append(ends, sorted[i].end)
		}
	}
	return sorted, max(len(ends), 1)
}

func ganttRowNotes(row ganttRowView) []ganttNote {
	var out []ganttNote
	for _, b := range row.bars {
		for _, n := range b.notes {
			if !slices.Contains(out, n) {
				out = append(out, n)
			}
		}
	}
	return out
}

func ganttHasConflict(notes []ganttNote) bool {
	for _, n := range notes {
		if n.kind == "conflict" {
			return true
		}
	}
	return false
}

func ganttNoteTexts(notes []ganttNote) []string {
	out := make([]string, len(notes))
	for i, n := range notes {
		out[i] = n.text
	}
	return out
}

func ganttRowItem(row ganttRowView) GanttItem {
	if len(row.bars) == 1 {
		it := ganttBarItem(row.bars[0])
		it.Task = row.task
		it.Label = row.label
		return it
	}
	it := GanttItem{Task: row.task, Label: row.label}
	if len(row.bars) == 0 {
		return it
	}
	first, last := row.bars[0].start, row.bars[0].end
	var notes []string
	for _, b := range row.bars {
		if b.start.Before(first) {
			first = b.start
		}
		if b.end.After(last) {
			last = b.end
		}
		for _, n := range b.notes {
			notes = append(notes, n.text)
		}
	}
	it.Start = first
	it.End = last
	it.Notes = notes
	return it
}

func ganttBarItem(bar ganttBarView) GanttItem {
	return GanttItem{
		Task:      bar.task,
		Label:     bar.label,
		Start:     bar.start,
		End:       bar.end,
		Progress:  bar.progress,
		Summary:   bar.summary,
		Milestone: bar.milestone,
		Notes:     ganttNoteTexts(bar.notes),
	}
}

// -- Links --------------------------------------------------------------------

type ganttBarPlace struct {
	bar    ganttBarView
	hidden bool
	y      int
}

func ganttLinks(rows []ganttRowView, rng ganttRange, look ganttLook) []ganttLinkView {
	places := map[string]ganttBarPlace{}
	y := 0
	for _, row := range rows {
		for _, bar := range row.bars {
			places[bar.id] = ganttBarPlace{
				bar:    bar,
				hidden: row.hidden,
				y:      y + bar.lane*look.lane + look.top + look.bar/2,
			}
		}
		if !row.hidden {
			y += row.height
		}
	}
	var out []ganttLinkView
	for _, row := range rows {
		for _, bar := range row.bars {
			for _, id := range bar.after {
				from, ok1 := places[id]
				to, ok2 := places[bar.id]
				if !ok1 || !ok2 {
					continue
				}
				if !ganttShows(from.bar, rng) || !ganttShows(bar, rng) {
					continue
				}
				_, x1 := ganttEdges(from.bar, rng, look.day)
				x2, _ := ganttEdges(bar, rng, look.day)
				out = append(out, ganttLinkView{
					from:     id,
					to:       bar.id,
					conflict: !bar.start.After(from.bar.end),
					hidden:   from.hidden || to.hidden,
					path:     ganttRoute(x1, float64(from.y), x2, float64(to.y), float64(look.lane)),
					head:     fmt.Sprintf("M%s,%dl-6,-3.5v7z", decimal(x2-1), to.y),
				})
			}
		}
	}
	return out
}

func ganttShows(bar ganttBarView, rng ganttRange) bool {
	return !bar.end.Before(rng.first) && !bar.start.After(rng.last)
}

func ganttEdges(bar ganttBarView, rng ganttRange, day int) (float64, float64) {
	at := float64(ganttDaysDiff(bar.start, rng.first))
	d := float64(day)
	if bar.milestone {
		return (at+0.5)*d - 9, (at+0.5)*d + 9
	}
	w := max(float64(ganttDaysDiff(bar.end, bar.start)+1)*d, 6)
	return at * d, at*d + w
}

type ganttPt struct{ x, y float64 }

func ganttRoute(x1, y1, x2, y2, lane float64) string {
	pts := []ganttPt{{x1, y1}}
	switch {
	case x2-x1 >= 9 && y1 == y2:
	case x2-x1 >= 9:
		x := min(x1+8, x2-7)
		pts = append(pts, ganttPt{x, y1}, ganttPt{x, y2})
	default:
		y := y2 + lane/2
		if y2 > y1 {
			y = y2 - lane/2
		}
		pts = append(pts, ganttPt{x1 + 8, y1}, ganttPt{x1 + 8, y}, ganttPt{x2 - 8, y}, ganttPt{x2 - 8, y2})
	}
	pts = append(pts, ganttPt{x2 - 1, y2})
	var b strings.Builder
	b.WriteString("M" + ganttPoint(pts[0]))
	for i := 1; i < len(pts)-1; i++ {
		b.WriteString("L" + ganttPoint(ganttNear(pts[i], pts[i-1])))
		b.WriteString("Q" + ganttPoint(pts[i]) + " " + ganttPoint(ganttNear(pts[i], pts[i+1])))
	}
	b.WriteString("L" + ganttPoint(pts[len(pts)-1]))
	return b.String()
}

func ganttNear(a, b ganttPt) ganttPt {
	far := math.Abs(b.x-a.x) + math.Abs(b.y-a.y)
	if far == 0 {
		return a
	}
	r := min(4.0, far/2)
	return ganttPt{a.x + (b.x-a.x)*r/far, a.y + (b.y-a.y)*r/far}
}

func ganttPoint(p ganttPt) string {
	return decimal(p.x) + "," + decimal(p.y)
}

// -- Range and time -----------------------------------------------------------

func ganttBuildRange(ctx context.Context, rows []ganttRowView, p GanttProps, look ganttLook) (ganttRange, error) {
	today := ganttDateOnly(moja.Now(ctx))
	if len(rows) == 0 {
		d := today
		if !p.From.IsZero() {
			d = ganttDateOnly(p.From)
		}
		return ganttRange{first: d, last: d}, nil
	}

	var starts, ends []time.Time
	for _, r := range rows {
		for _, b := range r.bars {
			starts = append(starts, b.start)
			width := (ganttDaysDiff(b.end, b.start) + 1) * look.day
			if ganttLabelPlace(b, width, look, true) == "beside" {
				extra := int(math.Ceil(float64(ganttTextWidth(b)+8) / float64(look.day)))
				ends = append(ends, b.end.AddDate(0, 0, extra))
			} else {
				ends = append(ends, b.end)
			}
			if look.baseline && b.planned != nil {
				starts = append(starts, b.planned.first)
				ends = append(ends, b.planned.last)
			}
		}
	}

	ws := ganttWeekStart(ctx, p.WeekStartsOn)

	var first time.Time
	if !p.From.IsZero() {
		first = ganttDateOnly(p.From)
	} else {
		minStart := today
		if len(starts) > 0 {
			minStart = starts[0]
			for _, d := range starts[1:] {
				if d.Before(minStart) {
					minStart = d
				}
			}
		}
		pad := -1
		if p.Scale == "day" {
			pad = -2
		}
		first = ganttBeginning(minStart.AddDate(0, 0, pad), p.Scale, ws)
	}

	var last time.Time
	if !p.To.IsZero() {
		last = ganttDateOnly(p.To)
	} else {
		maxEnd := today
		if len(ends) > 0 {
			maxEnd = ends[0]
			for _, d := range ends[1:] {
				if d.After(maxEnd) {
					maxEnd = d
				}
			}
		}
		cand := maxEnd.AddDate(0, 0, 2)
		minLast := first.AddDate(0, 0, ganttMinWidth/look.day)
		if minLast.After(cand) {
			cand = minLast
		}
		last = ganttFollowing(ganttBeginning(cand, p.Scale, ws), p.Scale).AddDate(0, 0, -1)
	}

	if last.Before(first) {
		return ganttRange{}, fmt.Errorf("Gantt %q: To (%s) is before From (%s)", p.ID, last.Format("2006-01-02"), first.Format("2006-01-02"))
	}
	return ganttRange{first: first, last: last}, nil
}

func ganttWeekStart(ctx context.Context, given *int) int {
	if given != nil {
		return *given
	}
	loc := strings.ReplaceAll(moja.Locale(ctx), "-", "_")
	if loc == "en" || loc == "en_US" {
		return 0
	}
	return 1
}

func ganttBeginning(d time.Time, scale string, weekStart int) time.Time {
	switch scale {
	case "day":
		return d
	case "week":
		offset := (int(d.Weekday()) - weekStart + 7) % 7
		return d.AddDate(0, 0, -offset)
	case "month":
		return time.Date(d.Year(), d.Month(), 1, 0, 0, 0, 0, time.UTC)
	case "quarter":
		m := time.Month(((int(d.Month())-1)/3)*3 + 1)
		return time.Date(d.Year(), m, 1, 0, 0, 0, 0, time.UTC)
	default:
		return d
	}
}

func ganttFollowing(d time.Time, step string) time.Time {
	switch step {
	case "day":
		return d.AddDate(0, 0, 1)
	case "week":
		return d.AddDate(0, 0, 7)
	case "month":
		return time.Date(d.Year(), d.Month()+1, 1, 0, 0, 0, 0, time.UTC)
	case "quarter":
		return time.Date(d.Year(), d.Month()+3, 1, 0, 0, 0, 0, time.UTC)
	case "year":
		return time.Date(d.Year()+1, 1, 1, 0, 0, 0, 0, time.UTC)
	default:
		return d.AddDate(0, 0, 1)
	}
}

func ganttParts(start time.Time, step string, rng ganttRange) []ganttPart {
	var out []ganttPart
	for d := start; !d.After(rng.last); d = ganttFollowing(d, step) {
		first := d
		if rng.first.After(first) {
			first = rng.first
		}
		last := ganttFollowing(d, step).AddDate(0, 0, -1)
		if rng.last.Before(last) {
			last = rng.last
		}
		out = append(out, ganttPart{
			date: d,
			at:   ganttDaysDiff(first, rng.first),
			days: ganttDaysDiff(last, first) + 1,
		})
	}
	return out
}

func ganttUnits(ctx context.Context, scale string, rng ganttRange, weekStartsOn *int) []ganttPart {
	ws := ganttWeekStart(ctx, weekStartsOn)
	parts := ganttParts(ganttBeginning(rng.first, scale, ws), scale, rng)
	for i := range parts {
		parts[i].label = ganttUnitLabel(ctx, scale, parts[i].date)
	}
	return parts
}

func ganttGroups(ctx context.Context, scale string, rng ganttRange, day int) []ganttPart {
	if scale == "day" || scale == "week" {
		start := time.Date(rng.first.Year(), rng.first.Month(), 1, 0, 0, 0, 0, time.UTC)
		parts := ganttParts(start, "month", rng)
		for i := range parts {
			parts[i].label = ganttMonthLabel(ctx, parts[i].date, parts[i].days, day)
		}
		return parts
	}
	start := time.Date(rng.first.Year(), 1, 1, 0, 0, 0, 0, time.UTC)
	parts := ganttParts(start, "year", rng)
	for i := range parts {
		parts[i].label = strconv.Itoa(parts[i].date.Year())
	}
	return parts
}

func ganttMonthLabel(ctx context.Context, d time.Time, days, day int) string {
	full := ganttMonths(ctx)[d.Month()-1] + " " + strconv.Itoa(d.Year())
	if utf8.RuneCountInString(full)*7+18 <= days*day {
		return full
	}
	short := ganttShortMonths(ctx)[d.Month()-1]
	if utf8.RuneCountInString(short)*7+18 <= days*day {
		return short
	}
	return ""
}

func ganttUnitLabel(ctx context.Context, scale string, d time.Time) string {
	switch scale {
	case "day":
		return ganttWeekdays(ctx)[ganttISOWeekday(d)-1] + " " + strconv.Itoa(d.Day())
	case "week":
		return ganttShortDate(ctx, d)
	case "month":
		return ganttShortMonths(ctx)[d.Month()-1]
	case "quarter":
		return moja.T(ctx, "Q%{n}", "n", (int(d.Month())-1)/3+1)
	default:
		return ""
	}
}

func ganttPartNow(part ganttPart, hasToday bool, today time.Time, rng ganttRange) bool {
	if !hasToday {
		return false
	}
	at := ganttDaysDiff(today, rng.first)
	return at >= part.at && at < part.at+part.days
}

func ganttOff(scale string, rng ganttRange, daysOff []int, holidays []time.Time) []ganttPart {
	if scale == "month" || scale == "quarter" {
		return nil
	}
	hols := make(map[time.Time]bool, len(holidays))
	for _, h := range holidays {
		hols[ganttDateOnly(h)] = true
	}
	var out []ganttPart
	total := rng.days()
	for i := range total {
		d := rng.first.AddDate(0, 0, i)
		if slices.Contains(daysOff, ganttISOWeekday(d)) || hols[d] {
			if n := len(out); n > 0 && out[n-1].at+out[n-1].days == i {
				out[n-1].days++
			} else {
				out = append(out, ganttPart{at: i, days: 1})
			}
		}
	}
	return out
}

func ganttLabelPlace(bar ganttBarView, width int, look ganttLook, alone bool) string {
	if look.label == "none" || bar.summary {
		return ""
	}
	if bar.milestone {
		if look.label == "inside" {
			return ""
		}
		return "beside"
	}
	if !alone || look.label == "inside" {
		return "inside"
	}
	if look.label == "beside" {
		return "beside"
	}
	if ganttTextWidth(bar) <= width {
		return "inside"
	}
	return "beside"
}

func ganttTextWidth(bar ganttBarView) int {
	return int(math.Ceil(float64(utf8.RuneCountInString(bar.label))*6.7)) + 20
}

func ganttBodyClass(variant string, tentative bool) string {
	if tentative {
		return "border border-dashed border-(--tone) " + ganttStripes
	}
	if variant == "solid" {
		return "border border-(--tone) bg-[color-mix(in_oklab,var(--tone)_35%,var(--gantt-surface))]"
	}
	return "border border-(--tone) bg-[color-mix(in_oklab,var(--tone)_14%,var(--gantt-surface))]"
}

func ganttFillClass(variant string) string {
	if variant == "solid" {
		return "bg-(--tone)"
	}
	return "bg-[color-mix(in_oklab,var(--tone)_34%,transparent)]"
}

func ganttNoteClass(kind string) string {
	if kind == "conflict" {
		return "text-destructive"
	}
	return "text-warning"
}

// -- Words --------------------------------------------------------------------

func ganttDescribe(ctx context.Context, bar ganttBarView) string {
	parts := []string{ganttBetween(ctx, bar.start, bar.end)}
	parts = append(parts, ganttFacts(ctx, bar)...)
	for _, n := range bar.notes {
		parts = append(parts, n.text)
	}
	return strings.Join(parts, ", ")
}

func ganttFacts(ctx context.Context, bar ganttBarView) []string {
	days := ganttDaysDiff(bar.end, bar.start) + 1
	var out []string
	if bar.milestone {
		out = append(out, moja.T(ctx, "milestone"))
	} else {
		out = append(out, moja.TN(ctx, "1 day", "%{count} days", days, "count", days))
	}
	if bar.progress != nil && !bar.milestone {
		out = append(out, moja.T(ctx, "%{n}% done", "n", *bar.progress))
	}
	if bar.tentative {
		out = append(out, moja.T(ctx, "not certain"))
	}
	if len(bar.before) > 0 {
		out = append(out, moja.T(ctx, "after %{labels}", "labels", strings.Join(bar.before, ", ")))
	}
	if bar.planned != nil {
		out = append(out, moja.T(ctx, "planned %{dates}", "dates", ganttBetween(ctx, bar.planned.first, bar.planned.last)))
	}
	return out
}

func ganttBrief(ctx context.Context, bar ganttBarView) string {
	dates := ganttShortDate(ctx, bar.start)
	if !bar.start.Equal(bar.end) {
		dates += " – " + ganttShortDate(ctx, bar.end)
	}
	if bar.progress != nil && !bar.milestone {
		return dates + ", " + moja.T(ctx, "%{n}% done", "n", *bar.progress)
	}
	return dates
}

func ganttWords(notes []ganttNote) string {
	return strings.Join(ganttNoteTexts(notes), ". ")
}

func ganttBetween(ctx context.Context, from, to time.Time) string {
	if from.Equal(to) {
		return ganttLongDate(ctx, from)
	}
	return moja.T(ctx, "%{from} to %{to}", "from", ganttLongDate(ctx, from), "to", ganttLongDate(ctx, to))
}

func ganttLongDate(ctx context.Context, d time.Time) string {
	return ganttWriteDate(ctx, d, moja.T(ctx, "{month} {day}, {year}"))
}

func ganttShortDate(ctx context.Context, d time.Time) string {
	return ganttWriteDate(ctx, d, moja.T(ctx, "{month} {day}"))
}

func ganttWriteDate(ctx context.Context, d time.Time, pattern string) string {
	r := strings.NewReplacer(
		"{month}", ganttShortMonths(ctx)[d.Month()-1],
		"{day}", strconv.Itoa(d.Day()),
		"{year}", strconv.Itoa(d.Year()),
	)
	return r.Replace(pattern)
}

func ganttMonthsBetween(ctx context.Context, from, to time.Time) string {
	ms := ganttMonths(ctx)
	monthYear := func(d time.Time) string {
		return moja.T(ctx, "%{month} %{year}", "month", ms[d.Month()-1], "year", d.Year())
	}
	if from.Year() == to.Year() && from.Month() == to.Month() {
		return monthYear(to)
	}
	if from.Year() == to.Year() {
		return moja.T(ctx, "%{from} to %{to}", "from", ms[from.Month()-1], "to", monthYear(to))
	}
	return moja.T(ctx, "%{from} to %{to}", "from", monthYear(from), "to", monthYear(to))
}

func ganttScaleName(ctx context.Context, scale string) string {
	switch scale {
	case "day":
		return moja.T(ctx, "Day")
	case "week":
		return moja.T(ctx, "Week")
	case "month":
		return moja.T(ctx, "Month")
	default:
		return moja.T(ctx, "Quarter")
	}
}

func ganttScaleKey(scale string) string {
	switch scale {
	case "day":
		return "D"
	case "week":
		return "W"
	case "month":
		return "M"
	default:
		return "Q"
	}
}

func ganttWeekdays(ctx context.Context) [7]string {
	return [7]string{
		moja.T(ctx, "Mo"), moja.T(ctx, "Tu"), moja.T(ctx, "We"),
		moja.T(ctx, "Th"), moja.T(ctx, "Fr"), moja.T(ctx, "Sa"), moja.T(ctx, "Su"),
	}
}

func ganttMonths(ctx context.Context) [12]string {
	return [12]string{
		moja.T(ctx, "January"), moja.T(ctx, "February"), moja.T(ctx, "March"),
		moja.T(ctx, "April"), moja.T(ctx, "May"), moja.T(ctx, "June"),
		moja.T(ctx, "July"), moja.T(ctx, "August"), moja.T(ctx, "September"),
		moja.T(ctx, "October"), moja.T(ctx, "November"), moja.T(ctx, "December"),
	}
}

func ganttShortMonths(ctx context.Context) [12]string {
	return [12]string{
		moja.T(ctx, "Jan"), moja.T(ctx, "Feb"), moja.T(ctx, "Mar"),
		moja.T(ctx, "Apr"), moja.T(ctx, "May"), moja.T(ctx, "Jun"),
		moja.T(ctx, "Jul"), moja.T(ctx, "Aug"), moja.T(ctx, "Sep"),
		moja.T(ctx, "Oct"), moja.T(ctx, "Nov"), moja.T(ctx, "Dec"),
	}
}

func ganttTextsJSON(ctx context.Context) string {
	short := ganttShortMonths(ctx)
	long := ganttMonths(ctx)
	b, _ := json.Marshal(map[string]any{
		"months":      short[:],
		"long_months": long[:],
		"month":       moja.T(ctx, "%{month} %{year}", "month", "{month}", "year", "{year}"),
		"date":        moja.T(ctx, "{month} {day}, {year}"),
		"between":     moja.T(ctx, "%{from} to %{to}", "from", "{from}", "to", "{to}"),
		"progress":    moja.T(ctx, "%{n}% done", "n", "{n}"),
		"lifted":      moja.T(ctx, "%{label} picked up. %{change}.", "label", "{label}", "change", "{change}"),
		"moved":       "{change}",
		"saved":       moja.T(ctx, "%{label} saved. %{change}.", "label", "{label}", "change", "{change}"),
		"same":        moja.T(ctx, "%{label} put down as it was.", "label", "{label}"),
		"canceled":    moja.T(ctx, "%{label} is back as it was.", "label", "{label}"),
		"refused":     moja.T(ctx, "%{label} was not changed.", "label", "{label}"),
		"gone":        moja.T(ctx, "%{label} is no longer in the schedule.", "label", "{label}"),
	})
	return string(b)
}
