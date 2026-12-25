# Browser support

| Browser | From version | Released |
|---|---|---|
| Chrome and Edge | 114 | May 2023 |
| Safari, on Mac and iPhone | 17 | September 2023 |
| Firefox | 125 | April 2024 |

`mix moja_ui.doctor` prints the same list.

## Why these

Menus, lists and tooltips lie above everything else on the page. MojaUI leaves that to the browser's Popover API, in place of a script that counts layers. Fields such as select and date picker take part in a form through `ElementInternals`. Firefox was the last to have the Popover API, in version 125.

## In an older browser

Markup and colours need a browser that knows Tailwind 4, which starts at Chrome 111, Safari 16.4 and Firefox 128. In a browser between the two lists, pages look right but menus and dialogs may not open. For people on such a browser use [native_select](/components/native_select) in place of select, and plain links in place of a menu.

Firefox is the case where Tailwind asks for more than we do. If you support versions 125 to 127, look at your pages there.

## Without JavaScript

LiveView needs JavaScript, and so do menus, dialogs and the other widgets. Components without JavaScript are plain HTML: an accordion opens, a native select and a checkbox can be used, and cards and tables can be read. That is enough for a page made by a controller that people only read.

## On a phone

The components fit a width of 390 px, and most work below that. Tables become cards, and the sidebar becomes a sheet that slides in. Lists and menus can be scrolled with a finger.

## What we test with

Chromium, WebKit and Firefox, in the versions Playwright ships. These are recent ones. The oldest versions in the table follow from what the code needs, and are not part of each test run.
