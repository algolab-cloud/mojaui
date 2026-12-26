# Changelog

What has changed, in short. Nothing is released yet, so all of this is work towards the first version.

"Re-copy" names the components whose file changed. `mix moja_ui.update` brings them in. See [Updating](/docs/updating).

## Coming in the first release

{{components}} components, {{blocks}} blocks and {{widgets}} widgets.

### Guides

- These guides are new. Each step was tried in a fresh Phoenix app.
- `mix moja_ui.init` works in the web app of an umbrella. Before, it chose the wrong folder and module.
- With a path dependency, `init` prints the link that esbuild needs, whatever the folder is called.
- The page has one colour from top to bottom in an app that still has daisyUI. If you installed before, copy the `html:root` rule from the package's `moja_ui.css`.

### Blocks

- Ready-made sections of a screen: twelve for signing in and up, fifteen sidebars, two dashboards, and pages for settings, messages and the first steps of a new account. See [Blocks](/docs/blocks).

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

- Badges, filter chips and reactions have slightly rounded corners that follow your theme. Before, badges were always fully round. If you installed before, take the files listed below, and copy the `--radius-sm` line from the package's `moja_ui.css` into yours. To keep one round badge, give it `class="rounded-full"`.
- A choice your server refuses goes back to the server's value. See [JavaScript and hooks](/docs/javascript).

### Changed names

- `pagination_link` takes `current`. It was `is_active`.
- `data_list_item` takes `current`. It was `active`.

Re-copy: icon, select, calendar, chart, sidebar, pagination, data_list, table, toolbar, date_range_filter, bar_list, time_chart, segmented, badge, bubble, filter_chip, tags_input, dashboard_simple, dashboard_full, date_picker, dropdown_menu, context_menu, menubar, tooltip, checkbox, radio_group, switch.

## 0.1.0-alpha.1

An internal version, never published. It had the installer with `init`, `add`, `list`, `diff`, `update` and `doctor`, the theme, English and Kiswahili texts, and the first six components: button, input, select, dropdown_menu, dialog and tooltip.
