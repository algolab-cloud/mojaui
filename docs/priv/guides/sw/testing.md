# Majaribio

Pima skrini zenye MojaUI kama LiveView yoyote. Mambo mawili ni tofauti: `form/3` haizioni wijeti, na kinachotokea ndani ya kivinjari tu kinahitaji kivinjari. Kifurushi kina visaidizi kwa la kwanza.

```elixir
defmodule MyAppWeb.KitLiveTest do
  use MyAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import MojaUI.Test
end
```

## Vidhibiti vya kawaida

Vitufe, input, checkbox, radio, switch na native select ni HTML ya kawaida. Hakuna kitu maalum kinachohitajika:

```elixir
test "searches", %{conn: conn} do
  {:ok, view, _html} = live(conn, ~p"/orders")
  view |> form("#order-filters", %{q: "ORD-104"}) |> render_change()
  assert has_element?(view, "#orders", "ORD-104")
end
```

## Select, combobox, date picker

Hizi ni custom elements. Kivinjari kinatuma thamani yake pamoja na fomu, lakini `form/3` inasoma HTML na haiwezi kuzipata. Tuma badiliko mwenyewe kwa `change_value/4`: view, fomu, jina na thamani.

```elixir
test "filters by status", %{conn: conn} do
  {:ok, view, _html} = live(conn, ~p"/orders")
  change_value(view, "#order-filters", "status", "paid")
  assert_patch(view, ~p"/orders?dir=desc&sort=placed_on&status=paid")
end
```

Jina la ndani linafaa, `"order[status]"`, na pia orodha kwa jina linaloishia na `[]`. Uga huu mmoja tu ndio unaotumwa, kwa hiyo kidhibiti cha tukio kinachosoma nyingine lazima kiweze kufanya kazi bila hizo, au tumia `render_change/2` na params zote.

Kama kijenzi kina `on_change` na hakina fomu, tuma tukio hilo:

```elixir
assert render_hook(view, "role", %{"id" => "role", "value" => "owner"}) =~ "Role: owner"
```

## Je, imefunguliwa?

`assert_open/2` na `refute_open/2` zinaangalia dialog, sheet au menyu kwa id yake:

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

Zinasoma kile seva inachosema, `open={@open}`. Dialog inayofunguliwa na kitufe chake yenyewe, bila `open` kutoka kwenye seva, hapa inahesabiwa kuwa imefungwa kila mara. Maudhui ya dialog iliyofungwa yako kwenye HTML pia, kwa hiyo `has_element?` peke yake haikuambii kuwa mtu anaweza kuyaona.

## Toast

```elixir
assert_push_event(view, "moja:toast", %{title: "Removed", variant: "success"})
```

## Ndani ya kivinjari halisi

Kibodi, fokasi na paneli zinazoelea zipo ndani ya kivinjari tu. Test chache huko zina thamani kuliko nyingi: fungua dialog, chagua kwenye orodha, tuma fomu. Kwa Playwright, tafuta vitu kama mtu anavyofanya:

```js
await page.goto("/kit")
await page.locator(".phx-connected").first().waitFor()

await page.locator("#role button").click()
await page.getByRole("option", {name: "Owner"}).click()

await page.locator("#ask").click()
await page.getByRole("dialog").waitFor()
```

Subiri `.phx-connected` kwanza. Kabla ya hapo wijeti bado hazisikilizi, na test iliyo haraka mno inabofya bila matokeo.

## Kwenye CI

```sh
mix moja_ui.doctor
mix test
```

`doctor` inashindwa nakala ikikosekana, wijeti isipoletwa au rangi ikibadilishwa jina.

## Tunavyopima vijenzi

Kila kijenzi kina test za HTML yake katika lugha zote mbili. Vyenye tabia vinatumiwa pia ndani ya Chromium, WebKit na Firefox: vitufe, fokasi, badiliko la seva kikiwa wazi, muunganisho uliokatika. Kila mfano unakaguliwa kwa axe katika mwanga na giza. Huna haja ya kurudia haya. Pima kile skrini yako inachofanya.
