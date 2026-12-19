# Q1: the light `--muted-foreground` is `oklch(0.54 0 0)`, not shadcn's `oklch(0.556 0 0)`

User decision Q1, batch 2 merge. Written on 19 Dec 2026.

## Decision

The light theme's `--muted-foreground` in `priv/registry/theme/moja_ui.css` is
`oklch(0.54 0 0)`. shadcn/ui's neutral new-york v4 value is `oklch(0.556 0 0)`.
The dark theme keeps shadcn's `oklch(0.708 0 0)` unchanged.

Why: text in `text-muted-foreground` often sits on `bg-muted` (the avatar
fallback and group count, the `kbd`, the tabs list). At shadcn's value the
light pair is 4.34:1 — under WCAG's 4.5:1 for small text, and axe's
`color-contrast` rule reports it. At `0.54` the pair is 4.64:1, and the same
text on `--background` is 5.06:1. Measured with the WCAG relative-luminance
formula on the oklch values; a `theme_test` case pins the token.

M2-04 had already met the problem: it used `text-foreground/60` on the avatar
fallback, the avatar group count and the `kbd` to buy contrast. With the token
fixed, all three are back on the registry's `text-muted-foreground`; the
shadcn class strings are unchanged again.

## What the change looks like

Muted text in the light theme is a touch darker — the difference between
`oklch(0.556 0 0)` and `oklch(0.54 0 0)` reads as the same grey. This is the
third visible difference from shadcn's defaults, after D7 (the focus ring) and
the light `--ring` (M1-04, plan inconsistency 7).

## If shadcn changes

If the registry item raises its muted-foreground contrast past 4.5:1 on
`--muted`, this decision can be dropped and shadcn's value restored.
