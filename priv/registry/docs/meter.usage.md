## Usage

A `meter/1` shows a measured value inside a fixed range: storage used, minutes spent. Give it a `value`, a `max` and a `label`.

```heex
<.meter value={420} max={600} label="Call minutes" />
```

## Meter or progress

A meter is a level that can go up or down. `progress/1` is a task on its way to being finished.
