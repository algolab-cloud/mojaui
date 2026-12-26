// The focus on its way to a day of another month, shared by the calendar and date
// picker entries. Not an entry: it imports nothing from UI SDK.
//
// A key on a day may show the next month, and UI SDK focuses the new day once it is
// there. The day that was left often still shows, in the week that both months have:
// its row moves up, or it can no longer take the focus, and Chromium then takes the
// focus from it. UI SDK hears that as the person leaving the calendar and stops
// waiting for the new day. That one report is not theirs, so it goes no further.

const KEY = "__mojaCalendarFocus";
const DAY = "ui-calendar-day";
const MOVES = /^(Arrow(Up|Down|Left|Right)|Page(Up|Down)|Home|End)$/;
// The new day is there within a frame or two. After that, a blur is a blur.
const WAIT = 500;

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;

  // The day a key has just been pressed on, until the focus lands somewhere.
  let left = null;
  let timer;
  const forget = () => {
    left = null;
    clearTimeout(timer);
  };

  // On the window: before UI SDK's own listeners, which are on the document.
  win.addEventListener(
    "keydown",
    (event) => {
      forget();
      const day = event.target?.closest?.(DAY);
      if (!day || !MOVES.test(event.key)) return;
      left = day;
      timer = setTimeout(forget, WAIT);
    },
    true,
  );
  win.addEventListener("pointerdown", forget, true);
  win.addEventListener("focusin", forget, true);
  win.addEventListener(
    "focusout",
    (event) => {
      if (left && event.target === left && !event.relatedTarget)
        event.stopImmediatePropagation();
    },
    true,
  );
}

if (typeof window !== "undefined") install(window);
