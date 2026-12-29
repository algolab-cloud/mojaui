# M5-01: frames, soft status colours and more looks for the table

Written on 27 Dec 2026.

## Decision

Some looks are adapted from the MIT part of ReUI (its public repository). Its paid blocks,
icons and templates are never a source: their licence forbids a component library.

- `card` has `variant`: `default`, `outline`, `muted` and `frame`. A frame is a muted tray
  whose `card_content` parts are raised panels. It is a variant and not a component of its
  own, because the parts are the same.
- `icon_tile` is new. A `solid` tile takes the tones `primary`, `success` and `destructive`.
- `badge` has `success`, `warning`, `info` and `destructive-soft`, and `alert` has
  `success`, `warning` and `info`. They were examples made with `class` before.
- `data_table` has `variant="frame"`, `size`, `striped`, `lines`, `scroll_class`, the slots
  `:toolbar` and `:detail`, and `foot` and `pinned` on a column. Still no JavaScript.

## Warning and info stay text and dot colours

A soft variant is a light tint (10 % in `badge`, 5 % in `alert`) under text in `--foreground`; only the icon and the line
have the status colour. So no text is ever drawn in, or on, full warning or info, and the
rule in CONVENTIONS.md 5.6 holds. ReUI fills badges with both; that is not taken over.

## Not done

- Resizing and dragging columns or rows. They need a script and a proof that a drag
  survives a LiveView patch.
- More than one pinned column. Each needs the width of those before it.

## How to check it again

`docs/test/components/{card,icon_tile,badge,alert,data_table}_test.exs`, and
`e2e/tests/{card,icon_tile,data_table}.spec.ts`, with axe on each new example in both themes.
