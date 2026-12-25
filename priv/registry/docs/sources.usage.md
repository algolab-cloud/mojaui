## Usage

```heex
<.trace>
  <.trace_step id="sources" icon="globe" title="Used 2 sources">
    <ul class="grid gap-2">
      <li :for={source <- @sources}>
        <a href={source.url} class="hover:underline">{source.title}</a>
      </li>
    </ul>
  </.trace_step>
</.trace>
```

An address that comes from a model can be anything. Let through only those that begin with `https://`.

## Composition

```text
trace
└── trace_step
    └── links
```

## Accessibility

Use the title of the page as the text of the link, and say it when the link opens a new window.
