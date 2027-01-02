# JavaScript and hooks

Most components send no JavaScript at all. This page is about the rest: where the scripts come from, how the server and the browser speak, and how to join in with your own hook.

## Where it comes from

- **Hooks in the component file.** Some components, such as toasts and the carousel, carry their hook with them, as a colocated hook of LiveView. Phoenix collects it when your app compiles.
- **Widgets.** Dialogs, menus, selects and the like take their behaviour from UI SDK, a set of custom elements for menus, dialogs, lists and calendars. It ships inside the `moja_ui` package, already built, so there is nothing to install from npm.

`mix moja_ui.add` keeps the list of widgets in `assets/js/moja_ui.js`:

```js
// UI SDK widgets used by mojaui components. Managed by mix moja_ui.add.
import "moja_ui/dialog"
import "moja_ui/select"
```

You never write a `<ui-dialog>` element yourself. The components do.

## Events from a widget

`on_change` and `on_open_change` take the name of an event, or a `JS` command. The server receives the id of the component and its new state:

```heex
<.select id="role" name="role" label="Role" value={@role}
  options={[{"Owner", "owner"}, {"Viewer", "viewer"}]} on_change="role" />
```

```elixir
def handle_event("role", %{"id" => "role", "value" => role}, socket),
  do: {:noreply, assign(socket, role: role)}
```

For a dialog, a menu or a popover it is `%{"id" => id, "open" => true}` or `false`.

What the server sets is not sent back to it. If you assign a new `role`, the select shows it and no event follows, so there is no loop.

### When the server says no

Your `handle_event/3` may refuse a choice: keep the assign as it is, and the widget goes back to it. It does so as soon as it has seen that your server keeps the value, which is after the first choice you accept. To refuse the very first one as well, add `data-moja-controlled`:

```heex
<.toggle_group id="day" value={@day} on_change="day" label="Day" data-moja-controlled>
```

If your server handles the event but does not keep the value, leave it out: the choice of the person stays. Try it under [toggle_group](/components/toggle_group).

## Open and close without the server

`MojaUI.JS` works in any `phx-click`:

```heex
<.button phx-click={MojaUI.JS.open("#confirm")}>Remove</.button>
<.button phx-click={JS.push("archive") |> MojaUI.JS.close("#confirm")}>Archive</.button>
```

There are `open`, `close`, `toggle` and `set_value`. They change the widget in the browser only, and the server is not told. If the server keeps `open` in an assign, change the assign instead.

## Say something from the server

With `<.toaster id="toaster" flash={@flash} />` in your layout, from the component `sonner`:

```elixir
{:noreply, MojaUI.Toast.push(socket, "Removed", variant: "success")}
```

`put_flash/3` shows as a toast too.

## Your own hook around a widget

A widget tells the page what happens with two events that bubble, `moja:change` and `moja:open-change`. Listen on any element around it:

```heex
<div id="watch" phx-hook=".Watch">
  <.dialog id="details">
    <.dialog_trigger for="details">Open</.dialog_trigger>
    <.dialog_content for="details">
      <.dialog_title for="details">Details</.dialog_title>
    </.dialog_content>
  </.dialog>
</div>

<script :type={Phoenix.LiveView.ColocatedHook} name=".Watch">
  export default {
    mounted() {
      this.el.addEventListener("moja:open-change", (e) => {
        this.pushEvent("changed", {id: e.detail.id, open: e.detail.open})
      })
    }
  }
</script>
```

`e.detail` holds `id` with `value` or `open`. Do not listen to the events of the `ui-` elements inside. They belong to UI SDK and can change with it.

## How much is sent

`mix moja_ui.list` shows the size of each widget. They share a core, so several together weigh less than their sum. All 19 widgets in one file are about 173 kB gzipped. The text editor, [rich_text](/components/rich_text), comes on top of that with 160 kB of its own, so split the file if you use it. The names of the emoji, for [emoji_picker](/components/emoji_picker), are about 33 kB for one language.

If only some pages need widgets, let esbuild split the file. In `config/config.exs`, add two flags to the arguments of your app:

```text
js/app.js --bundle --splitting --format=esm --target=es2022 ...
```

And load it as a module in `root.html.heex`:

```heex
<script type="module" phx-track-static src={~p"/assets/js/app.js"}>
</script>
```

A page now fetches the code of a widget when it holds one. To fetch it earlier, while the page is idle:

```js
requestIdleCallback(() => window.__mojaUI.preload("dialog"))
```

A download that fails is tried three more times. Then the window gets the event `moja:load-error`, with the name of the widget in `e.detail.name`.

## Good to know

- Keep `window.liveSocket = liveSocket` in `app.js`. Without it widgets open and close, but the server hears nothing. The console says so.
- On a LiveView page the widgets start when the view has connected. Until then they show their closed state, at the right size, so nothing moves.
- On a page made by a controller they work as well, since `app.js` is there too. Only the events for the server, such as `on_change`, have nobody to go to.
