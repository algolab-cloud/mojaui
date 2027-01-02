package main

import (
	"go/ast"
	"go/parser"
	"go/printer"
	"go/token"
	"log"
	"maps"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
)

// Part is a templ component and its props.
type Part struct {
	Name   string  `json:"name"`
	Call   string  `json:"call"`
	Doc    string  `json:"doc"`
	Props  string  `json:"props"`
	Fields []Field `json:"fields"`
}

// Type is a struct that stands in the fields of a part.
type Type struct {
	Name   string  `json:"name"`
	Doc    string  `json:"doc"`
	Fields []Field `json:"fields"`
	about  string  // the whole comment
}

type Field struct {
	Name string `json:"name"`
	Type string `json:"type"`
	Doc  string `json:"doc"`
}

// Func is a function that helps with the component.
type Func struct {
	Name string `json:"name"`
	Call string `json:"call"`
	Doc  string `json:"doc"`
}

type pkg struct {
	structs map[string]*Type
	// The other types: what they are written as.
	others map[string]string
}

var (
	capital = regexp.MustCompile(`[A-Z]\w*`)
	common  = "Control" // its fields are told with each part
)

// reference reads the package ui: a file is of the component whose name it has.
func reference(dir string, pages map[string]*Page) {
	p := &pkg{structs: map[string]*Type{}, others: map[string]string{}}
	set := token.NewFileSet()
	paths, err := filepath.Glob(dir + "/*.go")
	if err != nil || len(paths) == 0 {
		log.Fatalf("no components in %s: %v", dir, err)
	}
	files := map[string]*ast.File{}
	for _, path := range paths {
		if strings.HasSuffix(path, "_test.go") {
			continue
		}
		file, err := parser.ParseFile(set, path, nil, parser.ParseComments|parser.SkipObjectResolution)
		if err != nil {
			log.Fatal(err)
		}
		files[path] = file
		p.types(set, file)
	}
	for _, path := range slices.Sorted(maps.Keys(files)) {
		name := strings.TrimSuffix(strings.TrimSuffix(filepath.Base(path), ".go"), "_templ")
		name, _, _ = strings.Cut(name, "__") // calendar__logic.go
		if page := pages[name]; page != nil {
			p.parts(set, files[path], page)
		}
	}
	for _, page := range pages {
		p.used(page)
	}
}

func (p *pkg) types(set *token.FileSet, file *ast.File) {
	for _, one := range file.Decls {
		group, ok := one.(*ast.GenDecl)
		if !ok || group.Tok != token.TYPE {
			continue
		}
		for _, spec := range group.Specs {
			spec := spec.(*ast.TypeSpec)
			if !spec.Name.IsExported() {
				continue
			}
			doc := spec.Doc
			if doc == nil {
				doc = group.Doc
			}
			kind, ok := spec.Type.(*ast.StructType)
			if !ok {
				p.others[spec.Name.Name] = text(set, spec.Type)
				continue
			}
			p.structs[spec.Name.Name] = &Type{Name: spec.Name.Name, Doc: about(doc, spec.Name.Name), Fields: fields(set, kind), about: lines(doc.Text())}
		}
	}
}

func fields(set *token.FileSet, kind *ast.StructType) []Field {
	found := []Field{}
	for _, field := range kind.Fields.List {
		doc := strings.TrimSpace(field.Doc.Text())
		if doc == "" {
			doc = strings.TrimSpace(field.Comment.Text())
		}
		kind := text(set, field.Type)
		if len(field.Names) == 0 {
			found = append(found, Field{Name: kind, Type: "ui." + kind, Doc: lines(doc)})
		}
		for _, name := range field.Names {
			if name.IsExported() {
				// "Size: sm, default or lg." stands beside the name already.
				found = append(found, Field{Name: name.Name, Type: kind, Doc: strings.TrimPrefix(lines(doc), name.Name+": ")})
			}
		}
	}
	return found
}

func (p *pkg) parts(set *token.FileSet, file *ast.File, page *Page) {
	for _, one := range file.Decls {
		f, ok := one.(*ast.FuncDecl)
		if !ok || !f.Name.IsExported() || f.Recv != nil {
			continue
		}
		name := f.Name.Name
		call := name + strings.TrimPrefix(text(set, f.Type), "func")
		if result := f.Type.Results; result == nil || text(set, result.List[0].Type) != "templ.Component" {
			page.Funcs = append(page.Funcs, Func{Name: name, Call: call, Doc: about(f.Doc, name)})
			continue
		}
		part := Part{Name: name, Call: strings.TrimSuffix(call, " templ.Component"), Doc: about(f.Doc, name), Fields: []Field{}}
		for _, param := range f.Type.Params.List {
			kind := text(set, param.Type)
			if props := p.structs[kind]; props != nil && part.Props == "" {
				part.Props = kind
				part.Fields = p.flat(props)
				if _, told, ok := strings.Cut(props.about, kind+": "); part.Doc == "" && ok {
					part.Doc = capitalised(told)
				}
			}
		}
		page.Parts = append(page.Parts, part)
	}
}

// flat puts the fields of Control in its place, as they are written: Control.ID.
func (p *pkg) flat(t *Type) []Field {
	out := []Field{}
	for _, field := range t.Fields {
		inner := p.structs[field.Name]
		if inner == nil || field.Type != "ui."+field.Name {
			out = append(out, field)
			continue
		}
		for _, one := range p.flat(inner) {
			one.Name = field.Name + "." + one.Name
			if one.Doc == "" && one.Name == common+".ID" {
				one.Doc = field.Doc
			}
			out = append(out, one)
		}
	}
	return out
}

// used adds the types that the fields of a page are made of, each once.
func (p *pkg) used(page *Page) {
	seen := map[string]bool{common: true}
	for _, part := range page.Parts {
		seen[part.Props] = true
	}
	var visit func(fields []Field)
	visit = func(fields []Field) {
		for i, field := range fields {
			for _, at := range capital.FindAllStringIndex(field.Type, -1) {
				name := field.Type[at[0]:at[1]]
				if at[0] > 0 && field.Type[at[0]-1] == '.' {
					continue
				}
				if t := p.structs[name]; t != nil && !seen[name] {
					seen[name] = true
					one := *t
					one.Fields = p.flat(t)
					page.Types = append(page.Types, one)
					visit(one.Fields)
				} else if other := p.others[name]; other != "" && field.Type == name && !strings.HasPrefix(other, "func") {
					fields[i].Type = name + " (" + other + ")"
				}
			}
		}
	}
	for _, part := range page.Parts {
		visit(part.Fields)
	}
	for _, f := range page.Funcs {
		visit([]Field{{Type: f.Call[len(f.Name):]}})
	}
}

// about is a comment without the name that it starts with: "SliderProps: a
// slider that…" and "Slider is a …" are for those who read the code.
func about(doc *ast.CommentGroup, name string) string {
	text := lines(strings.TrimSpace(doc.Text()))
	if rest, ok := strings.CutPrefix(text, name+": "); ok && rest != "" {
		return capitalised(rest)
	}
	return text
}

func capitalised(text string) string { return strings.ToUpper(text[:1]) + text[1:] }

var wrapped = regexp.MustCompile(`([^\n])\n([^\n\t ])`)

// lines takes out the line breaks inside a paragraph.
func lines(text string) string {
	return wrapped.ReplaceAllString(wrapped.ReplaceAllString(text, "$1 $2"), "$1 $2")
}

func text(set *token.FileSet, node ast.Node) string {
	var out strings.Builder
	if err := printer.Fprint(&out, set, node); err != nil {
		log.Fatal(err)
	}
	return out.String()
}
