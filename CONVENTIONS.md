# mojaui conventions

This is the rulebook for every component in mojaui. A component that breaks a
rule here is not done, even if its tests pass. The rules are checked by
`mix moja_ui.lint`, by the render and browser tests, and by a reviewer reading
the diff.

The shadcn/ui new-york v4 registry item with the same name is the authority for
the shape and the class strings of a component. Where this file and the
registry differ, the registry wins, except for the focus ring (see "Focus").

Contents: [Classes](#classes-a-b-and-c) ·
[5.1 Names and attributes](#51-names-and-attributes) ·
[5.2 Slots and parts](#52-slots-and-parts) ·
[5.3 Forms](#53-forms) ·
[5.4 Accessibility](#54-accessibility) ·
[5.5 Text and languages](#55-text-and-languages) ·
[5.6 Theme and icons](#56-theme-and-icons) ·
[Shapes](#shapes) · [Focus](#focus) · [Direction](#direction) ·
[Parts: the files a component owns](#parts-the-files-a-component-owns) ·
[Blocks](#blocks) ·
[A worked example](#a-worked-example-a-class-a-component) ·
[Pull request checklist](#pull-request-checklist)

---

## Classes (A, B and C)

Every component has one class, fixed in the registry (`class` in its JSON part).

- **A: markup only.** No JavaScript. Native elements do the work where there is
  any (`<details>`, `<input type="checkbox">`, `<input type="range">`).
- **B: markup plus our own hook.** A LiveView colocated hook,
  `phx-hook=".Name"`, written inside the component file, so it is copied with
  the component and needs no line in the host's `app.js`. No UI SDK. Never a
  global hook name (`phx-hook="Name"`, `Hooks.Name`).
- **C: UI SDK.** The component renders `<ui-*>` custom elements around our
  markup and needs `import "moja_ui/<widget>"`.

A component is class C only if it needs at least one of: a focus trap, roving
focus or typeahead, top-layer positioning with collision handling, or layered
dismissal (Escape, click outside). Otherwise it is A, or B if it only keeps
some local state.

Rules for class C:

- A `<ui-*>` tag is written only inside `priv/registry/components/`, and only
  in a file that renders its root through `MojaUI.SDK.sdk_root/1`. Examples,
  docs pages, tests and host screens never write one.
- Only `js/src/` imports `@ui-sdk/*`. Every tag, attribute, property and event a
  component relies on is listed in its `js/src/contract/<widget>.json` part.
- Components and hosts never listen to a UI SDK event name directly; they use
  `on_change` and `on_open_change`.
- The component begins `use MojaUI.Component, sdk: "<version>"`, so the compile
  warns when the copy and the installed core disagree about the UI SDK build.

---

## 5.1 Names and attributes

| Thing | Rule |
|---|---|
| Function names | shadcn's names in snake case: `dropdown_menu`, `dropdown_menu_item`, `card_header`. One name, one component: no second `tabs` or `checkbox` anywhere. The module is `MojaUI.Components.<Name>` |
| `id` | Required on every class B and C component and on anything that sends an event. Part ids are derived from it (`"#{@id}-trigger"`, `"#{@id}-content"`). Optional on class A |
| `class` | On every component and every part. Merged with `cn/1`, and the caller wins: `class={cn(["base classes", @class])}` |
| `rest` | `attr :rest, :global` on the root element of every component, spread last: `{@rest}` |
| `variant`, `size` | Strings with `values:`. shadcn's values, copied from the registry item of that component on the day (for the button: `default`, `secondary`, `outline`, `ghost`, `link`, `destructive`; `default`, `sm`, `lg`, `icon`, `icon-sm`, `icon-lg`; `xs` only if the registry item has it). Never atoms. An unknown value raises `ArgumentError` through `variants/2` |
| Default size | shadcn's default control height, `h-9` (36 px). Set through `@default_size MojaUI.default(:size, "default")` so a host changes it once with `config :moja_ui, defaults: [size: "sm"]` (read at compile time). The `size` attribute's default is `@default_size`, never a literal |
| Selection | `value` for what is selected, `open` for what is open. Never `selected`, `active`, `checked_value` or `is_open` |
| Data values | Accept strings and atoms where data may come from JSON or the database, and normalise them once, at the top of the function |
| Events | `on_change`, `on_select`, `on_open_change`, `on_retry`, `on_clear` and so on: an event name (string) or a `%Phoenix.LiveView.JS{}`. `target` for `phx-target`, on every component that sends an event. Never `event`, `change_event`, `<x>_event` |
| Text | `label` for the name of a control, `description` for the line under a title or in an empty state, `note` for the small text beside a figure |
| Accessible name | If a component can render with no visible text (an icon-only button, a search field without a label), `label` is required. The check raises `ArgumentError` at render time with a clear message, because a requirement that depends on another attribute cannot be checked at compile time. The component's test covers the raise |
| Navigation | `navigate`, `patch`, `href`, as on `Phoenix.Component.link/1` |
| Built-in text | A default is `nil` and falls back to `dgettext("moja_ui", "…")` inside the component. Never an English literal as an attribute default |

Further rules:

- Every `attr` has `doc:` unless its name and type say everything.
- A boolean state that the server owns (`open`, `disabled`, `loading`) is an
  `attr` with `:boolean` type and `default: false`.
- No new dependency (Hex, npm or Playwright) unless the card or the pull request
  names it.

---

## 5.2 Slots and parts

- **Presentational parts are separate function components**, as in shadcn:
  `card`, `card_header`, `card_title`, `card_content`, `dialog_footer`. Each part
  has its own `class` and `rest`.
- **Class C components are true compounds**, because UI SDK wires ids and ARIA
  between parts in the browser:
  `<.dialog id="x"><.dialog_trigger>…</.dialog_trigger><.dialog_content>…</.dialog_content></.dialog>`.
- **Class A and B components that must wire ids themselves take named slots**
  (`:trigger`, `:title`), since function components share no context.
- **List widgets take data or markup.** `<.select options={[{"Owner", "owner"}]}>`
  or `<.select_item value="owner">` children. Options accept `{label, value}`,
  `[key: value]` and grouped lists, as `Phoenix.HTML.Form.options_for_select/2`
  does.
- Slots that render a list use `attr` declarations on the slot for the data they
  need (`slot :item do attr :value, :string, required: true end`).

---

## 5.3 Forms

- Every control takes `field={@form[:role]}`, or `name` with `value`. With
  `field`, the id, name, value and errors come from it, and errors show only
  when `Phoenix.Component.used_input?/1` is true.
- `<.field>` wraps any control with a label, a description and an error. Error
  text is translated by the host: the installer points it at the host's Gettext
  backend, domain `errors` (a runtime call, allowed here because the messages
  are dynamic).
- Set `aria-invalid` and `aria-describedby` from the field's errors and
  description. Keep shadcn's `aria-invalid:*` classes.
- Class C controls are form-associated custom elements: `phx-change` and submit
  work with no hook. **LiveViewTest's `form/3` does not see them**, so tests send
  params with `render_change/2`, or with `MojaUI.Test.change_value/4`. The
  control's docs page says so.
- **The server is the source of truth.** A server value reaches a widget through
  `data-moja-value` on the wrapper; a property write fires no event, so there is
  no echo. A component never keeps a second copy of the value in the browser.
- Hidden inputs, `name` and `value` must survive a patch and a reconnect. The
  browser test checks this for every class B and C control.

---

## 5.4 Accessibility

- **Moduledoc.** The first line is one sentence. After it, in plain words, what it is
  made of ("Markup only, no JavaScript.", "Built on UI SDK's …"), without our class
  letters or the numbers of our notes: people read it on the site. Then the
  WAI-ARIA Authoring Practices (APG) pattern the component implements, and a
  `## Keyboard` section in the format below.
- **The `## Keyboard` section is parsed by the docs app, so keep to the format.**
  The heading is exactly `## Keyboard`. The first non-blank line under it is
  `Pattern: <APG pattern name>` (for example `Pattern: Dialog (Modal)`), or
  `Pattern: none` for a component with no APG pattern. After it, either a table
  with the header `| Key | Action |` and one row per key (keys in backticks, in
  APG's wording), or, when the component has no keys of its own, one line
  starting with `No keys of its own.`

  ```elixir
  @moduledoc """
  A menu of actions opened from a button.

  Built on UI SDK's menu (`import "moja_ui/menu"`).

  ## Keyboard

  Pattern: Menu Button

  | Key | Action |
  |---|---|
  | `Enter`, `Space`, `ArrowDown` | Opens the menu and focuses the first item |
  | `ArrowUp`, `ArrowDown` | Moves between items |
  | `Escape` | Closes the menu and returns focus to the button |
  """
  ```

- **Tests.** Browser tests run axe on every example, in both themes; no serious
  or critical finding may remain.
- **Focus** follows the recipe under "Focus". A component never pairs
  `outline-none` with a `ring-*`, except text fields.
- **Touch.** Popups use UI SDK's `presentation="auto"` (a bottom sheet) where
  the element has it.
- **Right-to-left.** Logical utilities, and `dir` is honoured (see "Direction").
- **Names.** Anything announced (`aria-label`, `sr-only` text, `title`) goes
  through `dgettext`. An icon that carries no meaning has `aria-hidden="true"`.
- **Motion.** New movement takes its length from `--motion`: `duration-(--motion-fast)`
  (150 ms), `-base` (240 ms) or `-slow` (400 ms), with `ease-enter`; a press is
  `scale-(--press)`. The theme sets them to 0 under reduced motion. A script that moves
  something checks the same. Any other transition uses `motion-reduce:` variants or stays
  under 200 ms. Nothing bounces. Movement at first show is an option, off by default
  (`animate`), because it runs on every page load.
- **Movement on hover** is also an option, off by default: `hover`, with `none` first and
  then only the looks that suit the component: `lift`, `grow`, `tilt`, `nudge`,
  `nudge-back`, `spread`, `light`, `dim`. The option writes `data-hover`, and the rules for
  it are in one place in `moja_ui.css`; a component writes no `hover:translate-*`,
  `hover:scale-*` or `hover:rotate-*`. It changes `translate`, `scale`, `rotate`, a shadow
  or `opacity`, so nothing beside it moves (a group may spread its own children). It follows
  `--motion`, works only under `(hover: hover)`, and the keyboard focus gives the same. The
  place that answers the pointer stays still, so nothing flickers at an edge. It is never
  the only sign that something can be pressed.
- **Browser floor:** Chrome 114, Safari 17, Firefox 125 (Popover API,
  `ElementInternals`). The docs state it, and `mix moja_ui.doctor` prints it.

---

## 5.5 Text and languages

- In a component file: `use Gettext, backend: MojaUI.Host.Gettext` and
  `dgettext("moja_ui", "Close")`. The registry source uses the placeholder
  backend `MojaUI.Host.Gettext`, which the docs app defines; the installer
  rewrites it to the host's backend.
- A text attribute (`label`, `description`, `placeholder`, a button name) has
  `default: nil` and falls back to `dgettext("moja_ui", "English text")` inside
  the function. Never an English literal as an attribute default.
- Plurals use `dngettext("moja_ui", "1 item", "%{count} items", count, count: count)`.
- **Everything a person can read or hear is translated:** visible text,
  `aria-label`, `sr-only` text, `title`, `placeholder`, and strings in
  `js/src/*.js`. A string UI SDK would render itself ("Loading", "Clear",
  calendar labels) is always passed in as an attribute from `dgettext`, never
  left to the script (plan 5.5).
- **Developer-facing messages are English by design:** compile warnings from
  `MojaUI.Component`, Mix task output, CI annotations, `ArgumentError`
  messages and JS console messages. Text that reaches a host's end user never is.
- Examples use the `examples` domain the same way: `dgettext("examples", "…")`.
  The docs site's own text uses `dgettext("docs", "…")`.
- **Both languages ship.** Write both part files by hand:
  `priv/registry/gettext/parts/<name>.en.po` (every `msgstr` empty) and
  `<name>.sw.po` (with a `Language: sw` header, every `msgstr` filled). Use plain,
  everyday Kiswahili ("Funga" for Close, "Inapakia" for Loading, "Chagua" for
  Select). Do not run `mix gettext.extract`; `mix moja_ui.registry.build` merges
  the parts into `moja_ui.pot` and the merged `.po` files.
- **The component page body has a Kiswahili file.** The moduledoc, the `doc:`
  text of attributes and slots, and the keyboard actions come from source code
  and cannot go through gettext paragraph by paragraph. Each component therefore
  writes `priv/registry/docs/<name>.sw.md` (`-` is `_`): the moduledoc
  paragraphs, then `## Sifa` with one line per attribute or slot
  (``- `name`: text``; under `### <function>` for a second function of the same
  component), then `## Kibodi` with `Mtindo: <APG pattern or hakuna>`, the same
  key table as the English Keyboard section (`| Kitufe | Kitendo |`), and an
  optional note. Names of attributes, slots, keys and code stay as they are. On
  `sw` the page renders this file in place of the English body; a missing line
  falls back to English, and a test in `docs/test/moja_ui_docs_web/pages_test.exs`
  fails when a registry component has no file. The component's description
  (`<name>.json`) is translated in its `examples` part, as before. The reader is
  `MojaUIDocs.SwDoc`.
- **A guide on the component page is optional:** `priv/registry/docs/<name>.usage.md`
  and `<name>.usage.sw.md`, shown between the installation and the examples. Each
  `##` in them is listed in "On this page".
- **A host without Gettext** runs `mix moja_ui.init --no-gettext`, and the
  installer swaps the `use Gettext` line for a shim that returns the English text.
  Components never need to know.
- **Every component test asserts one English text and one Kiswahili text, and sets
  the locale explicitly** with `with_locale/2`. A test that passes in either
  language is a failed test.

---

## 5.6 Theme and icons

### Tokens

shadcn's names, unchanged: `--background`, `--foreground`, `--card`,
`--popover`, `--primary`, `--secondary`, `--muted`, `--accent`,
`--destructive`, `--border`, `--input`, `--ring`, `--chart-1` to `--chart-5`,
`--sidebar-*`, `--radius`, each with its `-foreground` where shadcn has one.

mojaui adds four: `--success`, `--warning`, `--info` (each with a foreground) and
`--link` (defaults to `--primary`).

Tokens for the look as a whole: `--density` (one step of space), `--border-width`,
`--elevation-1` to `--elevation-4` (behind `shadow-xs` to `shadow-lg`), `--font-body`,
`--font-heading`, and `--menu` with its `--menu-*` for menus and select lists. A component keeps
using `h-9`, `border`, `shadow-md` and `bg-popover`; the theme file maps them. So never write a
length or a shadow by hand, and give the title of a part a `data-slot` that ends in `-title`. See
`docs/decisions/M4-09-theme-presets.md`.

- Defaults are the style "Calm" on shadcn's neutral colours, light and dark (`.dark` and
  `[data-theme="dark"]`): faint translucent lines, hardly any shadow, `--radius: 0.875rem`.
  shadcn's own lines, shadows and corners are the style "Standard"
  (`docs/decisions/M5-02-motion-and-calm.md`).
- **Components use semantic utilities only:** `bg-primary`,
  `text-muted-foreground`, `border-input`, `bg-popover`. No hex value, no
  Tailwind palette colour (`bg-zinc-900`), no `rounded-[…]`, no bare `rounded`.
  shadcn's own `text-white` (destructive button) and `bg-black/50` (overlay) are
  kept as the registry has them.
- **Status colours.** `--warning` and `--info` are text and dot colours only. A
  filled status uses `--success`, `--destructive` or `--primary`.
- A component never defines a colour of its own. A new token needs a decision
  record in `docs/decisions/`.

### Icons

- `icon` is a registry component that every other component depends on. It draws
  inline Lucide SVGs for the icons the library itself uses (`chevron-down`,
  `check`, `x`, …), so a fresh app needs no icon set-up.
- Use `<.icon name="chevron-down" />` from a component. A name with another
  prefix (`hero-…`) falls through to the host's own icon classes.
- Add an icon to the built-in map only with the component that needs it. The
  default size is `size-4 shrink-0`; a button's `[&_svg]:…` rules size it in place.
- Decorative icons have `aria-hidden="true"`. An icon that is the only content of
  a control makes `label` required on that control.

### Tailwind

Tailwind v4. The components are in the host's `lib/`, which the host already
scans. `moja_ui.css` is imported once from `app.css`.

---

## Shapes

shadcn/ui new-york v4, default control height 36 px (`h-9`). Copy the class
strings from the registry item, in order, and change only what these rules
require.

Radius tokens follow `--radius: 0.875rem`; the second number is shadcn's, at `0.625rem`:

| Utility | px | Used for |
|---|---|---|
| `rounded-xs` | 5 (4) | checkbox, inline code, a key, a count on a 16 px line |
| `rounded-sm` | 8 (6) | text labels: badges, filter chips, tags, reactions, counts; controls 24 px high (`xs` buttons); items inside floating lists (menu items, select options) |
| `rounded-md` | 11.2 (8) | controls: buttons, inputs, select triggers, toggles, menu and select lists, tooltips |
| `rounded-lg` | 14 (10) | dialogs, alerts |
| `rounded-xl` | 19.6 (14) | cards |
| `rounded-2xl` | 25.2 (18) | large surfaces, where the registry item has it |
| `rounded-full` | – | round things only: avatar, switch, radio, dots, slider handle, progress, spinner, step and timeline markers, carousel arrows |

- Side sheets have no radius.
- Never a bare `rounded`, never `rounded-[…]`, never `rounded-none` on a control,
  never `rounded-full` on something that is not round.
- A text label is never a pill, also where the registry item has `rounded-full`
  (`badge`, the reactions of `bubble`); `mix moja_ui.lint` reports one (`radius-pill`). Its corners come from the radius scale and are
  about a quarter of its height, so they follow the theme
  (`docs/decisions/M4-11-label-corners.md`). `--radius-xs` stops at 5 px and
  `--radius-sm` at 8 px, so that holds with the largest corners too.
- When the registry item uses an arbitrary radius (the tooltip arrow's
  `rounded-[2px]`), use the nearest token (`rounded-xs`) and record the change in
  `docs/decisions/`.
- When the plan and the registry disagree on another shape, the registry wins. When
  the lint and the registry disagree, stop and report it.

---

## Focus

One recipe (decision D7). `moja_ui.css` gives every `:focus-visible` element a
2 px solid `--ring` outline with a 2 px offset. A component does nothing for focus.

Remove shadcn's `outline-none focus-visible:border-ring
focus-visible:ring-ring/50 focus-visible:ring-[3px]` (and `focus:ring-*` on close
buttons) from every class string you copy. Never use `ring-ring/50`.

**The one exception: single-line and multi-line text fields** (input, textarea,
the text part of a combobox or input group). They keep `outline-none` and use an
inset ring at full opacity:

```
outline-none focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring
```

**Items inside a listbox or menu** (select and combobox options, menu,
context-menu and menubar items, command items) show focus with shadcn's accent
background, not the outline. They keep shadcn's `outline-hidden` and its
`data-highlighted:bg-accent data-highlighted:text-accent-foreground` (destructive
items: their own `data-highlighted:bg-destructive/10`). UI SDK sets
`data-highlighted` on the item the keyboard or the pointer is on, so the
highlight is the focus indicator, as in shadcn. No ring and no outline on these
items. The list itself and its trigger keep the D7 outline.

Keep shadcn's `aria-invalid:*` classes in all cases. Why this differs from
shadcn: its half-opacity ring fails the 3:1 contrast WCAG asks of a focus
indicator. The docs say so.

---

## Direction

Use logical utilities in place of shadcn's physical ones, so `dir="rtl"` works.
Popups take their side from UI SDK, which honours `dir`.

| Physical (do not use) | Logical |
|---|---|
| `ml-*`, `mr-*` | `ms-*`, `me-*` |
| `pl-*`, `pr-*` | `ps-*`, `pe-*` |
| `left-*`, `right-*` | `start-*`, `end-*` |
| `text-left`, `text-right` | `text-start`, `text-end` |
| `border-l`, `border-r` | `border-s`, `border-e` |
| `rounded-l-*`, `rounded-r-*` | `rounded-s-*`, `rounded-e-*` |
| `rounded-tl-*`, `rounded-tr-*`, `rounded-bl-*`, `rounded-br-*` | `rounded-ss-*`, `rounded-se-*`, `rounded-es-*`, `rounded-ee-*` |
| `space-x-*` | `gap-*` on a flex or grid parent |
| `translate-x-*`, a rotated chevron | add the `rtl:` variant that undoes it (`rtl:-scale-x-100`) |

Symmetric utilities (`px-*`, `mx-auto`, `inset-x-0`) are fine.

---

## Parts: the files a component owns

Shared files are built from parts, so two cards in one wave never edit the same
file. A component owns exactly these files, and nothing else is hand-edited for it:

| File | Holds |
|---|---|
| `priv/registry/components/<name>.ex` | The component source: real Elixir, compiled by the docs app in place |
| `priv/registry/components/<name>.json` | Its registry entry: `name`, `class`, `files`, `depends_on`, `js`, `sdk_strategy`, `since` |
| `priv/registry/gettext/parts/<name>.en.po` | English msgids, every `msgstr` empty |
| `priv/registry/gettext/parts/<name>.sw.po` | The same msgids with Kiswahili `msgstr`, header `Language: sw` |
| `priv/registry/examples/<name>/*.ex` | At least one example, which the docs page renders live and shows as source |
| `priv/registry/gettext/parts/examples/<name>.en.po` and `.sw.po` | The examples' own text (domain `examples`) |
| `docs/test/components/<name>_test.exs` | The render test (`use MojaUIDocs.ComponentCase`) |
| `e2e/tests/<name>.spec.ts` | Classes B and C: the behaviour test, three engines |
| `js/src/<widget>.js` and `js/src/contract/<widget>.json` | Class C: the widget entry and its contract part |

**Generated files** are built by `mix moja_ui.registry.build` and
`cd js && pnpm build`. Never edit them by hand: `priv/registry/registry.json`,
`priv/registry/gettext/moja_ui.pot`, `priv/registry/gettext/*/LC_MESSAGES/*.po`,
`js/src/sdk-contract.json`, and everything under `priv/static/moja_ui/`. The docs
navigation is generated from `registry.json`.

---

## Blocks

A block is a ready-made section of a screen (a sign-in form, a sidebar, a
dashboard) built from components. It is an ordinary registry entry marked as a
block, and nothing more:

- `"block": true` in its JSON part. Its files, parts, tests, text in both
  languages and `priv/registry/docs/<name>.sw.md` are a component's (see
  "Parts"), and it has the module `MojaUI.Components.<Name>`.
- `depends_on` names every component and block its source uses, so that
  `mix moja_ui.add <name>` brings them. It copies the block like a component,
  and the host owns the copy and changes it.
- `class` follows from what the block itself adds: `a` when it is only markup
  over components, even over class C ones.
- A block is made of registry components. It does not draw its own button,
  field or menu, and a block that shows another block's part calls it.
- A block holds no data and does nothing on the host's behalf. Forms are markup
  with events (`on_submit`, `on_change`, …); the host checks, saves and signs
  in. Data comes in as attributes and slots.
- The docs navigation lists blocks in a group of their own, and
  `mix moja_ui.list` under "Blocks:".

---

## Patterns

A pattern is a page of examples for something that components we have can make, such as a tool
call made of `trace` and `code_block`. Prefer it to a new component whenever no behaviour is
missing.

- `"docs_only": true` in its JSON part, no `.ex`, and `"depends_on"` with the parts that the
  page's command adds. `"group": "ai"` puts it in the group AI of the menu and of `/components`.
- Examples, `<name>.sw.md`, `<name>.usage.md` and `<name>.usage.sw.md` as for a component. The
  `.sw.md` says that it has no attributes of its own.
- A component that only such pages need, as `prompt_input`, may have the group too.

## A worked example: a class A component

`hint` is invented for this document and is not a registry component. It shows
`attr`, `variant`, `size`, `cn`, `rest`, `dgettext` and a test, in the shape every
class A component follows.

```elixir
defmodule MojaUI.Components.Hint do
  @moduledoc """
  A short inline note, such as a tip beside a field.

  Markup only, no JavaScript.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  require MojaUI

  @moja_ui_name "hint"
  @default_size MojaUI.default(:size, "default")

  @styles [
    base: "inline-flex items-center gap-1 rounded-md border px-2 text-xs font-medium",
    variants: [
      variant: %{
        "default" => "border-transparent bg-secondary text-secondary-foreground",
        "muted" => "border-transparent bg-muted text-muted-foreground",
        "outline" => "border-border text-foreground"
      },
      size: %{"default" => "h-6", "sm" => "h-5"}
    ],
    defaults: [variant: "default", size: @default_size]
  ]

  attr :id, :string, default: nil
  attr :variant, :string, default: "default", values: ~w(default muted outline)
  attr :size, :string, default: @default_size, values: ~w(default sm)

  attr :label, :string,
    default: nil,
    doc: "Spoken before the text. Defaults to the translated word for \"Tip\"."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def hint(assigns) do
    assigns = assign(assigns, :classes, variants(@styles, assigns))

    ~H"""
    <span id={@id} class={cn([@classes, @class])} {@rest}>
      <span class="sr-only">{@label || dgettext("moja_ui", "Tip")}:</span>
      {render_slot(@inner_block)}
    </span>
    """
  end
end
```

Its part files (the `.en.po` has an empty `msgstr`, the `.sw.po` fills it):

```po
# priv/registry/gettext/parts/hint.sw.po
msgid ""
msgstr ""
"Language: sw\n"

msgid "Tip"
msgstr "Kidokezo"
```

Its test, which names the classes and the text it expects, in both languages:

```elixir
defmodule MojaUIDocs.Components.HintTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.Hint

  test "renders the variant and the default size classes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Hint.hint variant="muted" id="h1" class="mt-2">Save often</Hint.hint>
      """)

    assert html =~ ~s(id="h1")
    assert html =~ "bg-muted"
    assert html =~ "h-6"
    # the caller's class wins and is merged, not appended blindly
    assert html =~ "mt-2"
  end

  test "spoken prefix in English" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H"<Hint.hint>Save often</Hint.hint>")
      assert html =~ ~s(<span class="sr-only">Tip:</span>)
    end)
  end

  test "spoken prefix in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{}
      html = rendered_to_string(~H"<Hint.hint>Save often</Hint.hint>")
      assert html =~ ~s(<span class="sr-only">Kidokezo:</span>)
    end)
  end

  test "an unknown variant raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/variant.*loud/s, fn ->
      rendered_to_string(~H"""
      <Hint.hint variant="loud">x</Hint.hint>
      """)
    end
  end
end
```

Break the component once (remove `bg-muted`, or swap the Kiswahili text) and see
the test fail before you trust it.

---

## Pull request checklist

A component pull request contains all of these. A reviewer sends it back for a
missing item, and the template (`.github/pull_request_template.md`) repeats the list.

- [ ] **Component:** `priv/registry/components/<name>.ex`, module
      `MojaUI.Components.<Name>`, with a moduledoc (one sentence, class, APG
      pattern, `## Keyboard` section in the parsed format).
- [ ] **JSON part:** `priv/registry/components/<name>.json` with the class and
      the dependencies.
- [ ] **Text, both languages:** `<name>.en.po` and `<name>.sw.po` parts; every
      visible or announced string goes through `dgettext("moja_ui", …)`.
- [ ] **At least one example** in `priv/registry/examples/<name>/`, with its own
      `en` and `sw` parts for the examples' text.
- [ ] **The render test** `docs/test/components/<name>_test.exs`: ids, classes,
      attributes, form wiring, events, one English and one Kiswahili text with
      `with_locale/2`. Shown to fail once.
- [ ] **Classes B and C:** the Playwright test `e2e/tests/<name>.spec.ts` (APG
      keys, focus return, open across a server patch, a server-set value with no
      echo, reconnect, `axeCheck` on every example in both themes), run in
      Chromium, WebKit and Firefox.
- [ ] **Class C:** the contract part `js/src/contract/<widget>.json` and the
      widget entry `js/src/<widget>.js`.
- [ ] **Shape check:** side by side with the shadcn/ui new-york v4 docs page, in
      both themes, at 1440, 900 and 390 px, with the style "Standard". Only the focus
      ring may differ. Then look at it in "Calm", the default.
- [ ] **Generated files** rebuilt (`mix moja_ui.registry.build`,
      `cd js && pnpm build`) and not hand-edited.
- [ ] **Gates clean:** `mix check`, `cd docs && mix precommit`,
      `mix moja_ui.lint --registry`, `scripts/name-gate.sh`.
- [ ] **No** new dependency, hex colour, palette colour, bare `rounded`,
      `ring-ring/50`, physical direction utility, English attribute default or
      untranslated text; no `<ui-` tag outside `priv/registry/components`.
