# Changelog

## Unreleased

165 registry entries (113 components, 32 blocks, 19 patterns, 1 page), 21 widgets, 1101 examples.

### Go and htmx

- `go/`, new: all components for a Go server, with templ and htmx in the place of LiveView. They write the same HTML,
  and use the same widgets, scripts, stylesheet and texts; a test compares every example. `templ` is the only module it
  needs. The guide "Go and htmx" starts from an empty folder.
- The docs site shows both: on a component page, a chart or a block, choose LiveView or Go for the code of the examples,
  the installation and the reference.

### An emoji picker

- `emoji_picker`, new: all emoji of Unicode 18 with search in English and Kiswahili, groups, skin tones, those used
  last and your own pictures, drawn by the device and with no picture from another site. `emoji_button` opens it in a
  popover and puts the emoji in a text field or a form, and `emoji_reactions` shows reactions with their counts.
  `moja_ui/emoji` is its data, fetched by the first one that shows. `icon`: ten names for its groups.

### An image cropper

- `image_cropper`, new: a picture is moved, zoomed, straightened, turned and flipped behind a frame, by pointer, two
  fingers, wheel or keys, and only that part is uploaded, through a LiveView upload. Or it sends only the numbers,
  which `read/1` checks and `cropped_image` shows. `icon`: `crop`, `flip-horizontal-2` and `rotate-ccw-square`.

### A planning board

- `scheduler`, new: people, rooms or vehicles in rows and time across, for a day, a week, two weeks or a month.
  Bookings move to another time or row, get longer, and are drawn on free time, by pointer, touch or keys. What is
  not planned waits in a list and goes into a row and back. Rows have groups that fold, working hours, leave, room
  for several at a time, and show how much of them is booked. `move/2`, `free?/3` and `period/3` help the server.

### A text editor

- `rich_text` and `rich_text_content`, new: headings, lists, tasks, links, pictures (with a LiveView upload) and tables;
  a toolbar of your choice, on top or floating; `/` for the parts and `@` for people from a list or the server; a limit.
  `MojaUI.RichText` reads the document on the server, keeps only what is allowed, and writes text or safe HTML.
  Its editor is Tiptap (MIT), fetched by the first editor on a page. `icon`: 20 icons for its tools.

### Things to move, bigger tables, and charts with a look

- `sortable`, `kanban` and `event_calendar`, new: rows, tiles, nested items, cards and events move by pointer,
  touch or keys, with one event that the server may refuse.
- `event_calendar`: month, week, day, several days, agenda and lanes (a column for each person or room), chosen from
  a menu or with a key; settings that a person changes (`on_settings`); events with an icon, avatars or a badge,
  stretched at both ends; free time taken by dragging; "+N more" opens the rest. `class` sets the height.
  The title opens a month to go to a date, `loading` shows a skeleton, and a person can set the hours shown.
- `event_calendar`: events that repeat (`MojaUI.Repeat`, which the host can use for its own ranges) and `time_zone`.
- `gantt`, new: a schedule on a time line with links, milestones, summaries, planned against real dates, and
  changes by pointer, touch or keys. Its bar is the calendar's: Today, the scale as a menu, arrows, the period shown.
- `data_table`: groups with subtotals, rows under rows, pinned rows, a view that a person chooses, a filter row,
  typing in a cell with "Save" and "Discard", column widths, and more rows on scroll. It is now class B: rebuild
  your bundle. `MojaUI.TableQuery` keeps the state of all of it. A table that sets none of these is as before.
- `data_table`: long lists with `on_window`, which keeps only the rows near the view in the page; rows in another
  order with `on_order`, and columns with `columns_movable`, by pointer, touch or keys. `MojaUI.TableQuery`:
  `window/2`, `select/3`, `reorder/3` and `unsort`.
- `data_table`: an "Export" button with `on_export`, for an Excel or a CSV file of all the rows or the chosen ones.
  `MojaUI.TableExport`, new, makes the file without another package. `icon`: `file-spreadsheet`.
