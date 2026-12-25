## Usage

```heex
<.date_picker id="due" name="due" label="Tarehe ya mwisho" />
```

Ongeza `:preset` kwa chaguo za kawaida.

## Kipindi

```heex
<.date_picker id="stay" name="stay" mode="range" periods={~w(this_month last_month)} label="Ukaaji" />
```

Fomu hutuma `stay[from]` na `stay[to]`. Ukiwa na changeset, ipe kila siku ya mwisho sehemu yake: `field={@form[:starts_on]} end_field={@form[:ends_on]}`. Dirisha hufungwa siku ya mwisho ikichaguliwa.

## Tarehe na saa

```heex
<.date_picker id="at" name="at" time label="Usafirishaji" />
```

Thamani ni `"2026-10-16T14:30"`, ambayo sehemu ya `:naive_datetime` huipokea ilivyo.

## Composition

```text
date_picker
└─ :preset
```

## Ufikikaji

Ipe `label`; kitufe kinasoma tarehe iliyochaguliwa.
