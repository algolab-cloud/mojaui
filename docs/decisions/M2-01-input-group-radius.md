# M2-01: input group buttons are `rounded-xs`, not `rounded-[calc(var(--radius)-5px)]`

Card M2-01, plan 5.6. Written on 19 Dec 2026.

## Decision

The `xs` and `icon-xs` sizes of `input_group_button` use `rounded-xs` (4 px
at `--radius: 0.625rem`) where the shadcn/ui new-york v4 registry item
`input-group` has `rounded-[calc(var(--radius)-5px)]` (5 px at the same radius).
Every other class is the registry's; the `sm` and `icon-sm` sizes keep their
`rounded-md`.

Why: `mix moja_ui.lint` forbids an arbitrary radius (`radius-arbitrary`), and
plan 5.6 says the registry wins. Both cannot hold, so the nearest token is used
and the change is recorded here, as `CONVENTIONS.md` ("Shapes") says. The lint
stays without exceptions. `rounded-xs` (4 px) and `rounded-sm` (6 px) are both
1 px from 5 px; the smaller one is used because the button sits inside the
group's 8 px corner, where a tighter inner curve is the safer side.

## What the change looks like

The small buttons' corners are 1 px tighter than shadcn's. Nothing else moves: the
box of the button is the same. At 1x the two read the same.

## Check it again

1. `cd e2e && E2E_PORT=<port> npx playwright test tests/input_group.spec.ts`.
2. `mix moja_ui.lint priv/registry/components/input_group.ex` exits 0 with
   `rounded-xs` and fails if the arbitrary radius is put back.
3. To compare with the registry item: fetch
   `https://ui.shadcn.com/r/styles/new-york-v4/input-group.json` and read the
   `InputGroupButton` class string.
