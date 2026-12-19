# M1-12: the tooltip arrow is `rounded-xs`, not `rounded-[2px]`

Card M1-12, plan 5.6 and 12, plan inconsistency 8. Written on 19 Dec 2026.

## Decision

The tooltip arrow uses `rounded-xs` (4 px at `--radius: 0.625rem`) where the
shadcn/ui new-york v4 registry item `tooltip` has `rounded-[2px]`. Every other
class on the arrow is the registry's (`size-2.5 rotate-45 bg-foreground
fill-foreground`, `z-50`).

Why: `mix moja_ui.lint` forbids an arbitrary radius (`radius-arbitrary`), and
plan 5.6 says the registry wins. Both cannot hold, so the nearest token is used
and the change is recorded here. The lint stays without exceptions or a per-line
allowance. `CONVENTIONS.md` ("Shapes") already says to do this.

Decided by the card (supervisor, plan inconsistency 8); accepted here.

## What the change looks like

The arrow is a 10 px square turned 45 degrees, half of it hidden behind the
bubble. Only the tip shows, so only the tip's rounding matters. A rounded corner
of radius `r` on a square pulls the tip back by `r * (sqrt(2) - 1)`:

| Radius | Tip pulled back |
|---|---|
| 2 px (registry) | 0.83 px |
| 4 px (`rounded-xs`) | 1.66 px |

So MojaUI's tip is about 0.8 px shorter and a little rounder than shadcn's. The
box of the arrow is the same, so nothing else moves.

Screenshot comparison, made on the day with Chromium at 6x, the real registry
item (Radix, `top` side, `sideOffset` 0) above, MojaUI's tooltip below, both on
white, cropped to the arrow:

- Radix: a clearly pointed tip with a slight rounding.
- MojaUI: the same triangle with a visibly rounder tip.

The difference is visible only when zoomed in; at 1x the two read the same.

## Geometry, measured against the registry item

The registry item was rendered with the real Radix Tooltip (`@radix-ui/react-tooltip`
1.x, React 19) and Tailwind 4 in a scratch page, with the item's class strings
unchanged, and measured in Chromium. MojaUI's `top` tooltip was measured the same
way on `/examples/tooltip/basic`.

| Measure (side `top`) | Registry (Radix) | MojaUI |
|---|---|---|
| Bubble height (`py-1.5`, `text-xs`) | 28 px | 28 px |
| Bubble width, text "Add to library" | 100.3 px | 100.3 px |
| Gap, bubble's edge to the trigger | 10 px | 10 px |
| Bubble centred on the trigger | yes (±0.3 px) | yes (±0.3 px) |
| Arrow's centre against the bubble's edge | 2 px inside | 2 px inside |

The gap is 10 px because Radix adds the arrow's measured height (the arrow is
`size-2.5`, 10 px) to `sideOffset` (0), whereas UI SDK's `side-offset` is the
whole gap. `tooltip_content` therefore sends `side-offset = side_offset + 10`, so
the attribute that people set (`side_offset`, default 0) means what shadcn's
`sideOffset` means. The same holds on the other three sides. The Playwright test
`e2e/tests/tooltip.spec.ts` asserts the gap, the centring and the arrow's place on
every side, in three engines.

## Other differences from the registry item

- **No `tw-animate-css`.** The registry's `animate-in`, `fade-in-0`,
  `zoom-in-95`, `slide-in-from-*-2` and `data-[state=closed]:animate-out` need a
  plugin the host does not have. The bubble fades and scales from 95% with UI SDK's
  `data-starting-style` and `data-ending-style` (150 ms, off for
  `prefers-reduced-motion` and for a tooltip that opens at once). The 8 px slide
  is not reproduced.
- **UI SDK's popover is not Radix's portal.** The bubble sits in the top layer
  (`popover="manual"`), so `z-50` has no work to do there; it is kept as the
  registry has it. UA popover styles are reset with `m-0 border-0`.
- **The arrow is placed with classes.** UI SDK writes `position: absolute` and
  the position along the edge (`left` or `top`) on `ui-tooltip-arrow`; the classes
  put it on the edge that faces the trigger from `data-side` (`top-full` and so
  on, with a 50% + 2 px translate). They use physical `left-full` and `right-full`
  on purpose: `data-side` is where the bubble landed, in physical terms, so a
  logical `start-full` would point the wrong way in `dir="rtl"`.
- **Touch.** A tap on a plain tooltip's trigger only presses it, so a tooltip
  shows nothing on a touch screen (UI SDK, `toggleable` is not used). The
  moduledoc says never to put the only copy of something in a tooltip.

## Check it again

1. `cd e2e && E2E_PORT=<port> npx playwright test tests/tooltip.spec.ts` (the
   `shapes` tests read the computed radii, sizes and positions).
2. `mix moja_ui.lint priv/registry/components/tooltip.ex priv/registry/examples/tooltip`
   exits 0 with `rounded-xs` and fails if `rounded-[2px]` is put back.
3. To compare with the registry item again: fetch
   `https://ui.shadcn.com/r/styles/new-york-v4/tooltip.json`, render its class
   strings with Radix on a scratch page, and measure as above.
