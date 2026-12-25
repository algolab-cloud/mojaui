## Matumizi

```heex
<.trace>
  <.trace_step id="sources" icon="globe" title="Alitumia vyanzo 2">
    <ul class="grid gap-2">
      <li :for={source <- @sources}>
        <a href={source.url} class="hover:underline">{source.title}</a>
      </li>
    </ul>
  </.trace_step>
</.trace>
```

Anwani inayotoka kwenye modeli inaweza kuwa chochote. Ruhusu tu zinazoanza na `https://`.

## Muundo

```text
trace
└── trace_step
    └── viungo
```

## Ufikikaji

Tumia kichwa cha ukurasa kama maandishi ya kiungo, na useme kama kiungo hufungua dirisha jipya.
