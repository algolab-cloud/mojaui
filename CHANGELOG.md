# Changelog

## Unreleased

144 registry entries (92 components, 32 blocks, 19 patterns, 1 page), 19 widgets, 857 examples.

### Fixed

- Calendar and date picker: a key that moves to another month keeps the focus in Chromium, also
  when the day that was left still shows there.

### The docs site

- A new frame: a header with a search (Cmd or Ctrl K) over guides, components and blocks in
  both languages, a navigation of components from A to Z, "On this page", previous and next,
  and a menu with everything on a phone. `/components` lists them all.
- The code of an example is coloured on the server, folded under its preview, and written as
  it goes into an application. Installation has a Command and a Manual tab.
- Every page is also Markdown at `<path>.md`, and there are `/llms.txt` and `/sitemap.xml`.
- Search, `/sitemap.xml` and `/llms.txt` hold every page: guides, components, blocks, charts,
  whole pages, themes and colours. A test walks every link of the site in both languages.
- The site has a font of its own, Inter, served by the site itself. Components do not need it.
- The theme builder shows fonts in groups, each name in its own letters.
- The theme builder's preview starts light or dark as the site is.
- A phone gets a small picture of the wall on the home page, and code there never runs under a copy button.
- On a phone `/blocks` is a list of pictures, light or dark as the page is, each leading to its block.
- The chart library is a file of its own, fetched when a chart comes near the screen: a page
  without one carries about half the JavaScript.
- The whole site can be files: `mix moja_ui.docs.export`, and `scripts/pages-release.sh` for the
  export with its checks (`docs/decisions/P1-01-static-site.md`).
- One `<main>` on every page of the gallery and the examples, and no two landmarks of one name.
- `/components/chart` shows nine charts and leads to the gallery at `/charts/area`.
- `priv/registry/docs/<name>.usage.md` and `<name>.usage.sw.md` add a guide to a component's
  page; an example may have a `description/0`, and `full?/0` for a preview with no padding.

### Blocks

- Twenty more blocks. Sidebars: `sidebar_submenus`, `sidebar_dropdown`, `sidebar_teams`,
  `sidebar_files`, `sidebar_raised`, `sidebar_topbar`, `sidebar_both` and `sidebar_dialog`.
  Signing in and up: `sign_in_card`, `sign_in_muted`, `sign_in_email`, `sign_in_code`,
  `sign_in_reset`, `sign_up_card`, `sign_up_muted` and `sign_up_email`. Pages:
  `dashboard_full`, `app_settings`, `app_inbox` and `app_welcome`.
- `sidebar_layout` takes `variant="inset"` and the slots `:head` and `:foot`; `sidebar_brand`
  and `page_path` are public. `sign_in_simple` and `sign_up_simple` take `providers_first`,
  and `sign_up_simple` takes `confirm`, for a second password field.
- Eighteen more icons in `icon`.
- `/blocks/app` in the gallery, and a list of each block's examples beside its preview.

### AI chat

- `prompt_input`, new: a field for writing to an assistant. Enter sends, it grows with the text,
  keeps the draft through a lost connection, and its send button stops the answer.
- Nineteen patterns, pages of examples to copy that are made of components: chain of thought,
  chat, checkpoint, confirmation, context, file tree, inline citation, model selector, plan,
  queue, reasoning, sources, stack trace, subagent, suggestion, task, terminal, test results
  and tool. A group "AI" in the menu and on `/components`.
- `/examples/chat`: a whole chat with a pretend assistant. Its answer goes on through a reload
  or a lost connection. The guide "AI chat" shows how it is made.
- `trace_step`: `icon` for the kind of step, and the status `skipped`.
- `message_scroller_content`: `announce={false}` for text that streams in.
- `message_scroller`: `anchor_turns` moves a new question to the top of the view, and its answer
  grows below it. A list that is not on the page yet when it loads is no longer a script error.
- Code in the AI examples has colours on this site. The code to copy says where they come from.
- `icon`: ten more names.
- `mix moja_ui.list` leaves out pages that install nothing; `mix moja_ui.add` with the name of
  one says what to add instead.

