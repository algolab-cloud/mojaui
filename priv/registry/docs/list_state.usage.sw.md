## Matumizi

Hali tatu ambazo orodha inahitaji kabla ya kuwa na safu: inapakia, tupu na imeshindikana.

```heex
<.list_skeleton rows={3} />
<.list_empty title="Hakuna oda bado" description="Oda mpya zinaonekana hapa." />
<.list_error on_retry="reload" />
```

## Kuchagua

Onyesha `list_skeleton/1` unaposubiri, `list_empty/1` jibu likiwa hakuna kitu, na `list_error/1` pasipo na jibu.
