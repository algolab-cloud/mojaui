## Usage

```heex
<.funnel_chart
  id="signups"
  label="Sign ups"
  stages={[%{label: "Visited", value: 800}, %{label: "Finished", value: 260}]}
/>
```

Stages are drawn in the order given.

A number is never cut: where the stages are too narrow for their values and names, as on a phone, these stand in a list under the drawing. `class` sets the height of the drawing, `h-72` for example.

## Accessibility

Values are written as text, so the figures do not depend on the drawing.
