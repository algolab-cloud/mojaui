# M5-05: moving things in a page that the server draws

Written on 29 Dec 2026. M5-01 left dragging out until there was a proof that a drag survives a
LiveView patch. `sortable`, `kanban` and `event_calendar` are that proof.

## Decision

**Nothing is taken from its place in the page while it is held.** The usual way, moving the
element while dragging, fights with LiveView: a patch puts it back, and the two lists of children
no longer agree. Here the order in the page is always the server's.

**`sortable` and `kanban` have one script**, the hook of `move_area/1` in `sortable.ex`. A board is
two kinds of list in one area: a row of columns, and the cards of each. A list says what it takes
with `list_attrs/2`, an item with `item_attrs/3`; the script knows nothing of boards.

- The held item stays where it is, invisible and without size, so it keeps the focus and the
  pointer. A bare copy of it (no ids, names or events, inert) takes part in the layout at the new place.
- `beforeUpdate` takes the copy out, LiveView patches a page it knows, and `updated` puts it back
  between the same neighbours. All of it is in one task, so it is never seen.
- The copy in the hand is in a layer with `phx-update="ignore"` and `popover="manual"`: in the top
  layer no column cuts it off, and a dialog does not cover it.
- Other items slide with the Web Animations API, from where they were to where they are (FLIP). An
  animation is no attribute, so a patch cannot take it off. The length and the curve are read from
  an element with `duration-(--motion-base) ease-enter`, so the theme's one switch holds.
- What the server changes by itself slides in the same way.

**The server decides, and says no by doing nothing.** Letting go sends one event. The copy waits
until LiveView takes `data-phx-ref-src` off the wrapper, which it does once the answer is on the page.
Then the page's order is read: the same as asked is "moved", any other is "was not moved", and
the item glides to where it is. A limit of a column is checked in the browser as a courtesy only.

**Keys do all that a pointer does**: `Space` picks up, arrows move, `Space` puts down, `Escape` puts
back. It is a button on each item, also when the whole item is the grip. Each step is said in a
live region. Assistive technology that sends a plain click picks up and puts down with it.

**A finger holds a whole item for 220 ms** before it is lifted, so that a list still scrolls. A grip
lifts at once.

**`event_calendar` has a script of its own.** Its places are times, not an order: nothing makes room and
nothing slides. It shares the principle and not the code: a copy and a box for the new time in an
ignored layer, the event itself faint by an animation. By keys, `Shift` with an arrow moves an
event one step, each a complete change; there is nothing to pick up.

## Not done

- Streams. A stream keeps no list on the server, and an order needs one.
- Moving an item from one `sortable` to another, or several at once. Lists of one kind in one
  `move_area/1` can do the first, as the board does.
- A drag does not go on after the connection is lost: the item goes back.
- Changing the length of an event by its edge.

## How to check it again

`e2e/tests/{sortable,kanban,event_calendar}.spec.ts`; the tests named "survives patches" and "stays in
the hand" hold something while the server changes the page. `docs/test/components/` has the same names.
