## Usage

```heex
<.tree id="folders" label="Folders" items={[%{value: "docs", label: "Documents", children: [%{value: "a", label: "Plan"}]}]} open={["docs"]} />
```

## Composition

```text
tree
└── items (value, label, children)
```

## Accessibility

One Tab stop for the whole tree. Arrow keys move and open branches.
