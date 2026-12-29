# M5-07: movement on hover

Written on 29 Dec 2026. It changes one line of M5-02 and M5-03: "nothing on hover".

## Decision

Nothing moves on hover unless the host asks for it with the option `hover`. It is `none`
everywhere by default, and then the markup is as it was.

| Value | What happens | Where |
|---|---|---|
| `lift` | goes up 4 px (2 px for a row or a link) with a stronger shadow | `card`, `item`, `navigation_menu_link` |
| `light` | a soft light follows the pointer | `card` |
| `grow` | grows by 6% | `avatar`, `badge` as a link, `icon_tile`, `carousel_thumbnail`, the figure of `stat` |
| `tilt` | the icon turns a little | `icon_tile` |
| `nudge`, `nudge-back` | the arrow goes 3 px along the line, or back | `button`; `nudge` also in `item`, `navigation_menu_link` |
| `spread` | the parts move apart | `avatar_group`, the `stack` of `empty_media` |
| `dim` | the other bars step back | `bar_list`, `time_chart` |

**One switch in the theme.** The option writes `data-hover`. The theme sets `--on` to
`min(var(--motion), 1)` for the pointer and for the keyboard, and every distance is
multiplied by it. So `--motion: 0` and reduced motion stop all of it at once, and there is
one place that says who may move. Classes in each component would have repeated the media
query, the focus and the motion switch a dozen times.

**The place that answers stays still.** A card that goes up leaves the pointer behind at
its lower edge, falls back and goes up again. A clear strip as high as the lift fills that
gap while it is raised. The other looks grow or move a part inside.

**What is inside a link follows the link.** A tile, an avatar or a badge in a link or a
button moves with that, and a tile also with its card or row, so the host writes no
`group` class.

**A light needs a script.** CSS cannot read the pointer. `card hover="light"` has a small
colocated hook and so needs an `id`; every other card has neither. The hook listens on one
card and sets two variables, once a frame. For the keyboard the light stands at the top.

**`dim` fades bars and not words,** so everything stays readable.

## Limits

- `lift` needs its lower edge: a card with `overflow-hidden` cuts the strip off and can
  flicker there. Clip the picture and not the card.
- `spread` goes over what stands after the group. Leave room there.
- An app with an older copy of `moja_ui.css` stands still.
- With `--motion: 0` the shadow of `lift` and the fade of `dim` still change, at once: they
  are light and not movement.

## Not done

- Cards that turn in space, magnets and trails. They make text hard to read or run away
  from the pointer.
- `hover` on `kbd`, `table_row` and plain badges: they are not pressed.
