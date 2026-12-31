## Matumizi

```heex
<.rich_text id="note" name="note" label="Ujumbe" />
```

Fomu inatuma maandishi kama hati. Isome kwa `MojaUI.RichText.cast/1`, inayobakiza kinachoruhusiwa tu, na uhifadhi jibu lake. Kisha ionyeshe popote, bila JavaScript:

```heex
<.rich_text_content value={%{"type" => "doc", "content" => []}}>Bado hakuna kitu</.rich_text_content>
```

Chagua zana kulingana na mahali. Maoni yanahitaji chache, na kisichokuwa kwenye orodha hakiwezi kuandikwa wala kubandikwa:

```heex
<.rich_text id="comment" name="comment" label="Maoni" tools={~w(bold italic link)} limit={500} counter />
```

## Ufikivu

Upau wa zana ni kituo kimoja cha `Tab`, na `Alt+F10` inakupeleka hapo kutoka kwenye maandishi. Kwenye orodha au jedwali `Tab` ina kazi yake: bonyeza `Escape` kwanza ili itoke kwenye kihariri.
