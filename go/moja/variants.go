package moja

import (
	"fmt"
	"maps"
	"slices"
	"strings"
)

// Variants is a base class string and the choices on top of it, in the order
// in which their classes are written.
type Variants struct {
	Base    string
	Choices []Choice
}

// Choice is one attribute of a component, such as its size. Default is used
// when the caller gives no value.
type Choice struct {
	Name    string
	Default string
	Values  map[string]string
}

// Classes gives the merged classes for the chosen values, in the order of
// Choices. A value that is not listed is an error that names the allowed ones.
func (v Variants) Classes(chosen ...string) (string, error) {
	if len(chosen) != len(v.Choices) {
		return "", fmt.Errorf("moja: %d values for %d choices", len(chosen), len(v.Choices))
	}
	classes := []string{v.Base}
	for i, choice := range v.Choices {
		found, err := choice.Class(chosen[i])
		if err != nil {
			return "", err
		}
		classes = append(classes, found)
	}
	return CN(classes...), nil
}

// Class gives the classes of one value.
func (c Choice) Class(value string) (string, error) {
	if value == "" {
		value = c.Default
	}
	class, ok := c.Values[value]
	if !ok {
		return "", fmt.Errorf("moja: invalid value %q for %s. Allowed values: %s", value, c.Name,
			strings.Join(slices.Sorted(maps.Keys(c.Values)), ", "))
	}
	return class, nil
}
