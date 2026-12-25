# Hali ya giza

Kila kijenzi kina mwonekano wa giza. Wewe unaamua utumike lini.

## Iwashe

Weka `class="dark"` au `data-theme="dark"` kwenye `<html>`. Yoyote inafaa, na hakuna kingine kinachohitajika:

```heex
<html lang="en" class="dark">
```

## Katika programu mpya ya Phoenix

`mix phx.new` tayari ina swichi yenye chaguo tatu: ya mfumo, mwanga na giza. Inaweka `data-theme`, ambayo MojaUI inaielewa. Huna cha kufanya.

## Swichi yako mwenyewe

Kama programu yako haina, weka hii ndani ya `<head>` ya `root.html.heex`, kabla ukurasa haujachorwa. Hivyo ukurasa wa giza haumuliki mweupe kwanza.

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

Na kitufe popote kwenye ukurasa:

```heex
<.button variant="outline" phx-click={JS.dispatch("app:toggle-theme")}>Change theme</.button>
```

Hadi mtu atumie kitufe, ukurasa unafuata mfumo wake. Baada ya hapo unakumbuka chaguo lake. Hakuna safari ya seva inayohitajika. Kama una sera ya usalama wa maudhui (CSP), ipe script hiyo nonce yake.

## Sehemu moja ya giza kwenye ukurasa wa mwanga

Darasa hilo linafanya kazi kwenye kipengee chochote, kwa hiyo sehemu ya chini ya giza au onyesho ni neno moja:

```heex
<div class="dark rounded-xl bg-background p-6 text-foreground">
  <.button>On dark</.button>
</div>
```

Weka `bg-background` na `text-foreground` hapo pia. Vigeu vinabadilika kwa kila kilicho ndani, lakini kipengee kinapakwa rangi ukisema hivyo tu.

## Katika HTML yako

Tumia majina ya rangi ya mandhari na mara chache utahitaji `dark:`. `bg-card` ni sahihi katika zote mbili. Pale unapoihitaji, `dark:` inafuata swichi ileile:

```heex
<img src={~p"/images/logo.svg"} alt="My app" class="dark:invert" />
```

## Vizuri kujua

- `init` inageuza variant ya giza ya programu mpya ya Phoenix kuwa maoni, kwa sababu ilijua `data-theme` tu. Ya MojaUI inajua zote mbili.
- Chati zinabadilisha rangi zenyewe mandhari inapobadilika.
- Giza si mwanga uliogeuzwa. Angalia rangi zako katika zote mbili. [Mandhari](/docs/theming) inaonyesha kila jozi inawekwa wapi.
