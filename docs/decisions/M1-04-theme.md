# M1-04: the theme file (`moja_ui.css`)

Card M1-04, plan 5.6 and D7, plan inconsistency 7. Written on 19 Dec 2026.

## Decision

`priv/registry/theme/moja_ui.css` is the one stylesheet a host imports from its
`app.css`. It holds:

- shadcn/ui's **Neutral** new-york v4 values in `oklch`, light in `:root` and
  dark in `.dark, [data-theme="dark"]`. The values were read from
  `https://ui.shadcn.com/r/colors/neutral.json` (`cssVarsV4`) on the day.
- `--radius: 0.625rem` and the radius scale in `@theme inline`
  (`-xs` −6px, `-sm` −4px, `-md` −2px, `-lg` the radius, `-xl` +4px,
  `-2xl` +8px, which gives 4, 6, 8, 10, 14 and 18 px).
- mojaui's own tokens: `--success`, `--warning`, `--info` (each with a
  `-foreground`) and `--link` (`var(--primary)`).
- `@custom-variant dark` for `.dark` and `[data-theme=dark]`, and a small
  `@layer base`.

### Differences from shadcn's defaults

1. **Focus (D7).** shadcn's base layer is
   `* { @apply border-border outline-ring/50; }`. Here it is
   `* { border-color: var(--border); }` plus
   `:focus-visible { outline: 2px solid var(--ring); outline-offset: 2px; }`.
   The ring is at full opacity everywhere.
2. **Light `--ring` and `--sidebar-ring`** are `oklch(0.556 0 0)`, not
   shadcn's `oklch(0.708 0 0)`. At 0.708 the ring is 2.59:1 on white, under
   WCAG 2.2's 3:1 for a focus indicator (success criterion 1.4.11). At 0.556
   it is 4.73:1. The dark `--ring` was already `oklch(0.556 0 0)` in shadcn
   (4.18:1 on the dark background) and is unchanged.
3. **`--link` is repeated in the dark block.** A custom property that is
   defined as `var(--primary)` is resolved where it is declared, so a `.dark`
   subtree inside a light page would otherwise keep the light primary.

The dark block repeats every colour token (not `--radius`), so a dark subtree
resolves each one against its own values.

## Contrast of the status tokens

Computed with the WCAG 2.x relative-luminance formula from the `oklch` values
(converted through Oklab to linear sRGB, channels clamped to the sRGB gamut),
against `--background`: white in the light theme, `oklch(0.145 0 0)` in the
dark theme. The card's starting values all pass, so none was changed.

| Token | Light value | Light ratio | Dark value | Dark ratio |
|---|---|---|---|---|
| `--success` | `oklch(0.527 0.154 150.069)` | 4.94:1 | `oklch(0.723 0.219 149.579)` | 8.90:1 |
| `--warning` | `oklch(0.555 0.163 48.998)` | 5.05:1 | `oklch(0.828 0.189 84.429)` | 11.53:1 |
| `--info` | `oklch(0.546 0.245 262.881)` | 5.26:1 | `oklch(0.707 0.165 254.624)` | 7.51:1 |
| `--link` (`--primary`) | `oklch(0.205 0 0)` | 17.91:1 | `oklch(0.922 0 0)` | 15.72:1 |

All are at or above 4.5:1. The foregrounds on a filled status are also above
4.5:1: light `oklch(0.985 0 0)` on success 4.73:1, warning 4.84:1, info 5.03:1;
dark `oklch(0.145 0 0)` on success 8.90:1, warning 11.53:1, info 7.51:1. (The
plan still keeps `--warning` and `--info` for text and dots only.)

The light `--info` has chroma 0.245, which may fall outside the sRGB gamut at
that lightness, so the browser may map it; the ratio above is for the colour
clamped to sRGB. Re-check it in a browser if the value is ever changed.

## How to check it again

- `mix test test/moja_ui/theme_test.exs`. It parses the file and checks that
  every token is defined once in each block, that every `--color-*` points at
  a defined token, the radius scale in pixels, `--ring`, and the absence of
  the 50% ring and of hex colours. It was seen to fail when a dark token was
  deleted and when the light ring was set back to 0.708.
- Tailwind v4.3.0 compiles the file with `@import "tailwindcss"`; the utilities
  `bg-success`, `text-link`, `rounded-xs` to `rounded-2xl` and
  `dark:bg-card` resolve to the expected variables.