- `data_table`: a row that did not change is not sent again, when a box is ticked or a long list scrolls. A long list
  brings ten rows at a time, and leaves out rows that only fly past.
- Stripes, checks and grid lines (`chart`, `time_chart`, `gantt`, `color_picker`) are drawn in the right place in
  Firefox.
- `event_calendar` and `gantt`: in Safari the focus goes back to the button after its menu. `data_table`: Tab held
  down in a long list waits for the next rows and no longer leaves the table.
- `combobox`: pressed again while it still closes, it takes the focus and can be typed in. `kanban` and `sortable`: a card
  dropped on a full list stays where it was, and the focus stays with a card that somebody else moves.
- The website has a new home page: live tiles to play with, the large components, a theme to try, and questions.
  The list of components shows a picture of each new one.
- A link to the website shows a new picture, in English or Kiswahili, and the home page says in its title what it is.
- `MojaUI.CN`: a class list that was merged before is only looked up, which makes every component faster to render.
  `w-(--name)` and the like now replace an earlier value, and are replaced by a later one.
- `cell_chart`, new: a small line, bar, ring, change, score or shade inside a table cell.
- `spreadsheet`, new: cells to choose as a range, copy, paste, fill and undo.
- `color_picker`, `signature_pad`, `filter_builder`, `cascader`, `file_type` and `scroll_spy`, new.
- `chart`: `fill`, `stroke`, `glow` and `dots` for the whole chart or for one series, `reveal`, `highlight`,
  `trace`, `legend_shape`, `tooltip`, `background`, `brush`, `group`, `loading`, `on_select`, an unfinished last
  period (`pending`), heatmaps and flow charts. 47 new examples and a playground that writes the line to copy.
- **Movement on hover**, off by default: `hover` on `card`, `item`, `button`, `icon_tile`, `avatar`,
  `avatar_group`, `badge`, `stat`, `bar_list`, `time_chart`, `empty_media`, `carousel_thumbnail` and
  `navigation_menu_link`. It follows `--motion`, a touch does not start it, and the keyboard focus gives the
  same. `card` is now class B, for the script of `hover="light"`: rebuild your bundle.
- `facts`: `layout="columns"`. `list_empty`: `size="sm"`. `spinner`: the dots, bars and grid swell in turn.
- More to choose in spinner, separator, avatar, kbd, empty, breadcrumb, pagination, scroll_area, table, tree,
  time_chart, tooltip, hover_card, carousel and card; `breadcrumb_trail`, `pagination_pages`, `carousel_dots`
  and `carousel_thumbnails`, new.
- Form fields: the looks `outline`, `filled` and `underline`, and a large size. `textarea`: a counter.
  `password_input`: requirements. `radio_group`: cards. `checkbox`: sizes and tones. `slider`: marks and a bubble
  with the value. `input_otp`: separate boxes, masked, accepted. `field`: required and optional marks.
  `calendar`: round days. `questionnaire`: a progress bar. `animate` on several of them.

Copy the blocks after "Motion" from the package's `moja_ui.css` into yours, and for the new charts the list of
ECharts parts from the guide "Charts".

Re-copy: avatar, badge, bar_list, breadcrumb, button, calendar, card, carousel, chart, checkbox, data_table, empty,
field, file_upload, hover_card, icon_tile, input, input_otp, item, kbd, list_state, native_select, navigation_menu,
number_input, pagination, panel, password_input, phone_input, questionnaire, radio_group, scroll_area, separator,
slider, spinner, stat, table, tags_input, textarea, time_chart, tooltip, tree.

### More movement, and more to choose

- Popups, dialogs, menus and the sidebar follow `--motion`; `select` and `combobox` open as a popover does.
- `tabs`, `nav_tabs` and `segmented_tabs`: the mark slides to the chosen one (CSS anchors).
- `accordion` and `collapsible`: open over their height, in browsers with `interpolate-size`.
- `animated_number`, new: digits that roll to the new value. `stat`: `animate` uses it and draws the graph.
- `switch`: size `lg`, `on_icon`, `off_icon`. `progress`: `size`, `tone`, `animate`, and the bar of no known
  length travels. `meter`: `size`, `animate`. `bar_list`: `animate`. `skeleton`: `animation`.
