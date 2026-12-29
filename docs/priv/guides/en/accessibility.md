# Accessibility

The components follow the patterns of the W3C's ARIA Authoring Practices, and their page says which one and lists the keys. That is half of an accessible screen. The other half is yours, and this page says what it is.

## What you get

- **The keyboard.** Everything can be reached and used without a mouse. Menus and lists move with the arrow keys, letters jump to an item, `Escape` closes what is open.
- **The focus goes somewhere sensible.** A dialog takes it, keeps it inside, and gives it back to the button that opened it.
- **You can see the focus.** The outline has the full colour of `--ring`, not a half transparent one.
- **Labels are tied to their fields.** `<.field>` connects the label, the help text and the error, and a new error is read aloud.
- **Names are asked for.** An icon button without a `label` raises an error the first time it is drawn, so you meet it before your users do.
- **Spoken words are translated**, as the visible ones are. See [Languages](/docs/languages).
- **Less motion.** Animations stop for people who ask their system for that.
- **Contrast.** Text in the default theme has at least 4.5:1, and the edges of checkboxes, radios and switches 3:1.

## What is left to you

### Say what a thing is

`label` is what a screen reader says. "Orders" is good, "Table" is not.

```heex
<.data_table id="orders" label="Orders" rows={@orders}>
  <:col :let={o} label="Customer">{o.customer}</:col>
</.data_table>

<.button size="icon" variant="ghost" label="Delete order 1024" phx-click="delete">
  <.icon name="hero-trash" />
</.button>
```

In a list of twenty rows, "Delete" twenty times helps nobody. Say what is deleted.

### Give a dialog its title

Every `dialog_content` needs a `dialog_title`: it is the name of the window. If it should not be seen, hide it from the eye only, with `class="sr-only"`.

### Keep the headings in order

A page has one `h1`, then `h2`, then `h3`. A `card_title` is not a heading by itself, since a card cannot know where it stands. Make it one if the card starts a part of the page:

```heex
<.card_title role="heading" aria-level="2">Payments</.card_title>
```

### Do not lose the focus

When a button removes itself, or the row it is in, the focus falls back to the top of the page. Send it somewhere:

```heex
<.button phx-click={JS.push("delete") |> JS.focus(to: "#orders-select-all")}>Delete</.button>
```

### Do not speak in colour only

Red and green look alike to many. Write "Paid" beside the green dot. In a chart, name the lines.

### Check your own colours

A new `--primary` needs a `--primary-foreground` that can be read on it. [Theming](/docs/theming) has the pairs.

## Test it

1. Put the mouse away and do the whole task with the keyboard. Can you always see where you are?
2. Turn on a screen reader: VoiceOver on a Mac or iPhone, TalkBack on Android, NVDA on Windows. Listen to one form and one table.
3. Zoom to 200 percent. Nothing may be cut off.
4. Run axe or Lighthouse. They find missing names and weak contrast, but only a part of all problems. Steps 1 and 2 find the rest.

If a component does something wrong, that is a fault in mojaui, not in your screen.
