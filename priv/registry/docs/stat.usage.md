## Usage

```heex
<.stat_band>
  <.stat label="Calls today" value="214" delta="+12" delta_dir="up" note="since yesterday" />
</.stat_band>
```

## Composition

```text
stat_band
└── stat (:action)
sparkline
```

## Honest figures

Set `delta_good` so that a falling number can still be good news. Give every `sparkline/1` a `label` that says what it shows.
