package ui

import (
	"context"
	"fmt"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/algolab-cloud/mojaui/go/moja"
)

// FilterOption is one choice for a select or boolean FilterField.
type FilterOption struct {
	Label string
	Value string
}

// FilterField describes one field that can be filtered in a FilterBuilder.
type FilterField struct {
	ID    string
	Label string
	// Type: text, number, date, select or boolean.
	Type      string
	Operators []string
	Options   []FilterOption
	Icon      string
	Unit      string
	Format    func(string) string
}

// FilterRule is one active filter. Value is nil (empty/not_empty), a string
// (single value), or []string (between, any_of, none_of).
type FilterRule struct {
	ID       string `json:"id"`
	Field    string `json:"field"`
	Operator string `json:"operator"`
	Value    any    `json:"value"`
}

// FilterState is the full state of a FilterBuilder.
type FilterState struct {
	Match   string       `json:"match"`
	Filters []FilterRule `json:"filters"`
}

var (
	filterOperators = map[string][]string{
		"text":    {"contains", "not_contains", "is", "is_not", "starts_with", "empty", "not_empty"},
		"number":  {"is", "is_not", "more", "less", "between", "empty", "not_empty"},
		"date":    {"is", "before", "after", "between", "empty", "not_empty"},
		"select":  {"is", "is_not", "any_of", "none_of", "empty", "not_empty"},
		"boolean": {"is"},
	}

	filterKinds = map[string]string{
		"between":   "two",
		"any_of":    "many",
		"none_of":   "many",
		"empty":     "none",
		"not_empty": "none",
	}

	filterIDRe = regexp.MustCompile(`^[A-Za-z0-9_-]{1,40}$`)
)

const (
	filterMaxRules = 50
	filterLongList = 8
)

type filterResolvedField struct {
	id        string
	label     string
	kind      string
	operators []string
	options   []FilterOption
	hasOpts   bool
	icon      string
	unit      string
	format    func(string) string
}

// CastFilters validates and normalizes state against fields, dropping unknown
// fields, operators, options, invalid numbers/dates or empty values.
func CastFilters(state FilterState, fields []FilterField) FilterState {
	resolved, err := filterResolveFields(context.Background(), fields)
	if err != nil {
		return FilterState{Match: "all", Filters: []FilterRule{}}
	}
	return filterCastResolved(state, resolved)
}

func filterResolveFields(ctx context.Context, fields []FilterField) ([]filterResolvedField, error) {
	out := make([]filterResolvedField, len(fields))
	for i, f := range fields {
		allowed, ok := filterOperators[f.Type]
		if !ok {
			return nil, fmt.Errorf("FilterBuilder: field %q has invalid Type %q (allowed: text, number, date, select, boolean)", f.ID, f.Type)
		}
		ops := allowed
		if len(f.Operators) > 0 {
			for _, op := range f.Operators {
				if !slices.Contains(allowed, op) {
					return nil, fmt.Errorf("FilterBuilder: %q is not an operator for %s (field %q)", op, f.Type, f.ID)
				}
			}
			ops = f.Operators
		}
		var opts []FilterOption
		hasOpts := false
		switch f.Type {
		case "boolean":
			hasOpts = true
			if len(f.Options) == 0 {
				opts = []FilterOption{
					{Label: moja.T(ctx, "Yes"), Value: "true"},
					{Label: moja.T(ctx, "No"), Value: "false"},
				}
			} else {
				opts = filterNormOptions(f.Options)
			}
		case "select":
			hasOpts = true
			opts = filterNormOptions(f.Options)
		}
		out[i] = filterResolvedField{
			id:        f.ID,
			label:     f.Label,
			kind:      f.Type,
			operators: ops,
			options:   opts,
			hasOpts:   hasOpts,
			icon:      f.Icon,
			unit:      f.Unit,
			format:    f.Format,
		}
	}
	return out, nil
}

func filterNormOptions(in []FilterOption) []FilterOption {
	out := make([]FilterOption, len(in))
	for i, o := range in {
		val := o.Value
		if val == "" && o.Label != "" {
			val = o.Label
		}
		lbl := o.Label
		if lbl == "" {
			lbl = val
		}
		out[i] = FilterOption{Label: lbl, Value: val}
	}
	return out
}

func filterCastResolved(state FilterState, fields []filterResolvedField) FilterState {
	byID := make(map[string]filterResolvedField, len(fields))
	for _, f := range fields {
		byID[f.id] = f
	}
	match := "all"
	if state.Match == "any" {
		match = "any"
	}
	limit := min(len(state.Filters), filterMaxRules)
	seen := map[string]bool{}
	kept := []FilterRule{}
	for i := 0; i < limit; i++ {
		raw := state.Filters[i]
		f, ok := byID[raw.Field]
		if !ok || !slices.Contains(f.operators, raw.Operator) {
			continue
		}
		val, ok := filterCastValue(filterOpKind(raw.Operator), raw.Value, f)
		if !ok {
			continue
		}
		id := raw.ID
		if !filterIDRe.MatchString(id) {
			id = fmt.Sprintf("f%d", i+1)
		}
		if seen[id] {
			continue
		}
		seen[id] = true
		kept = append(kept, FilterRule{
			ID:       id,
			Field:    raw.Field,
			Operator: raw.Operator,
			Value:    val,
		})
	}
	return FilterState{Match: match, Filters: kept}
}

