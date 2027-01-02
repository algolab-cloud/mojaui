<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/images/logo-dark.svg">
  <img alt="mojaui" src=".github/images/logo-light.svg" height="48">
</picture>

# mojaui

**Components for Phoenix LiveView that you copy into your app and own.** They follow the look of
[shadcn/ui](https://ui.shadcn.com) (new-york v4), with calmer lines, shadows and corners by default. Everything a
component says is there in English and Kiswahili.

> [!WARNING]
> **Pre-alpha.** mojaui is not on Hex yet, and names and attributes may still change. Try it, but do not build a
> product on it.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/images/dashboard-dark.png">
  <img alt="A dashboard made of mojaui components: a sidebar, four figures with small graphs, an area chart and a table of orders" src=".github/images/dashboard-light.png">
</picture>

[What you get](#what-you-get) · [Quick start](#quick-start) · [Example](#example) · [Components](#components) ·
[Themes](#themes) · [Updating](#updating) · [Browsers](#browsers) · [Documentation](#documentation) ·
[Contributing](#contributing)

## What you get

- **Your code.** `mix moja_ui.add` copies the source into your app. Change what you like. A small package keeps the
  parts that are better upgraded than copied.
- **Made for LiveView.** The server holds the state. An open menu, a typed value and the focus stay as they are when
  the page is updated or the connection comes back.
- **For Go as well.** The same components for templ and htmx are in [`go/`](go/README.md).
- **No Node.** Phoenix's own esbuild and Tailwind are enough. About half of the components send no JavaScript of
  their own; only `chart` needs a library from npm.
- **Accessible.** Keyboard support, names for screen readers and visible focus are part of each component, and the
  browser tests check the examples with axe.
- **Every direction, light and dark.** Right-to-left layouts and dark mode are built in.
- **Movement you can turn down.** One value, `--motion`, makes it faster, slower or stops it, and the reduced-motion setting of the
  computer is followed.

## Quick start

You need Elixir 1.18, Phoenix LiveView 1.1 and Tailwind CSS 4. A new app from `mix phx.new` 1.8 has the last two.

**1. Add the package.** It comes from GitHub until it is on Hex:

```elixir
# mix.exs
{:moja_ui, github: "algolab-cloud/mojaui"}
```

```sh
mix deps.get
```

**2. Set it up.** This writes the theme, the script imports and `components/ui/ui.ex`, and shows each file first:

```sh
mix moja_ui.init
```

**3. Add two lines by hand** to `html_helpers` in `lib/my_app_web.ex`. `init` prints them for your app:

```elixir
import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1, table: 1]
use MyAppWeb.Components.UI
```

**4. Add components.** The ones they need come with them:

```sh
mix moja_ui.add button card field input select
```

They land in `lib/my_app_web/components/ui/` and work in every LiveView of the app.

For the Kiswahili texts, run `mkdir -p priv/gettext/sw/LC_MESSAGES` before step 4.

## Example

A mojaui form is a Phoenix form. `<.field>` ties a control to its label, help text and error:

```elixir
def render(assigns) do
  ~H"""
  <.card class="mx-auto max-w-sm">
    <.card_header>
      <.card_title>New order</.card_title>
      <.card_description>We send the receipt by e-mail.</.card_description>
    </.card_header>
    <.card_content>
      <.form for={@form} id="order" phx-change="validate" phx-submit="save" class="grid gap-6">
        <.field :let={c} field={@form[:email]} label="Email">
          <.input {c} type="email" />
        </.field>
        <.field :let={c} field={@form[:status]} label="Status">
          <.select {c} label="Status" options={[{"Pending", "pending"}, {"Paid", "paid"}]} />
        </.field>
        <.button type="submit" phx-disable-with="Saving">Save</.button>
      </.form>
    </.card_content>
  </.card>
  """
end
```

## Components

113 components, 32 blocks and 19 patterns.

| | |
|---|---|
| **Actions** | `button`, `button_group`, `hold_button`, `copy_button`, `toggle`, `toggle_group`, `toolbar`, `swap` |
| **Forms** | `field`, `label`, `input`, `input_group`, `textarea`, `password_input`, `number_input`, `phone_input`, `input_otp`, `checkbox`, `radio_group`, `switch`, `slider`, `rating`, `select`, `native_select`, `combobox`, `cascader`, `date_input`, `date_picker`, `date_range_filter`, `time_input`, `color_picker`, `tags_input`, `file_upload`, `signature_pad`, `segmented`, `questionnaire`, `filter_builder`, `filter_chip` |
| **Overlays and menus** | `dialog`, `alert_dialog`, `sheet`, `drawer`, `popover`, `hover_card`, `tooltip`, `dropdown_menu`, `dropdown_menu_extras`, `context_menu`, `menubar`, `command` |
| **Navigation** | `sidebar`, `navigation_menu`, `breadcrumb`, `pagination`, `tabs`, `stepper`, `scroll_spy`, `tree` |
| **Data** | `table`, `data_table`, `spreadsheet`, `data_list`, `bar_list`, `cell_chart`, `stat`, `meter`, `time_chart`, `chart`, `funnel_chart`, `animated_number`, `trace` |
| **Planning** | `calendar`, `event_calendar`, `gantt`, `kanban`, `sortable`, `timeline` |
| **Display** | `card`, `item`, `panel`, `avatar`, `badge`, `kbd`, `icon`, `icon_tile`, `file_type`, `typography`, `separator`, `aspect_ratio`, `carousel`, `accordion`, `collapsible`, `resizable`, `scroll_area`, `code_block`, `audio_player` |
| **Feedback** | `alert`, `sonner`, `progress`, `spinner`, `skeleton`, `empty`, `list_state` |
| **Chat** | `bubble`, `message`, `message_scroller`, `marker`, `attachment`, `prompt_input` |

**Blocks**, 32 ready-made parts of a screen, are added the same way: 2 dashboards, 15 sidebars, 12 sign-in and sign-up forms, and 3 app screens. For example, `mix moja_ui.add dashboard_full`.

**Patterns for AI chat**, 19 of them, such as a whole chat, a reasoning panel and a task list, are in the docs app to copy from.

`mix moja_ui.list` shows what you can add, with the size of the JavaScript each one needs.

### Calendar

Month, week, day, agenda, and a column for each person or room. Events repeat, follow a time zone, and move by
pointer, touch or keys.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/images/calendar-dark.png">
  <img alt="A week in the event calendar, with all-day events across the top and overlapping events on Wednesday" src=".github/images/calendar-light.png">
</picture>

### Gantt

Tasks with links, milestones and summaries, and planned against real dates.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/images/gantt-dark.png">
  <img alt="A Gantt schedule with three groups of tasks, links between them and a red line at today" src=".github/images/gantt-light.png">
</picture>

## Themes

All colours, corners, spaces, shadows and movement are values in `assets/css/moja_ui.css`, which is yours to edit.
The theme builder in the docs app makes a code from your choices:

```sh
mix moja_ui.theme CODE
```

For shadcn/ui's own look, use the code `a1HvWXNBcL`. Dark mode follows `class="dark"` or `data-theme="dark"` on
`<html>`, or on any element.

## Updating

| Command | What it does |
|---|---|
| `mix moja_ui.diff` | shows what you changed, and what is new in the package |
| `mix moja_ui.update` | replaces the copies you have not edited; for an edited one it writes the new version beside it |
| `mix moja_ui.doctor` | checks that copies, scripts, theme and translations still fit together |

`update` never overwrites a copy that you edited.

## Browsers

Chrome and Edge 114, Safari 17 and Firefox 125, or newer. Tailwind 4 itself asks for Firefox 128. The tests run in
the current Chromium, WebKit and Firefox.

## Documentation

**[algolab-cloud.github.io/mojaui](https://algolab-cloud.github.io/mojaui/)** has a page for each component, with
live examples, their source and all attributes. To run the docs yourself:

```sh
cd docs
mix setup
mix phx.server   # http://localhost:4000
```

The guides can be read here too, in English and [Kiswahili](docs/priv/guides/sw):

- Start: [Introduction](docs/priv/guides/en/introduction.md) ·
  [Installation](docs/priv/guides/en/installation.md) ·
  [Commands](docs/priv/guides/en/cli.md) ·
  [Updating](docs/priv/guides/en/updating.md) ·
  [Questions](docs/priv/guides/en/faq.md)
- Build: [Forms](docs/priv/guides/en/forms.md) ·
  [Data tables](docs/priv/guides/en/data-table.md) ·
  [Charts](docs/priv/guides/en/charts.md) ·
  [AI chat](docs/priv/guides/en/ai-chat.md) ·
  [Blocks](docs/priv/guides/en/blocks.md) ·
  [JavaScript and hooks](docs/priv/guides/en/javascript.md) ·
  [Testing](docs/priv/guides/en/testing.md)
- Adapt: [Themes](docs/priv/guides/en/theming.md) ·
  [Dark mode](docs/priv/guides/en/dark-mode.md) ·
  [Languages](docs/priv/guides/en/languages.md) ·
  [Right to left](docs/priv/guides/en/rtl.md) ·
  [Accessibility](docs/priv/guides/en/accessibility.md)

What changed is in [CHANGELOG.md](CHANGELOG.md).

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) has the set-up and the checks, and [CONVENTIONS.md](CONVENTIONS.md) the rules for
components. Corrections to the Kiswahili texts are very welcome.

## Licence

MIT, see [LICENSE](LICENSE). mojaui builds on the work of others, above all shadcn/ui, UI SDK, ReUI, beUI, Evil
Charts and Lucide. [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) names each of them and its licence.
