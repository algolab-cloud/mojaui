package moja

import "testing"

func TestCN(t *testing.T) {
	for _, c := range []struct{ in, want string }{
		{"px-4 h-9 h-8", "px-4 h-8"},
		{"rounded-md  text-sm\n font-medium", "rounded-md text-sm font-medium"},
		{"", ""},
		{"w-72 w-(--anchor-width)", "w-(--anchor-width)"},
		{"w-(--anchor-width) w-72", "w-72"},
		{"text-(--brand) text-sm", "text-(--brand) text-sm"},
		{"text-red-500 text-(--brand)", "text-(--brand)"},
		{"hover:focus:p-1 focus:hover:p-2", "focus:hover:p-2"},
		{"!p-1 p-2", "!p-1 p-2"},
		{"p-1! !p-2", "!p-2"},
		{"-mt-2 mt-1", "mt-1"},
		{"*:hover:p-1 hover:*:p-2", "*:hover:p-1 hover:*:p-2"},
		{"p-4 px-2", "p-4 px-2"},
		{"px-2 py-1 p-4", "p-4"},
		{"bg-primary/50 bg-muted", "bg-muted"},
		{"bg-primary bg-center border-2 border-input border-dashed", "bg-primary bg-center border-2 border-input border-dashed"},
		{"leading-none text-sm", "text-sm"},
		{"text-sm leading-none", "text-sm leading-none"},
		{"size-4 w-2", "size-4 w-2"},
		{"w-2 size-4", "size-4"},
		{"[--a:1rem] [--b:1rem] [--a:2rem]", "[--b:1rem] [--a:2rem]"},
		{"col-start-2 col-span-1", "col-start-2 col-span-1"},
		{"inset-0 inset-s-2", "inset-0 inset-s-2"},
		{"rounded-md rounded", "rounded"},
		{"border-2 border", "border"},
		{"bg-linear-to-b bg-muted", "bg-muted"},
		{"bg-border bg-linear-to-r from-transparent", "bg-linear-to-r from-transparent"},
		{"bg-muted bg-[linear-gradient(red,blue)] bg-[#fff]", "bg-[linear-gradient(red,blue)] bg-[#fff]"},
		{"content-center content-['']", "content-center content-['']"},
		// Not Tailwind's.
		{"start start-2 start", "start start-2 start"},
		{"group/card [foo] hover: p-1", "group/card [foo] hover: p-1"},
		{"border border-input rounded-md rounded-b-none border-x-0 border-t-0 border-muted-foreground",
			"border rounded-md rounded-b-none border-x-0 border-t-0 border-muted-foreground"},
	} {
		got := CN(c.in)
		if got != c.want {
			t.Errorf("CN(%q) = %q, want %q", c.in, got, c.want)
		}
		if again := CN(got); again != got {
			t.Errorf("merged twice: %q became %q", got, again)
		}
	}
}

func TestVariants(t *testing.T) {
	v := Variants{Base: "flex", Choices: []Choice{
		{Name: "size", Default: "default", Values: map[string]string{"default": "h-9", "sm": "h-8"}},
	}}
	if got, err := v.Classes(""); got != "flex h-9" || err != nil {
		t.Errorf("default: %q, %v", got, err)
	}
	_, err := v.Classes("huge")
	if want := `moja: invalid value "huge" for size. Allowed values: default, sm`; err == nil || err.Error() != want {
		t.Errorf("got %v, want %s", err, want)
	}
}

func BenchmarkCN(b *testing.B) {
	for b.Loop() {
		CN("inline-flex shrink-0 items-center justify-center gap-2 rounded-md text-sm font-medium "+
			"whitespace-nowrap transition-all disabled:pointer-events-none disabled:opacity-50 "+
			"[&_svg]:pointer-events-none [&_svg]:shrink-0 active:scale-(--press)",
			"h-9 px-4 py-2 has-[>svg]:px-3", "h-12 px-1")
	}
}
