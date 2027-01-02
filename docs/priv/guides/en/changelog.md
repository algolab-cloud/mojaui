# Changelog

What has changed, in short. Nothing is released yet, so all of this is work towards the first version.

"Re-copy" names the components whose file changed. `mix moja_ui.update` brings them in. See [Updating](/docs/updating).

## Coming in the first release

{{components}} components, {{blocks}} blocks and {{widgets}} widgets.

### Go and htmx

- All components are there for a Go server too, with templ and htmx in the place of LiveView. They look and behave the same. Choose Go on the page of a component to see its code and its fields. See [Go and htmx](/docs/go)

### An emoji picker

- [emoji_picker](/components/emoji_picker) is new: search all emoji in English or Kiswahili, look through the groups, choose a skin tone, or add pictures of your own. Put one in a message, keep it in a form, or show reactions with their counts

### An image cropper

- [image_cropper](/components/image_cropper) is new: move, zoom, straighten, turn and flip a picture behind a round or a square frame. Only that part is uploaded. Or keep the whole picture and store only the numbers, which `cropped_image` shows

### A planning board

- [scheduler](/components/scheduler) is new: people, rooms or vehicles in rows and time across. Drag a job from the list into a row, move it, make it longer, or draw a new one, by pointer, touch or keys. It knows working hours, leave and how much of a row is booked, and the server has the last word

### A text editor

- [rich_text](/components/rich_text) is new: headings, lists, tasks, links, pictures and tables, with a toolbar of your choice or one that floats over the selection. Type `/` for the parts and `@` for people. The value is a document that the server checks, not HTML, and `rich_text_content` shows it without JavaScript.

### Guides

- These guides are new. Each step was tried in a fresh Phoenix app.
- `mix moja_ui.init` works in the web app of an umbrella. Before, it chose the wrong folder and module.
- With a path dependency, `init` prints the link that esbuild needs, whatever the folder is called.
- The page has one colour from top to bottom in an app that still has daisyUI. If you installed before, copy the `html:root` rule from the package's `moja_ui.css`.

### Blocks

- Ready-made sections of a screen: twelve for signing in and up, fifteen sidebars, two dashboards, and pages for settings, messages and the first steps of a new account. See [Blocks](/docs/blocks).

### More movement, and more to choose

- The mark of [tabs](/components/tabs) slides to the tab you choose. [accordion](/components/accordion) and [collapsible](/components/collapsible) open smoothly in browsers that can.
- [animated_number](/components/animated_number) is new: digits that roll to a new value. So are [copy_button](/components/copy_button) and [hold_button](/components/hold_button), which asks for a long press before it deletes. [stat](/components/stat) can use it.
- Menus, lists, popovers and dialogs follow `--motion` too, and the [theme builder](/themes) has a choice of movement.
- [switch](/components/switch) has a large size and icons, [progress](/components/progress) has sizes and colours, [skeleton](/components/skeleton) has a wave, and [accordion](/components/accordion) can be separate boxes.
- [alert](/components/alert) can be closed, and [rating](/components/rating) can be hearts.

### Movement, and a calm default

- [button](/components/button) gives a little when pressed, and with `state` its label says Saving, then Done.
- The tick of a [checkbox](/components/checkbox) is drawn, and [toasts](/components/sonner) make room for each other.
- One variable, `--motion`, slows, speeds up or stops it all. A person's own setting for less motion is followed. See [Theming](/docs/theming).
- The default look is now Calm: faint lines, hardly any shadow and softer corners. The look before it is Standard in the [theme builder](/themes). Your app keeps the look it has; for the new one, run `mix moja_ui.theme a1vtHo3ljI`.
- If you installed before, copy the `--motion` line and the block "Motion" from the package's `moja_ui.css`.

### Cards, tables and status colours

- [card](/components/card) has surfaces: a line, a quiet fill, and a frame with raised panels.
- [icon_tile](/components/icon_tile) gives an icon the same size and surface everywhere.
- [badge](/components/badge) and [alert](/components/alert) have `success`, `warning` and `info`.
- [data_table](/components/data_table) opens a detail under a row, shows totals, keeps its heading and one column in view, and has a frame, stripes and low rows.

### New for forms

- [password_input](/components/password_input) shows and hides what is typed, and warns about Caps Lock.
- [tags_input](/components/tags_input), [rating](/components/rating), [time_input](/components/time_input), [date_input](/components/date_input) and [phone_input](/components/phone_input).
- [file_upload](/components/file_upload), around LiveView's own uploads.
- `select` and `combobox` take an option with an empty value, such as "All".
- The month and the year of a calendar can be two lists, for a date many years back.

### New for order and structure

- [stepper](/components/stepper), [timeline](/components/timeline), [tree](/components/tree) and [audio_player](/components/audio_player).

### Better

- A page loads the code of a widget only when it holds one, if your app splits its bundle. See [JavaScript and hooks](/docs/javascript).
- Nothing moves while a page loads: menus, tabs, calendars and the command list keep their place.
- The edges of checkboxes, radios and switches are easier to see, at least 3:1 against the page.
- After a lost connection, calendars show the day the server holds.
- The arrow keys and Page Up and Page Down keep focus in a calendar when they change the month. Before, Chrome often lost it. Rebuild your bundle.

- Badges, filter chips and reactions have slightly rounded corners that follow your theme. Before, badges were always fully round. If you installed before, take the files listed below, and copy the `--radius-sm` line from the package's `moja_ui.css` into yours. To keep one round badge, give it `class="rounded-full"`.
- A choice your server refuses goes back to the server's value. See [JavaScript and hooks](/docs/javascript).

### Changed names

- `pagination_link` takes `current`. It was `is_active`.
- `data_list_item` takes `current`. It was `active`.

Re-copy: icon, select, calendar, chart, sidebar, pagination, data_list, table, toolbar, date_range_filter, bar_list, time_chart, segmented, card, alert, data_table, badge, bubble, filter_chip, tags_input, dashboard_simple, dashboard_full, date_picker, dropdown_menu, context_menu, menubar, tooltip, checkbox, radio_group, switch.

## 0.1.0-alpha.1

An internal version, never published. It had the installer with `init`, `add`, `list`, `diff`, `update` and `doctor`, the theme, English and Kiswahili texts, and the first six components: button, input, select, dropdown_menu, dialog and tooltip.
