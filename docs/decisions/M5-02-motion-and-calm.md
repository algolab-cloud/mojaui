# M5-02: movement, and a calm default

Written on 27 Dec 2026.

## Decision

**One switch.** `--motion` in `moja_ui.css` is 1. Three lengths come from it: `--motion-fast`
(150 ms), `--motion-base` (240 ms) and `--motion-slow` (400 ms), and `--press`, the size of a
pressed button (0.97). The one curve is `ease-enter`: a fast start and a soft end, no bounce. Under
`prefers-reduced-motion` the theme sets `--motion` to 0, so a component needs no
`motion-reduce:` of its own for them.

**No animation library.** Movement is CSS transitions on state the server or the browser
already sets, and the browser's own `animate()` in a hook. A LiveView patch changes an attribute;
the transition does the rest, and nothing waits for a script.

**What moves now**

- `button`: a press makes it smaller. Not inside the trigger of a menu, popover, tooltip or hover card (the popup is
  placed beside it, and would be measured against the smaller size), in a `button_group`, or as a
  `link`: the theme sets `--press` to 1 there.
- `button` has `state`: `idle`, `loading`, `success`, `error`. All four labels are in one grid cell,
  so the width is that of the longest and never changes. Hidden ones are `visibility: hidden`,
  so they are in no accessible name.
- `checkbox`: the tick is drawn.
- `sonner`: a toast slides in from its edge, and the others glide to make room.
- `time_chart`: a column moves to its new height when the data changes. `chart` takes 400 ms.

**Quieter for everyone.** The lines and tints of the soft `badge` and `alert` are fainter. A toast's mark
is filled, and its action is `secondary`. The box and crosshair of a `chart` tooltip follow
the theme's corners and shadows.

**Calm is a theme style, and the default.** `moja_ui.css` ships with its values, and
`%MojaUI.Theme{}` starts from it. shadcn/ui's new-york v4 is the style "Standard", one command
away: `mix moja_ui.theme a1HvWXNBcL`. Calm stays ninth in the catalogue, because saved codes count
positions; the theme builder shows it first. The colours are the same in both. Calm has faint translucent lines, hardly any shadow and softer corners. A style may now
carry `lines` (`border` and `input` for each mode). Every base, accent and menu with it passes
the contrast rules (`test/moja_ui/theme_catalog_test.exs`).

**Apps that have mojaui keep their look.** Nothing writes to their `moja_ui.css` by itself.
`mix moja_ui.theme` knows the values that shipped before, so it does not take them for edits.

## Not taken over

- Pill buttons. Corners follow `--radius`; the style "Round" of the theme builder has rounder ones.
- Movement on hover, ripples, sounds, magnets and tilting.
- An alert that fades in. `@starting-style` would also run on the first page load.

## How to check it again

`e2e/tests/{button,checkbox,sonner}.spec.ts`: the press, the states and their width, the glide, and that
each is still under reduced motion. `test/moja_ui/theme_test.exs` for the tokens.
