// Focus across months, shared by the calendar and date picker entries. Not an
// entry: it imports nothing from UI SDK.
//
// A key that leaves the month on show makes UI SDK draw the next one. A week
// both months hold keeps its row, but the row moves to its new place with the
// focused day in it. Chromium takes focus from an element that is moved, UI SDK
// takes that for the person leaving, and focus is lost to the page. So once the
// key is dealt with, the day it asked for gets focus, unless focus is somewhere.
// Keys can come faster than that: only the last one counts.

const KEY = "__mojaCalendarFocus";

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  const doc = win.document;
  let last = null;
  win.addEventListener(
    "focusedchange",
    (e) => {
      const calendar = e.target;
      if (calendar?.localName !== "ui-calendar") return;
      if (e.detail?.reason !== "list-navigation") return;
      const day = e.detail.value;
      last = e;
      win.setTimeout(() => {
        if (e !== last || e.defaultPrevented || !calendar.isConnected) return;
        if (doc.activeElement && doc.activeElement !== doc.body) return;
        calendar.api?.focus(day);
      });
    },
    true,
  );
}

if (typeof window !== "undefined") install(window);