Re-copy: trace, message_scroller, icon.

### Examples and components, G to Z

- Every component from `hover_card` to `typography` has a usage page in both languages and more
  examples: sides, sizes, states, right to left.
- `timeline`: a day's heading shows once from the first paint, with no script and no inline
  style, so a strict content security policy does not stop it. Already installed: copy the
  timeline rule at the end of the new `moja_ui.css` into yours; without it every event shows
  its day.
- `message_scroller`: opens at the last message in Safari too, when rows were skipped while
  drawing.
- `pagination`: previous, next and page links keep an `aria-label` of your own.

Re-copy: timeline, message_scroller, pagination.

### Guides

- Twenty guides in English and Kiswahili: introduction, installation, commands, blocks,
  theming, dark mode, right to left, languages, forms, data table, charts, JavaScript and
  hooks, testing, accessibility, browser support, updating, the registry, AI tools, questions
  and answers, and a changelog in plain words. Their steps were run in fresh Phoenix apps. A
  guide shows a live example where a line says `<!-- example: component/name -->`.
- `mix moja_ui.init` works in the web app of an umbrella. Before, it wrote to
  `lib/shop_web_web` with the module `ShopWebWeb`.
- With a path dependency, `init` prints the link that esbuild needs whatever the folder is
  called. Before, it said nothing when the folder was already named `moja_ui`.
- `mix moja_ui.lint` without a path reads the folder that `moja_ui.json` names.
- The theme gives `html` the page's colour, so an app that still has daisyUI shows one colour
  below the body too. Already installed: copy the `html:root` rule into your
  `assets/css/moja_ui.css`.
- The help of `add`, `diff`, `list` and `update` names `--registry`.

### Themes

- `moja_ui.css` has tokens for space, border width, shadows, fonts and menus. As shipped, nothing
  looks different. The radius scale is a share of `--radius`, so `--radius: 0` now has no
  round corner anywhere.
- `mix moja_ui.init --preset CODE` starts an app with a theme; `mix moja_ui.theme CODE` changes
  the token values of an app that has one, shows the values you have edited, and keeps them.
- `MojaUI.Theme`: eight styles, eight base colours, 18 accents, 18 chart sets, 15 fonts, and own
  colours, in one short code. Every ready-made combination passes the contrast rules.
- An app with an older `moja_ui.css` lacks these tokens: `mix moja_ui.doctor` names them, and
  `mix moja_ui.theme` writes a full file beside yours.

### More in the components

- A text label is slightly rounded, no longer a pill: `badge` and the reactions of `bubble` have
  `rounded-sm` (6 px) in place of `rounded-full`, and follow `--radius`. `filter_chip`, the
  suggestions of `tags_input` and small counts have corners in proportion to their height. Avatars,
  radios, switches, dots, slider handles and progress tracks stay round. Already installed: nothing
  changes until you take the new files with `mix moja_ui.update`; then copy the `--radius-sm` line
  of `moja_ui.css` into yours, which stops at 8 px so a badge is no pill with large corners either.
  `class="rounded-full"` still makes one badge round.
- Fast presses all count: the server's answer to an older press no longer undoes a newer one
  (toggle group, select, combobox, calendar, date picker and every other widget with
  `on_change` or `on_open_change`). What the server says last is shown once nothing is pending.
- A choice the server refuses goes back: once a widget has seen the server keep one of its
  choices, an answer that changes nothing puts it back to the server's value. An app that handles
  `on_change` without keeping the value sees no change. `data-moja-controlled` on the component
  lets the server refuse the very first choice too. The fix is in the package's JavaScript:
  rebuild your bundle.
- `time_chart`: `title_tag`, the level of its heading.
- `mix moja_ui.lint`: `radius-pill`, a text label with `rounded-full` and side padding.
- `chart`: `window.loadEcharts`, a function that fetches the library when a page shows its first
  chart. Apps that set `window.echarts` themselves stay as they are.
- `sidebar_inset` has `tag`, and `sidebar_simple` `page_tag`: a `div` inside a layout with a
  `<main>` of its own. The pager of a `data_table` is named after its table.
