## Usage

```heex
<.tooltip id="save-tip">
  <.tooltip_trigger><button type="button" aria-label="Save">S</button></.tooltip_trigger>
  <.tooltip_content>Save</.tooltip_content>
</.tooltip>
```

## Composition

```text
tooltip
├── tooltip_trigger
└── tooltip_content
```

## Accessibility

A tooltip is an addition, not the name of the control: an icon button still needs its own `label`. Touch screens may never show it.
