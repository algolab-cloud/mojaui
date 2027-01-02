package main

import (
	"cmp"
	"go/ast"
	"go/parser"
	"go/token"
	"log"
	"maps"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
)

// A decl is one declaration of the examples, with the comment above it.
type decl struct {
	file    string
	line    int
	text    string
	needs   map[string]bool // the declarations that it names
	imports map[string]bool // the packages that it names
}

type source struct {
	decls map[string]*decl // "name", or "Type.method"
	// The registrations: what opens an example, by its name.
	open map[string]opening
	// The path of each package, by the name it has in the sources.
	paths map[string]string
}

type opening struct {
	live bool
	expr string
	decl *decl // what the expression needs
}

// These are the examples' own frame, of which the guide has a short version.
var frame = []string{"examples.go", "write.go", "messages_gen.go", "htmx.go"}

// Without these parts of the frame an example would not be whole.
var kept = []string{"drawing"}

// examples reads the code of each example: its own declarations and those that
// they need, as one file.
func examples(dir string) map[string]string {
	s := &source{decls: map[string]*decl{}, open: map[string]opening{}, paths: map[string]string{}}
	files, err := filepath.Glob(dir + "/*.go")
	if err != nil || len(files) == 0 {
		log.Fatalf("no examples in %s: %v", dir, err)
	}
	for _, path := range files {
		s.read(path)
	}
	code := map[string]string{}
	for name, o := range s.open {
		code[name] = s.example(name, o)
	}
	format(code)
	return code
}

// read takes what each declaration needs from the Go code, and its text from
// the .templ file when it was made from one.
func (s *source) read(path string) {
	set := token.NewFileSet()
	file, err := parser.ParseFile(set, path, nil, parser.ParseComments)
	if err != nil {
		log.Fatal(err)
	}
	written := path
	if base, made := strings.CutSuffix(path, "_templ.go"); made {
		written = base + ".templ"
	}
	imports := map[string]bool{}
	for _, spec := range file.Imports {
		path, _ := strconv.Unquote(spec.Path.Value)
		name := path[strings.LastIndex(path, "/")+1:]
		if spec.Name != nil {
			name = spec.Name.Name
		}
		imports[name] = true
		s.paths[name] = path
	}
	unresolved := map[*ast.Ident]bool{}
	for _, id := range file.Unresolved {
		unresolved[id] = true
	}
	// What the node names of the package, and of others.
	names := func(node ast.Node) *decl {
		d := &decl{file: written, needs: map[string]bool{}, imports: map[string]bool{}}
		skip := map[*ast.Ident]bool{}
		ast.Inspect(node, func(n ast.Node) bool {
			switch n := n.(type) {
			case *ast.SelectorExpr:
				skip[n.Sel] = true
			case *ast.CompositeLit:
				if _, isMap := n.Type.(*ast.MapType); isMap {
					break
				}
				for _, element := range n.Elts {
					if pair, ok := element.(*ast.KeyValueExpr); ok {
						if key, ok := pair.Key.(*ast.Ident); ok {
							skip[key] = true
						}
					}
				}
			case *ast.Ident:
				switch {
				case skip[n]:
				case unresolved[n] && imports[n.Name]:
					d.imports[n.Name] = true
				case unresolved[n], n.Obj != nil && file.Scope.Lookup(n.Name) == n.Obj:
					d.needs[n.Name] = true
				}
			}
			return true
		})
		return d
	}
	inFrame := slices.Contains(frame, filepath.Base(path))
	texts := chunks(written)
	for _, one := range file.Decls {
		switch one := one.(type) {
		case *ast.FuncDecl:
			name := one.Name.Name
			if one.Recv != nil {
				name = receiver(one) + "." + name
			} else if name == "init" {
				s.registrations(path, set, one, names)
				continue
			}
			if !inFrame || slices.Contains(kept, name) {
				s.add(name, names(one), texts)
			}
		case *ast.GenDecl:
			if one.Tok == token.IMPORT || inFrame {
				continue
			}
			for _, spec := range one.Specs {
				switch spec := spec.(type) {
				case *ast.TypeSpec:
					s.add(spec.Name.Name, names(one), texts)
				case *ast.ValueSpec:
					for _, name := range spec.Names {
						if name.Name != "_" {
							s.add(name.Name, names(one), texts)
						}
					}
				}
			}
		}
	}
}