func filterOpKind(op string) string {
	if k, ok := filterKinds[op]; ok {
		return k
	}
	return "one"
}

func filterCastValue(kind string, value any, f filterResolvedField) (any, bool) {
	switch kind {
	case "none":
		return nil, true
	case "one":
		s, ok := value.(string)
		if !ok {
			return nil, false
		}
		return filterCastOne(s, f)
	case "two":
		pair := filterToStrings(value)
		if len(pair) != 2 {
			return nil, false
		}
		low, ok1 := filterCastOne(pair[0], f)
		high, ok2 := filterCastOne(pair[1], f)
		if !ok1 || !ok2 {
			return nil, false
		}
		if filterCompareOrder(low, high, f.kind) > 0 {
			low, high = high, low
		}
		return []string{low, high}, true
	case "many":
		raw := filterToStrings(value)
		if len(raw) == 0 {
			return nil, false
		}
		var out []string
		for _, item := range raw {
			if v, ok := filterCastOne(item, f); ok && !slices.Contains(out, v) {
				out = append(out, v)
			}
		}
		if len(out) == 0 {
			return nil, false
		}
		return out, true
	default:
		return nil, false
	}
}

func filterToStrings(v any) []string {
	switch x := v.(type) {
	case []string:
		return x
	case []any:
		out := make([]string, 0, len(x))
		for _, item := range x {
			s, ok := item.(string)
			if !ok {
				return nil
			}
			out = append(out, s)
		}
		return out
	default:
		return nil
	}
}

func filterCastOne(value string, f filterResolvedField) (string, bool) {
	if len(value) > 500 {
		return "", false
	}
	value = strings.TrimSpace(value)
	if value == "" {
		return "", false
	}
	switch {
	case f.hasOpts:
		for _, o := range f.options {
			if o.Value == value {
				return value, true
			}
		}
		return "", false
	case f.kind == "number":
		if _, err := strconv.ParseFloat(value, 64); err != nil {
			return "", false
		}
		return value, true
	case f.kind == "date":
		if _, err := time.Parse("2006-01-02", value); err != nil {
			return "", false
		}
		return value, true
	default:
		return value, utf8.ValidString(value)
	}
}

func filterCompareOrder(a, b, fieldType string) int {
	if fieldType == "number" {
		fa, _ := strconv.ParseFloat(a, 64)
		fb, _ := strconv.ParseFloat(b, 64)
		switch {
		case fa < fb:
			return -1
		case fa > fb:
			return 1
		default:
			return 0
		}
	}
	return strings.Compare(a, b)
}

func filterShown(ctx context.Context, f filterResolvedField, rule FilterRule) string {
	if rule.Value == nil {
		return ""
	}
	if list, ok := rule.Value.([]string); ok {
		if (rule.Operator == "any_of" || rule.Operator == "none_of") && len(list) >= 3 {
			return moja.T(ctx, "%{count} chosen", "count", len(list))
		}
		if rule.Operator == "between" && len(list) == 2 {
			return moja.T(ctx, "%{low} and %{high}", "low", filterWritten(f, list[0]), "high", filterWritten(f, list[1]))
		}
		parts := make([]string, len(list))
		for i, v := range list {
			parts[i] = filterWritten(f, v)
		}
		return strings.Join(parts, ", ")
	}
	if s, ok := rule.Value.(string); ok {
		return filterWritten(f, s)
	}
	return ""
}

func filterWritten(f filterResolvedField, value string) string {
	if f.hasOpts {
		for _, o := range f.options {
			if o.Value == value {
				return o.Label
			}
		}
		return value
	}
	text := value
	if f.format != nil {
		text = f.format(value)
	}
	if f.unit != "" {
		return text + " " + f.unit
	}
	return text
}

func filterOpLabel(ctx context.Context, op string) string {
	switch op {
	case "contains":
		return moja.T(ctx, "contains")
	case "not_contains":
		return moja.T(ctx, "does not contain")
	case "is":
		return moja.T(ctx, "is")
	case "is_not":
		return moja.T(ctx, "is not")
	case "starts_with":
		return moja.T(ctx, "starts with")
	case "more":
		return moja.T(ctx, "is more than")
	case "less":
		return moja.T(ctx, "is less than")
	case "before":
		return moja.T(ctx, "is before")
	case "after":
		return moja.T(ctx, "is after")
	case "between":
		return moja.T(ctx, "is between")
	case "any_of":
		return moja.T(ctx, "is any of")
	case "none_of":
		return moja.T(ctx, "is none of")
	case "empty":
		return moja.T(ctx, "is empty")
	case "not_empty":
		return moja.T(ctx, "is not empty")
	default:
		return op
	}
}
