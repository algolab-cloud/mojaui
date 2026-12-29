# Testing

Test screens with mojaui as any LiveView. Two things are different: `form/3` does not see the widgets, and what happens only in the browser needs a browser. The package has helpers for the first.

```elixir
defmodule MyAppWeb.KitLiveTest do
  use MyAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import MojaUI.Test
end
```

## Ordinary controls

Buttons, inputs, checkboxes, radios, switches and native selects are plain HTML. Nothing special is needed:

```elixir
test "searches", %{conn: conn} do
  {:ok, view, _html} = live(conn, ~p"/orders")
  view |> form("#order-filters", %{q: "ORD-104"}) |> render_change()
  assert has_element?(view, "#orders", "ORD-104")
end
```

## Select, combobox, date picker

These are custom elements. A browser sends their value with the form, but `form/3` reads the HTML and cannot find them. Send the change yourself with `change_value/4`: the view, the form, the name and the value.

```elixir
test "filters by status", %{conn: conn} do
  {:ok, view, _html} = live(conn, ~p"/orders")
  change_value(view, "#order-filters", "status", "paid")
  assert_patch(view, ~p"/orders?dir=desc&sort=placed_on&status=paid")
end
```

A nested name works, `"order[status]"`, and so does a list for a name that ends in `[]`. Only this one field is sent, so a handler that reads others must cope without them, or use `render_change/2` with all the params.

If the component has `on_change` and no form, send that event:

```elixir
assert render_hook(view, "role", %{"id" => "role", "value" => "owner"}) =~ "Role: owner"
```

## Is it open?

`assert_open/2` and `refute_open/2` look at a dialog, a sheet or a menu by its id:

```elixir
test "the dialog opens and closes", %{conn: conn} do
  {:ok, view, html} = live(conn, ~p"/kit")
  refute_open(html, "confirm")

  view |> element("#ask") |> render_click()
  assert_open(view, "confirm")

  view |> element("#confirm button", "Remove") |> render_click()
  refute_open(view, "confirm")
end
```

They read what the server says, `open={@open}`. A dialog that is opened by its own trigger, with no `open` from the server, always counts as closed here. The content of a closed dialog is in the HTML too, so `has_element?` alone does not tell you that somebody can see it.

## Toasts

```elixir
assert_push_event(view, "moja:toast", %{title: "Removed", variant: "success"})
```

## In a real browser

The keyboard, the focus and the floating panels only exist in a browser. A few tests there are worth more than many: open the dialog, choose from the list, send the form. With Playwright, find things as a person does:

```js
await page.goto("/kit")
await page.locator(".phx-connected").first().waitFor()

await page.locator("#role button").click()
await page.getByRole("option", {name: "Owner"}).click()

await page.locator("#ask").click()
await page.getByRole("dialog").waitFor()
```

Wait for `.phx-connected` first. Before that the widgets do not listen yet, and a test that is too quick clicks on nothing.

## In CI

```sh
mix moja_ui.doctor
mix test
```

`doctor` fails when a copy is missing, a widget is not imported or a colour was renamed.

## How we test the components

Each component has tests of its markup in both languages. Those with behaviour are also used in Chromium, WebKit and Firefox: keys, focus, a server update while open, a lost connection. Every example is checked with axe in light and dark. You need not repeat this. Test what your screen does.
