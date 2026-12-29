# Theming

Colours, corners, space, shadows and fonts are CSS variables in one file, `assets/css/moja_ui.css`. Change a value there and every component follows. The names are those of shadcn/ui, so a palette made for it fits here.

The look we ship is the style "Calm": faint lines, hardly any shadow, soft corners. For the lines, shadows and corners of shadcn/ui, choose "Standard" in the [theme builder](/themes), or run `mix moja_ui.theme a1HvWXNBcL`.

## How it works

A component never names a colour. It says `bg-primary` or `text-muted-foreground`, and the theme says what that is, once for light and once for dark:

```css
:root {
  --primary: oklch(0.205 0 0);
  --primary-foreground: oklch(0.985 0 0);
}

.dark,
[data-theme="dark"] {
  --primary: oklch(0.922 0 0);
  --primary-foreground: oklch(0.205 0 0);
}
```

A name with `-foreground` is the colour of text and icons on the colour before it. Change the two together.

**Change the values, never the names.** The components look for these names. `mix moja_ui.doctor` tells you if one is missing.

## Put your brand in

Most brands need two pairs. Here is a green one:

```css
:root {
  --primary: oklch(0.45 0.12 155);
  --primary-foreground: oklch(0.985 0 0);
  --ring: oklch(0.55 0.12 155);
}

.dark,
[data-theme="dark"] {
  --primary: oklch(0.75 0.14 155);
  --primary-foreground: oklch(0.2 0.03 155);
  --ring: oklch(0.6 0.12 155);
}
```

Edit the lines where they stand in `moja_ui.css`. Any CSS colour works: `oklch()`, `hsl()`, `#0a7d4f`. We use `oklch` because equal lightness numbers look equally light, which makes it easy to find the dark partner of a light colour.

## The variables

### Surfaces and text

| Variable | Used for |
|---|---|
| `--background`, `--foreground` | The page and its text |
| `--card`, `--card-foreground` | Cards and panels |
| `--popover`, `--popover-foreground` | Menus, lists, popovers and toasts |
| `--muted`, `--muted-foreground` | Quiet areas, and secondary text anywhere |
| `--accent`, `--accent-foreground` | The row under the pointer or the arrow keys |

### Actions

| Variable | Used for |
|---|---|
| `--primary`, `--primary-foreground` | The main button, a chosen checkbox, a switch that is on |
| `--secondary`, `--secondary-foreground` | The second button, quiet badges |
| `--destructive` | Delete buttons and errors |
| `--link` | Links in text. It is `--primary` until you change it |

### Lines and focus

| Variable | Used for |
|---|---|
| `--border` | Lines and frames |
| `--input` | The frame of fields |
| `--ring` | The outline of what has the keyboard focus |
| `--radius` | The roundness of corners |

### Space, borders and shadows

| Variable | Used for |
|---|---|
| `--density` | One step of space. Every height, padding and gap is made of it: `h-9` is nine steps |
| `--border-width` | How thick lines and frames are |
| `--elevation-1` to `--elevation-4` | Shadows: controls, cards, menus, dialogs. For none, write `0 0 0 0 transparent` |

### Movement

| Variable | Used for |
|---|---|
| `--motion` | How long things take to move. `1` as designed, `0.5` twice as fast, `0` for none. It is `0` by itself for a person who asked their system for less motion |

Buttons, tabs, menus, dialogs, bars and toasts follow it. A sheet and a drawer move with the finger and have a spring of their own: they stand still for a person who asked for less motion, but do not follow the number. Set it on `:root`, or choose Movement in the [theme builder](/themes).

To move something of your own into place when it arrives, give it the class `animate-enter`. It runs each time the element is put in the page, so also on the first load.

### Fonts

| Variable | Used for |
|---|---|
| `--font-body` | All text. As shipped it is your app's own font |
| `--font-heading` | Headings and the titles of cards and dialogs |

### Menus

`--menu` and its relatives (`-foreground`, `-muted-foreground`, `-accent`, `-accent-foreground`, `-accent-muted`, `-destructive`, `-border`, `-backdrop`) colour menus and the lists of a select or a combobox. They follow the popover until you change them.

### Status

| Variable | Used for |
|---|---|
| `--success`, `--success-foreground` | Done, paid, online |
| `--warning`, `--warning-foreground` | Needs a look. For text and dots |
| `--info`, `--info-foreground` | Good to know. For text and dots |

### Charts

`--chart-1` to `--chart-5` are the series of a chart, in order. The five we ship are far enough apart to be told from each other by people who see colours differently.

### Sidebar

`--sidebar` and its seven relatives (`-foreground`, `-primary`, `-primary-foreground`, `-accent`, `-accent-foreground`, `-border`, `-ring`) colour the sidebar alone, so it can be dark beside a light page.

## Corners

One number sets them all. With the default of `0.875rem`:

| Class | Size | Used for |
|---|---|---|
| `rounded-xs` | 5 px | Checkboxes, the smallest counts |
| `rounded-sm` | 8 px | Badges, filter chips, tags, rows in menus and lists |
| `rounded-md` | 11 px | Buttons, fields, tooltips |
| `rounded-lg` | 14 px | Dialogs, alerts |
| `rounded-xl` | 20 px | Cards |

Set `--radius: 0.625rem` for the corners of shadcn/ui, or `0.375rem` for a stricter look. At `0`, every corner is square. The two smallest stop at 5 px and 8 px, so a checkbox is never a circle and a badge never a pill.

Only things that are round by nature are always round: avatars, radio buttons, switches, dots, slider handles, progress tracks and spinners.

## A colour of your own

Give it a name, a value for each theme, and a line that tells Tailwind:

```css
/* app.css, after the imports */
:root {
  --brand: oklch(0.52 0.17 150);
  --brand-foreground: oklch(0.985 0 0);
}

.dark,
[data-theme="dark"] {
  --brand: oklch(0.72 0.17 150);
  --brand-foreground: oklch(0.2 0 0);
}

@theme inline {
  --color-brand: var(--brand);
  --color-brand-foreground: var(--brand-foreground);
}
```

Now `bg-brand` and `text-brand-foreground` exist:

```heex
<.button class="bg-brand text-brand-foreground hover:bg-brand/90">Join</.button>
```

If you use it often, add a `variant` in your copy of `button.ex` instead.

## One place, other classes

Every component takes `class`, and what you pass wins over what is there:

```heex
<.button class="w-full">Save</.button>
<.card class="max-w-sm shadow-none">Plain</.card>
```

## Smaller controls everywhere

The usual height of a button or field is 36 px. For a dense app, make the small size the default:

```elixir
# config/config.exs
config :moja_ui, defaults: [size: "sm"]
```

Buttons and fields are then 32 px, unless one says `size="default"`. The value is read when your app compiles.

## Check the contrast

After changing colours, look at the pairs. Text needs at least 4.5:1 against what is behind it, large text and the outline of a field in focus 3:1. The defaults were chosen with that in mind. Your brand colour may need a darker shade for text than for a logo.

The [Themes](/themes) page lets you try colours and copy the result.
