# M4-09: tokens for space, borders, shadows, fonts and menus, and the preset code

Card docs2/builder. Written on 24 Dec 2026.

## Decision

**New tokens** in `moja_ui.css`, so that a look is a set of values and needs no other
component source:

| Token | Stands behind | Shipped value |
|---|---|---|
| `--density` | Tailwind's `--spacing`: heights, paddings, gaps | `0.25rem` |
| `--border-width` | `border`, `border-b`, … (not `border-2`) | `1px` |
| `--elevation-1` to `-4` | `shadow-xs`, `-sm`, `-md`, `-lg` | Tailwind's own |
| `--font-body`, `--font-heading` | `body`; `h1` to `h6` and every `*-title` slot | `initial` |
| `--menu`, `--menu-*` | the menus, and the lists of `select` and `combobox` | the popover's colours |
| `--menu-backdrop` | `backdrop-filter` of the same | `none` |

They are mapped in `@theme inline`, so an app that sets its own `--spacing` or `--shadow-*` in a
later `@theme` keeps it. `initial` for a font means the property falls back to what it
inherits: the app's own `--font-sans` stays in charge.

**The radius scale is a share of `--radius`**, not a fixed distance from it (`0.4`, `0.6`,
`0.8`, `1`, `1.4`, `1.8`). At `0.625rem` it is the same 4, 6, 8, 10, 14 and 18 px. Before, a card
still had 4 px at `--radius: 0`. `--radius-xs` stops at 5 px, or a checkbox would look like a
radio.

**Presets.** `MojaUI.Theme` holds the choices, their values, and the code (version `a`): the
position of each choice, own colours, and a checksum, in base 62. The docs site, `mix moja_ui.init
--preset` and `mix moja_ui.theme` all use this one module. The lists in `MojaUI.Theme.Catalog` are
**append-only**, and a value in them does not change, because people keep codes.

## Rules for the ready-made choices

`test/moja_ui/theme_catalog_test.exs` checks every combination that can meet: base x accent x
menu x menu accent (1152) and base x chart set (144), in light and dark.

- Text 4.5:1, tints included (`text-primary-foreground` on `bg-primary/90` and `/80`).
- The outline of an unchosen checkbox or radio, the track of a switch that is off, the focus
  outline and chart colours: 3:1.
- The ten pairs of a chart set stay apart as in `M4-05-chart-palette.md`: 8 under simulated colour
  blindness, 15 in normal sight.
- A translucent menu may lie over anything, so it is measured over black and over white.

This is why the light yellow, lime and amber accents are deep: a bright one cannot carry `text-primary`
on white. A person who wants it bright gives the token an own colour, and the builder says what fails.

## What does not pass, and is left as it is

A destructive menu item, highlighted: `text-destructive` on `bg-destructive/10` is 3.99:1 in the light
theme (4.63:1 in dark). It was so before this card, it is shadcn/ui's own pair, and the shipped look was to
stay. `bubble` already mixes its red with the foreground for the same reason; the menus could do the same.

## Known limits

- `--menu: var(--popover)` is resolved where it is declared, like `--link`. An app that changes
  `--popover` on part of a page only must set `--menu` there too.
- `--density` moves widths given in steps (`w-72`) too, not `max-w-md` and its like.
- Own colours are opaque sRGB. An `oklch()` outside sRGB is clipped.

## That nothing moves

Every example was measured in one browser page under the old and the new file, in light and dark: size, place, paddings,
borders, radii, shadows, fonts and colours of every element. All 369
examples, 19,905 elements, each in light and in dark: no difference. (A step of 0.26rem instead of 0.25rem, put in
on purpose, is seen at once.)
