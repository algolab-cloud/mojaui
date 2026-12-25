## Usage

```heex
<.funnel_chart
  id="signups"
  label="Sign ups"
  stages={[%{label: "Visited", value: 800}, %{label: "Finished", value: 260}]}
/>
```

Stages are drawn in the order given.

## Accessibility

Values are written as text, so the figures do not depend on the drawing.