- `calendar` and `date_picker`: a range or several days, months side by side, week numbers,
  booked days, a choice of month and year; ready-made periods, and a date with a time.
- `combobox`: groups, a clear button, items with more than text, the first match marked, and
  opened from a button.
- `drawer`: four sides, sizes, resting heights, a drawer in a drawer, and `desktop="dialog"`.
- `code_block`: lines that go on past the edge fade out there.
- `code_block`: `lines` with colours made on the server, marked and changed lines, a start line,
  wrap, "Show more", text that streams in, `:actions` and `:footer`. It has no border now, and
  its bar stands on the same grey as the code.
- `carousel`: `per_view`, `align`, `loop`, `value` and `autoplay`, which stops for the pointer,
  focus and reduced motion. `card`: `size="sm"`. Popups: `side`, `align` and `align_offset`.
- `funnel_chart`: a number is never cut; in a narrow box the texts stand in a list under the
  drawing. `class` now sets the height of the drawing alone.
- `slider`: a list as `value` gives a handle for each number, sent as `name[]`;
  `orientation="vertical"`.
- `marker_content`: `shimmer`, for work in progress. Already installed: copy the
  `moja-shimmer` block of `moja_ui.css` into yours. `trace`: the same shine on the title of a
  step that runs.
Re-copy: calendar, date_picker, combobox, drawer, code_block, carousel, card, funnel_chart,
slider, marker, trace, hover_card, context_menu, dropdown_menu, select, tooltip, icon, badge, bubble,
filter_chip, tags_input, toolbar, sidebar, time_chart, dashboard_simple, dashboard_full.

### Component pages

- A component or block page shows its live example right under the description; the
  install command, the other examples, the explanation, the class and script size, and
  the tables follow. Code samples in the explanations are code blocks, and pages fit a
  phone.
- `command` (also `command_dialog`): nothing moves when the script arrives. `tabs`: nothing
  moves, and `selected` on `tabs_content` shows that panel before the script.

### Batch 6: more components, and blocks

- Blocks: a block is a ready-made section of a screen built from components. It is an
  ordinary registry entry marked `"block": true`; `mix moja_ui.add` copies it with
  everything it uses, `mix moja_ui.list` and the docs list blocks apart.
- New blocks: `sign_in_simple`, `sign_in_split`, `sign_up_simple`, `sign_up_split`,
  `sidebar_simple`, `sidebar_grouped`, `sidebar_icons`, `sidebar_floating`,
  `sidebar_columns`, `sidebar_end`, `sidebar_calendar` and `dashboard_simple`.
- New for forms: `password_input` (show and hide, Caps Lock notice, a strength line whose
  level the server gives), `tags_input`, `rating`, `time_input`, `date_input` (typed by
  parts, with a calendar if wanted) and `phone_input` (country list, sent as E.164).
- New for files and sound: `file_upload` around a LiveView `allow_upload`, and
  `audio_player`.
- New for order and structure: `stepper`, `timeline` (also with a stream) and `tree`
  (class C: one or several choices, children loaded from the server).
- `icon` draws the icons these use: star, file-text, image, file-audio, play, pause,
  download, rotate-ccw and upload.
- `calendar` and `date_picker`: after a lost connection they show the day the server
  holds. Before, a day the server had forgotten stayed marked.
- `select`: until the script has come, the value or the placeholder stands at the start of
  the button, not in its middle. `calendar` keeps the room of its days, so the page under it
  does not move.
- `sidebar`: a count or an action beside a button with a `tooltip` sits in its own row.
- `chart`: a chart hidden, redrawn by a theme change and shown within one frame gets its
  size. Before, it could stay narrow.
- Rebuild your bundle: the calendar's fix after a lost connection is in the JavaScript of
  the package, not in a copy.
- All widgets in one bundle are now 170.9 kB gzipped (the limit stays 180).
- Browser tests: server ticks and pushed events are counted over long polling too.

Re-copy: icon, select, calendar, chart, sidebar.

### The Phase 2 and Phase 3 gates

81 registry entries, 18 widgets, 281 examples.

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

## 0.1.0-alpha.1 (Phase 1 gate; not on Hex)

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
