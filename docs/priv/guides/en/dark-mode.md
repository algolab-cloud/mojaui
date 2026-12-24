# Dark mode

Every component has a dark look. You decide when it applies.

## Turn it on

Put `class="dark"` or `data-theme="dark"` on `<html>`. Either works, and nothing else is needed:

```heex
<html lang="en" class="dark">
```

## In a new Phoenix app

`mix phx.new` already has a switch with three choices: the system's, light and dark. It sets `data-theme`, which MojaUI understands. There is nothing to do.

## A switch of your own

If your app has none, put this in the `<head>` of `root.html.heex`, before the page is drawn. That way a dark page never flashes white first.

```html
<script>
  const root = document.documentElement
  const dark = () =>
    localStorage.theme ? localStorage.theme === "dark" : matchMedia("(prefers-color-scheme: dark)").matches

  root.classList.toggle("dark", dark())

  window.addEventListener("app:toggle-theme", () => {
    localStorage.theme = root.classList.contains("dark") ? "light" : "dark"
    root.classList.toggle("dark", dark())
  })
</script>
```

And a button anywhere on the page:

```heex
<.button variant="outline" phx-click={JS.dispatch("app:toggle-theme")}>Change theme</.button>
```

Until somebody uses the button, the page follows their system. After that it remembers their choice. No trip to the server is needed. If you have a content security policy, give the script its nonce.

## One dark part on a light page

The class works on any element, so a dark footer or a preview is one word:

```heex
<div class="dark rounded-xl bg-background p-6 text-foreground">
  <.button>On dark</.button>
</div>
```

Set `bg-background` and `text-foreground` there as well. The variables change for everything inside, but an element is only painted if you say so.

## In your own markup

Use the colour names of the theme and you rarely need `dark:` at all. `bg-card` is right in both. Where you do need it, `dark:` follows the same switch:

```heex
<img src={~p"/images/logo.svg"} alt="My app" class="dark:invert" />
```

## Good to know

- `init` turns the dark variant of a new Phoenix app into a comment, because it only knew `data-theme`. MojaUI's own knows both.
- Charts change their colours by themselves when the theme changes.
- Dark is not light turned round. Look at your own colours in both. [Theming](/docs/theming) shows where each pair is set.
