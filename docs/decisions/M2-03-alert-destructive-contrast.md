# M2-03: the destructive alert's description is `text-destructive`, not `text-destructive/90`

Card M2-03. Written on 19 Dec 2026.

## Decision

The shadcn/ui new-york v4 registry item `alert` has, in its `destructive`
variant, `*:data-[slot=alert-description]:text-destructive/90`. MojaUI's alert
has `*:data-[slot=alert-description]:text-destructive`: the same selector, at
full strength. Every other class of the alert is the registry's.

Why: the card asks for no serious or critical axe finding in either theme, and
the registry's class fails it. In the light theme the description's text is
`--destructive` (`oklch(0.577 0.245 27.325)`, about 4.76:1 on the white card)
mixed to 90 % over the card, and axe's `color-contrast` rule reports the
description's `p` and `li` text (14 px, so 4.5:1 is needed) as a serious
finding in Chromium and Firefox. At full strength the text is 4.76:1 in the
light theme and about 6.2:1 in the dark one, and the rule passes.

## What the change looks like

The description of a destructive alert is a shade stronger than shadcn's: the
same red as the title, where shadcn's is a little softer. Nothing else moves.
Title, icon, border and the default variant are unchanged.

## If shadcn changes

When the registry item changes its alert, `mix moja_ui.diff` on a host shows the
difference. Drop this decision if the registry's colours meet 4.5:1 on the
light card, and say so here.
