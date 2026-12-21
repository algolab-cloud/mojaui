# Q2: checkbox, radio and switch are grey when off, not shadcn's `input`

Written on 21 Dec 2026.

## Decision

`checkbox` and `radio_group` draw `border-muted-foreground`, and `switch` a track of
`bg-muted-foreground/80` (dark: `/65`). shadcn/ui new-york v4 has `border-input` and
`bg-input` (dark: `bg-input/80`).

Why: WCAG 1.4.11 asks 3:1 of what shows a control and its state, and these controls have
nothing else that shows where they are. Measured on `--background`:

| | shadcn | Here |
|---|---|---|
| Outline, light | 1.26:1 | 5.06:1 |
| Outline, dark | 1.47:1 | 7.63:1 |
| Switch off, light | 1.26:1 | 3.39:1 |
| Switch off, dark | 1.33:1 | 3.77:1 |

`test/moja_ui/theme_test.exs` guards 3:1 on background, card, popover, muted and accent.
Text fields keep `border-input`: their label and text show where they are.

An app whose `--primary` is pale should also give the chosen state a darker colour: a pale
dot on white is under 3:1.
