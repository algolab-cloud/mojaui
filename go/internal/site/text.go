package main

import (
	"go/ast"
	"go/parser"
	"go/token"
	"log"
	"regexp"
	"strconv"
	"strings"
)

var (
	call = regexp.MustCompile(`\btrn?\(`)
	// Text between the tags, as an expression: { "Save" }.
	shown = regexp.MustCompile(`(^|[^=\w])\{ ("(?:[^"\\]|\\.)*") \}`)
	// The same as the value of an attribute.
	value = regexp.MustCompile(`=\{ ("(?:[^"\\]|\\.)*") \}`)
	// What templ would read as something else than text.
	special = regexp.MustCompile("[{}<>&\\\\\"`]|//|^@|^(?:if|for|switch|case|default)\\b|^\\s|\\s$")
	// A place for a value, once each % is two.
	blank = regexp.MustCompile(`%%\{\w+\}`)
)

// The address of the page that the example is on.
var place = strings.NewReplacer(
	"\t\tpl := place(ctx)\n", "", "pl.This + ", "",
	"place(e.ctx).This", `"/"`, "place(e.ctx).Next", `"/next"`,
)

// plain puts the texts themselves in the place of the site's translations, and
// plain addresses in the place of its own.
func plain(name, code string) string {
	code = place.Replace(code)
	for {
		at := call.FindStringIndex(code)
		if at == nil {
			break
		}
		// The shortest text that is a whole call.
		var found *ast.CallExpr
		var text string
		for to := at[1]; to < len(code) && found == nil; to++ {
			if code[to] != ')' {
				continue
			}
			text = code[at[0] : to+1]
			if expr, err := parser.ParseExpr(text); err == nil {
				found, _ = expr.(*ast.CallExpr)
			}
		}
		if found == nil {
			log.Fatalf("%s: no whole call at %.80s", name, code[at[0]:])
		}
		arg := func(i int) string { return text[found.Args[i].Pos()-1 : found.Args[i].End()-1] }
		code = code[:at[0]] + spoken(name, found, arg) + code[at[0]+len(text):]
	}
	code = value.ReplaceAllStringFunc(code, func(all string) string {
		quoted := value.FindStringSubmatch(all)[1]
		if special.MatchString(quoted[1 : len(quoted)-1]) {
			return all
		}
		return "=" + quoted
	})
	return shown.ReplaceAllStringFunc(code, func(all string) string {
		m := shown.FindStringSubmatch(all)
		if text := m[2][1 : len(m[2])-1]; text != "" && !special.MatchString(text) {
			return m[1] + text
		}
		return all
	})
}

// spoken is the text of tr(ctx, text, pairs…) or trn(ctx, one, other, n, pairs…)
// without the translation.
func spoken(name string, c *ast.CallExpr, arg func(int) string) string {
	text, pairs := 1, 2
	if c.Fun.(*ast.Ident).Name == "trn" {
		text, pairs = 2, 4
	}
	values := map[string]string{}
	for i := pairs; i+1 < len(c.Args); i += 2 {
		key, err := strconv.Unquote(arg(i))
		if err != nil {
			log.Fatalf("%s: %s is no name", name, arg(i))
		}
		values[key] = arg(i + 1)
	}
	literal, ok := c.Args[text].(*ast.BasicLit)
	if !ok || literal.Kind != token.STRING {
		out := arg(text)
		for key, with := range values {
			out = "strings.ReplaceAll(" + out + ", " + strconv.Quote("%{"+key+"}") + ", fmt.Sprint(" + with + "))"
		}
		return out
	}
	if len(values) == 0 {
		return literal.Value
	}
	words, err := strconv.Unquote(literal.Value)
	if err != nil {
		log.Fatal(err)
	}
	if one, err := strconv.Unquote(arg(1)); err == nil && text == 2 && one+"s" == words {
		words = one + "(s)"
	}
	var args []string
	format := blank.ReplaceAllStringFunc(strings.ReplaceAll(words, "%", "%%"), func(s string) string {
		args = append(args, values[s[3:len(s)-1]])
		return "%v"
	})
	return "fmt.Sprintf(" + strconv.Quote(format) + ", " + strings.Join(args, ", ") + ")"
}