func (s *source) add(name string, d *decl, texts map[string]chunk) {
	text, ok := texts[name]
	if !ok {
		return // made by templ
	}
	d.text, d.line = text.text, text.line
	s.decls[name] = d
}

func receiver(f *ast.FuncDecl) string {
	kind := f.Recv.List[0].Type
	if star, ok := kind.(*ast.StarExpr); ok {
		kind = star.X
	}
	return kind.(*ast.Ident).Name
}

// registrations are the calls static("slider/basic", …) and live(…) of an init.
func (s *source) registrations(path string, set *token.FileSet, init *ast.FuncDecl, names func(ast.Node) *decl) {
	text := string(read(path))
	ast.Inspect(init, func(n ast.Node) bool {
		call, ok := n.(*ast.CallExpr)
		if !ok {
			return true
		}
		kind, ok := call.Fun.(*ast.Ident)
		if !ok || kind.Name != "static" && kind.Name != "live" {
			return true
		}
		name, ok := call.Args[0].(*ast.BasicLit)
		if !ok {
			log.Fatalf("%s: the name of an example is no text", set.Position(call.Pos()))
		}
		example, _ := strconv.Unquote(name.Value)
		open := call.Args[1]
		s.open[example] = opening{
			live: kind.Name == "live",
			expr: text[set.Position(open.Pos()).Offset:set.Position(open.End()).Offset],
			decl: names(open),
		}
		return false
	})
}

// A chunk is the text of one declaration, as it is written.
type chunk struct {
	text string
	line int
}

var (
	starts  = regexp.MustCompile(`^(?:func|templ|css|script|type|var|const)\b`)
	method  = regexp.MustCompile(`^(?:func|templ) \((?:\w+ )?\*?(\w+)(?:\[\w+\])?\) (\w+)`)
	named   = regexp.MustCompile(`^(?:func|templ|css|script|type|var|const) (\w+)`)
	inGroup = regexp.MustCompile(`^\t(\w+(?:, \w+)*)`)
)

// chunks splits a file at its declarations: what gofmt writes starts each at the
// edge of the line, and nothing else but what closes it.
func chunks(path string) map[string]chunk {
	found := map[string]chunk{}
	lines := strings.Split(string(read(path)), "\n")
	for i := 0; i < len(lines); i++ {
		if !starts.MatchString(lines[i]) {
			continue
		}
		from, to := i, i+1
		for from > 0 && strings.HasPrefix(lines[from-1], "//") && !strings.HasPrefix(lines[from-1], "//go:") {
			from--
		}
		for to < len(lines) && !starts.MatchString(lines[to]) && !strings.HasPrefix(lines[to], "//") {
			to++
		}
		one := chunk{text: strings.TrimSpace(strings.Join(lines[from:to], "\n")), line: from}
		switch {
		case method.MatchString(lines[i]):
			m := method.FindStringSubmatch(lines[i])
			found[m[1]+"."+m[2]] = one
		case named.MatchString(lines[i]):
			found[named.FindStringSubmatch(lines[i])[1]] = one
		default: // a group, in brackets
			for _, line := range lines[i+1 : to] {
				if m := inGroup.FindStringSubmatch(line); m != nil {
					for name := range strings.SplitSeq(m[1], ", ") {
						found[name] = one
					}
				}
			}
		}
		i = to - 1
	}
	return found
}

