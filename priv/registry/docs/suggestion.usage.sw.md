## Matumizi

```heex
<ul aria-label="Mapendekezo" class="flex gap-2 overflow-x-auto">
  <li :for={text <- @suggestions} class="shrink-0">
    <.button variant="outline" size="sm" phx-click="ask" phx-value-prompt={text}>{text}</.button>
  </li>
</ul>
<.prompt_input id="ask" on_submit="ask" />
```

Kwa `phx-value-prompt`, pendekezo hutuma tukio lile lile la sehemu ya kuandikia, kwa hiyo `handle_event` moja hutosha. Kuweka maandishi kwenye sehemu badala ya kutuma, weka `value` ya `prompt_input`.

## Muundo

```text
orodha
└── button
prompt_input
```

## Ufikikaji

Yako ndani ya orodha yenye jina, kwa hiyo kisoma skrini husema yako mangapi.