- `accordion`: `variant="separate"`, and `icon` on the trigger. `rating`: `icon`.
- `alert`: `dismissible` with `on_dismiss`, and `animate`. `radio_group`, `stepper`, `toggle`: small movements.
- `timeline_item`, `message` and `funnel_chart`: `animate`.
- `swap`, new: one of several contents in one place. Every `transition-*` class without a length of its own
  follows `--motion` too, in your own markup as well.
- `copy_button` and `hold_button`, new. `badge`: `dot`, still or pulsing. `button`: the states change without a
  blur, which froze WebKit where it has no graphics card.
- The theme has `motion`: `standard`, `none`, `quick`, `slow`. A code with one of the last three starts with `b`.
- `icon`: `heart`.

Copy the blocks after "Motion" from the package's `moja_ui.css` into yours; without them these parts look as
before and stand still.

Re-copy: accordion, alert, alert_dialog, badge, bar_list, button, combobox, context_menu, date_picker, dialog,
dropdown_menu, dropdown_menu_extras, funnel_chart, hover_card, icon, item, menubar, message, meter, navigation_menu, popover,
progress, radio_group, rating, segmented, select, sidebar, skeleton, stat, stepper, switch, tabs, timeline, toggle,
toggle_group, tooltip.

### Calendar keys

- `calendar` and `date_picker`: a key that moves into another month keeps focus on the day it moved to.
  In Chromium focus was lost to the page whenever the two months shared a week. The fix is in
  the JavaScript of the package: rebuild your bundle.

### Movement, and a calm default

- `--motion` in the theme: 1 as designed, 0 for none, and 0 by itself under reduced motion.
  `ease-enter`, `--motion-fast`, `-base`, `-slow` and `--press` come with it. No new dependency.
- `button`: a soft press, and `state` (`idle`, `loading`, `success`, `error`) with `loading_label`,
  `success_label` and `error_label`. The label changes in place and the width stays.
- `checkbox`: the tick is drawn. `sonner`: toasts slide in and make room for each other, with
  filled marks and a quieter action. `time_chart` and `chart`: values move to their new place.
- `kbd`: the smallest corner, so a key is no pill with softer corners.
- `button` `xs` and `icon-xs`, and the small buttons in `sonner` and `toolbar`: `rounded-sm`, for the same reason.
- `badge` and `alert`: fainter lines and tints in the soft variants.
- **The default look is now "Calm"**, a ninth theme style: faint lines, hardly any shadow and softer
  corners (`--radius: 0.875rem`). The look before it is the style "Standard":
  `mix moja_ui.theme a1HvWXNBcL`. An app that has mojaui keeps its look; for the new one, run
  `mix moja_ui.theme a1vtHo3ljI`.
- Adapted from the MIT part of beUI: see `THIRD_PARTY_NOTICES.md`.

Copy the lines of `--motion` and the block "Motion" from the package's `moja_ui.css` into yours; without
them nothing moves.

Re-copy: button, checkbox, sonner, badge, alert, kbd, toolbar, chart, time_chart.

### Cards, tables and status colours

- `card`: `variant`, with `outline`, `muted` and `frame` beside the default. A frame is a muted
  tray whose `card_content` parts are raised panels. Five more examples.
- `icon_tile`, new: a square that gives an icon the same size and surface everywhere.
- `badge`: `success`, `warning`, `info` and `destructive-soft`. `alert`: `success`, `warning` and
  `info`. Light tints with a coloured icon and text in the colour of the page.
- `data_table`: a `:detail` that opens under a row, a `:toolbar`, totals with `foot`, a heading that
  stays with `scroll_class`, a `pinned` column, `variant="frame"`, `size="sm"`, `striped` and `lines`.
  `MojaUI.TableQuery` has `expand/2` and `expanded?/2`. `table`: `container_class`.
- Some of these looks are adapted from the MIT part of ReUI: see `THIRD_PARTY_NOTICES.md`.

Re-copy: card, badge, alert, table, data_table.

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