// example is the file of one example: what it is, and then what that needs.
func (s *source) example(name string, o opening) string {
	component, example, _ := strings.Cut(name, "/")
	var own []string
	for need := range o.decl.needs {
		if s.decls[need] != nil {
			own = append(own, need)
		}
	}
	if len(own) == 0 {
		log.Fatalf("%s: nothing of it found", name)
	}
	slices.Sort(own)

	wanted := map[string]bool{}
	imports := maps.Clone(o.decl.imports)
	var order []string
	var visit func(need string)
	visit = func(need string) {
		d := s.decls[need]
		if d == nil || wanted[need] {
			return
		}
		wanted[need] = true
		order = append(order, need)
		maps.Copy(imports, d.imports)
		// The methods of a type are a part of it.
		for other := range s.decls {
			if strings.HasPrefix(other, need+".") {
				visit(other)
			}
		}
		for other := range d.needs {
			visit(other)
		}
	}
	for _, need := range own {
		visit(need)
	}
	// What the example is stands first; the rest as it is in the sources.
	first := func(name string) int {
		of, _, _ := strings.Cut(name, ".")
		if slices.Contains(own, of) {
			return 0
		}
		return 1
	}
	slices.SortFunc(order, func(a, b string) int {
		x, y := s.decls[a], s.decls[b]
		return cmp.Or(first(a)-first(b), cmp.Compare(x.file, y.file), x.line-y.line, cmp.Compare(a, b))
	})

	var body strings.Builder
	if open := s.opens(component, example, o); open != "" {
		body.WriteString(open + "\n\n")
	}
	written := map[string]bool{}
	for _, name := range order {
		d := s.decls[name]
		if at := d.file + ":" + strconv.Itoa(d.line); !written[at] { // a group has several names
			written[at] = true
			body.WriteString(d.text + "\n\n")
		}
	}
	text := plain(name, body.String())

	var head strings.Builder
	head.WriteString("package main\n\n")
	if regexp.MustCompile(`\bExample\b|\*Event\b`).MatchString(text) {
		head.WriteString("// Example and Event are in the guide \"Go and htmx\", with what calls them.\n\n")
	}
	if strings.Contains(text, "fmt.") {
		imports["fmt"] = true
		s.paths["fmt"] = "fmt"
	}
	head.WriteString(s.importBlock(imports, text))
	return head.String() + strings.TrimSpace(text) + "\n"
}

// opens is the function that gives the example as it is at first.
func (s *source) opens(component, example string, o opening) string {
	name := "open" + camel(component) + camel(example)
	if rest, ok := strings.CutPrefix(o.expr, "func() "); ok {
		return "func " + name + "() " + rest
	}
	return ""
}

func camel(name string) string {
	var out strings.Builder
	for part := range strings.SplitSeq(name, "_") {
		out.WriteString(strings.ToUpper(part[:1]) + part[1:])
	}
	return out.String()
}

func (s *source) importBlock(imports map[string]bool, text string) string {
	var standard, others []string
	for _, name := range slices.Sorted(maps.Keys(imports)) {
		// templ writes its own import, and the texts are plain now.
		if name == "templ" || name == "templruntime" || !regexp.MustCompile(`\b`+name+`\.`).MatchString(text) {
			continue
		}
		path := s.paths[name]
		line := strconv.Quote(path)
		if path[strings.LastIndex(path, "/")+1:] != name {
			line = name + " " + line
		}
		if strings.Contains(path, ".") {
			others = append(others, line)
		} else {
			standard = append(standard, line)
		}
	}
	groups := strings.Trim(strings.Join(standard, "\n\t")+"\n\n\t"+strings.Join(others, "\n\t"), "\n\t")
	if groups == "" {
		return ""
	}
	return "import (\n\t" + groups + "\n)\n\n"
}

// format writes each file as `templ fmt` does, which fails when it is none.
func format(code map[string]string) {
	dir, err := os.MkdirTemp("", "site")
	if err != nil {
		log.Fatal(err)
	}
	defer os.RemoveAll(dir)
	path := func(name string) string { return filepath.Join(dir, name+".templ") }
	for name, text := range code {
		write(path(name), []byte(text))
	}
	fmt := exec.Command("go", "run", "github.com/a-h/templ/cmd/templ@v0.3.1118", "fmt", dir)
	if out, err := fmt.CombinedOutput(); err != nil {
		log.Fatalf("templ fmt: %v\n%s", err, out)
	}
	for name := range code {
		code[name] = string(read(path(name)))
	}
}

func read(path string) []byte {
	content, err := os.ReadFile(path)
	if err != nil {
		log.Fatal(err)
	}
	return content
}
