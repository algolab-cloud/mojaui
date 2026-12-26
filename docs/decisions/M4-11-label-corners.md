# M4-11: a text label is slightly rounded, never a pill

Written on 26 Dec 2026.

## Decision

A badge has `rounded-sm` (6 px at `--radius: 0.625rem`) where the shadcn/ui
new-york v4 registry item has `rounded-full`. So have the reactions of a
`bubble`, a `filter_chip` and its links, the suggestions of `tags_input` and the
count beside a sidebar button. A count on a 16 px line (`toolbar`, `dashboard_full`)
has `rounded-xs`. Every other class is as it was.

What is round by nature stays round: avatars, radio buttons, switches, status dots,
slider handles, progress tracks, spinners, the numbered steps of a `stepper`, the
markers of a `timeline` and the arrows of a `carousel`.

Why: buttons, fields and cards have corners that follow `--radius`. A label that is
always round stands apart from them and does not follow the theme.

`--radius-sm` stops at 8 px, as `--radius-xs` stops at 5 px (M4-09). Without a limit
the style "Round" (`--radius: 1.375rem`) gives 13 px, and a badge 22 px high is a pill
again. With the default, and with every choice of corners up to 0.8rem, nothing changes.

## How to check it again

- `e2e/tests/badge.spec.ts`: 6 px by default, 0 at `--radius: 0`, at most 8 px at 1.375rem.
- `e2e/tests/every_example.spec.ts` looks for a text label with round ends in every
  example, with the default corners and with the largest ones; `e2e/tests/labels.spec.ts`
  does the same on the pages of the docs site.
