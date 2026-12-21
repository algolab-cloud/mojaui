# Changelog

## Unreleased

The Phase 2 and Phase 3 gates: 81 registry entries, 18 widgets, 281 examples.

- Components: every class A, B and C component of the plan, the chat set, the data
  components (data-table, toolbar, filter-chip, date-range-filter, list-state,
  panel, data-list, segmented, stat, bar-list, meter, funnel-chart, time-chart,
  trace) and the ECharts adapter with its gallery.
- Renamed: `pagination_link` takes `current` (was `is_active`), and so does
  `data_list_item` (was `active`).
- `table` takes `label`, which lets the keyboard scroll a wide table.
- `date_range_filter` takes a JS command for `on_change` and global attributes, and
  no longer sends an event without its values after a lost connection.
- The toolbar's window closes with "Show results", and its filters wrap on a narrow
  screen. A pie is whole from its first draw. The bars of a list line up.
- `mix moja_ui.registry.build` lists every clash between translations at once, and
  refuses a text missing from the English part and gettext contexts.
- `install-check.sh --all` runs every example on the installed components.
- `select` and `combobox` take an option with an empty value (`{"All", ""}`): it shows its label and
  the form sends `""`. An error no longer mounts the select again, so the focus stays;
  it takes `aria-invalid` and `aria-describedby` as `<.field>` passes them.
- `calendar` and `date_picker` take `caption="dropdown"`: the month and the year are two
  lists, for a date years away such as a birthday.
- A widget's code is loaded only once the page holds one of its elements, also one a
  patch brings later, so an app that splits its bundle (`--splitting --format=esm`)
  downloads only what a page uses. A failed download is tried three times more;
  then the window gets `moja:load-error` with the widget's name.
- `window.__mojaUI.preload("dialog")` fetches a widget's code before the page holds one,
  for instance when the page is idle; a failure is silent.
- The widgets no longer share one chunk with the parts of menu, select and combobox.
  On its own, split and gzipped: dialog 91 kB (was 123), drawer 93 (125), calendar 53
  (129), tabs 49 (121), select 109 (122), menu 113 (124).
- All widgets in one bundle are 161.1 kB gzipped; a test keeps them under 180.
- The content of dropdown_menu, context_menu, menubar and tooltip is `hidden` until its
  element is defined, as popover's was. Before, a menu's items took room on the page for
  a moment after each full load and pushed the layout down.
- The outline of an unchosen checkbox and radio, and the track of a switch that is off,
  have at least 3:1 against the page (WCAG 1.4.11): `border-muted-foreground` and
  `bg-muted-foreground/80` in place of shadcn's `input`, which gave 1.26:1.

Re-copy: pagination, data_list, table, toolbar, date_range_filter, chart, bar_list,
time_chart, segmented, bubble, select, calendar, date_picker, dropdown_menu,
context_menu, menubar, tooltip, checkbox, radio_group, switch.

## 0.1.0-alpha.1 (Phase 1 gate; a tag in the private repository, not on Hex)

The core, the installer and six components taken all the way through.

- Core: `MojaUI.cn/1`, `MojaUI.Component`, `MojaUI.JS`, `MojaUI.Test`, the UI SDK
  layer (`sdk_root`, `runtime.js`, one JS build shipped in `priv/static/moja_ui`),
  the registry and `mix moja_ui.registry.build`, the theme (`moja_ui.css`), and
  `mix moja_ui.lint`.
- Installer: `mix moja_ui.init`, `add`, `list`, `diff`, `update` and `doctor`.
  `add` takes a dashed name for a snake-case one (`dropdown-menu`), and names the
  `priv/gettext/<locale>` folder to create when the components are translated
  into a locale the app does not have yet.
- Components: button; input with field and label; select; dropdown-menu; dialog;
  tooltip; and icon (Lucide), which they use. English and Kiswahili text.
- Docs app with a page per component, in English and Kiswahili, light and dark.
- Tests: core and component tests (ExUnit), the UI SDK contract (Node),
  behaviour in Chromium, WebKit and Firefox (Playwright), screenshot baselines for
  every example of the six (light and dark, 1440 and 390 px), and the fresh-install
  check (`scripts/install-check.sh`).
- The phase 0 proof apps are removed; their decision records stay in
  `docs/decisions/`.

Re-copy: none (first release).
