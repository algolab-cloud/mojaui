# M5-03: movement in more places, and options to go with it

Written on 29 Dec 2026. It builds on M5-02: one switch, no animation library, nothing on hover.

## Decision

**Popups, dialogs, menus and the sidebar take their length from `--motion`.** They had lengths of their
own (100 to 200 ms), so the switch did not reach them. `select` and `combobox` had no movement and now
open as a `popover` does. A `sheet` and a `drawer` are moved by UI SDK with a spring: they follow the
system's setting for less motion, not `--motion`.

**The mark of a chosen tab slides.** `tabs`, `nav_tabs` and `segmented_tabs` draw one box in the list's
`::before`, tied to the chosen tab with CSS anchors (`anchor-name`, `anchor-scope`), in the theme's
block `[data-slide]`. No script measures anything. A browser without `anchor-scope` draws the mark on
each tab, as before.

**`accordion` and `collapsible` open over their height**, with `::details-content` and
`interpolate-size`. A browser without them shows the section at once.

**A bar fills from nothing only when asked** (`animate` on `progress`, `meter`, `bar_list`): it would run on
each page load. A change of the value always moves. The same holds for `alert animate` and
`stat animate`. M5-02 refused an alert that fades in for that reason; as an option, off by default,
it is for an alert that arrives later.

**`animated_number`, new.** Each digit is a column of ten, moved with `translate`. The digits have ids counted
from the right, so LiveView keeps the element of a digit that stays. The text for a screen reader is the
whole number, once.

**A theme chooses its movement**: `standard`, `none`, `quick` or `slow`. The code of a theme with another
movement than the standard one starts with `b`; an older version answers that the code is newer than it
is. Codes that start with `a` are as they were.

**Tailwind's default length is `--motion-fast`** (`--default-transition-duration`): 150 ms as before, and every
colour change in a component and in the app's own markup stops with the switch.

**`swap`, new,** is what `button` does with its states, for any content.

**`copy_button` and `hold_button`, new.** A hold is a guard against a slip. Assistive technology that sends a
plain click cannot hold, so it confirms with a second click within five seconds. The fill shows the time
that is left, so it does not follow `--motion`.

**No blur in `button`.** The labels of its states changed with `blur-xs`. In WebKit without a graphics card that
froze the page for up to three seconds. They now change size a little instead.

## Options added

- `badge`: `dot` (`none`, `still`, `pulse`).
- `switch`: size `lg`, `on_icon` and `off_icon`. The thumb stretches while it is pressed.
- `progress`: `size`, `tone`, `animate`. `meter`: `size`, `animate`. `bar_list`: `animate`.
- `skeleton`: `animation` (`pulse`, `wave`, `none`).
- `accordion`: `variant` (`line`, `separate`); `accordion_trigger`: `icon` (`chevron`, `plus`, `none`).
- `rating`: `icon`. `alert`: `dismissible`, `on_dismiss`, `animate`. `stat`: `animate`.

## How to check it again

`e2e/tests/{tabs,collapsible,accordion,progress,animated_number,alert}.spec.ts`, and
`test/moja_ui/theme_preset_test.exs` for the codes.
