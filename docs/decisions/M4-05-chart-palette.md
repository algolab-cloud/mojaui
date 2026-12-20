# M4-05: `--chart-1` to `--chart-5` are five hues, not shadcn's greys

Supervisor decision, checked and written on 20 Dec 2026.

## Decision

| Token | Hue | Light | Dark |
|---|---|---|---|
| `--chart-1` | blue | `oklch(0.45 0.18 260)` | `oklch(0.525 0.21 260)` |
| `--chart-2` | orange | `oklch(0.65 0.16 55)` | `oklch(0.65 0.16 55)` |
| `--chart-3` | teal | `oklch(0.625 0.11 185)` | `oklch(0.675 0.13 170)` |
| `--chart-4` | magenta | `oklch(0.45 0.19 345)` | `oklch(0.55 0.21 350)` |
| `--chart-5` | violet | `oklch(0.675 0.2 300)` | `oklch(0.69 0.18 300)` |

Why: shadcn's neutral theme has five greys, the same in light and dark. Its
`--chart-1` is about 1.5:1 on white, so the first series of every chart was
almost invisible, and its darkest greys vanish on the dark background. Greys
also cannot tell five series apart.

The charts' own default colour moves from `--chart-2` to `--chart-1`, so a lone
series is blue in every chart component. The resting `meter` uses
`--muted-foreground`: it is neutral, and an orange level would read as a warning.

## Measured

Contrast is WCAG's ratio. The distance is OKLab x 100 over all ten pairs, under
simulated colour blindness (the target is 8) and in normal vision (the floor is 15).

| | Lowest contrast | Protan, deutan | Tritan | Normal |
|---|---|---|---|---|
| Light, on white | 3.18 | 13.5 | 13.9 | 24.7 |
| Dark, on `--background` | 3.51 | 11.8 | 11.3 | 21.6 |
| Dark, on `--card` | 3.18 | 11.8 | 11.3 | 21.6 |

`theme_test` guards the 3:1 contrast. These are fills and lines, not text
colours: text in a chart uses `--foreground` and `--muted-foreground`.

## A host's own brand

The tokens are ordinary: a host sets its colours in its copy of `moja_ui.css`,
in both blocks. Every chart reads them, and `chart` reads them where it sits, so
a token set on one section changes that section only. Check a new palette for
contrast and colour blindness the same way.
