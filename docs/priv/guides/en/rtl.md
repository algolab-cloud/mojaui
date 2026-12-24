# Right to left

Arabic, Hebrew, Persian and Urdu are read from right to left, and the page is laid out that way too. The components follow the `dir` attribute. You set it once.

## Turn it on

```heex
<html lang="ar" dir="rtl">
```

Text, icons, the checkbox beside its label, the sidebar and the close button of a dialog all change sides. A menu opens to the other side, and the left and right arrow keys follow what the eye sees.

<!-- example: carousel/rtl -->

## Follow the language

When your app has several languages, take the direction from the language. This plug is the one from [Languages](/docs/languages) with one line more:

```elixir
@rtl ~w(ar fa he ur)

# in call/2, after assign(:locale, locale)
|> assign(:dir, if(locale in @rtl, do: "rtl", else: "ltr"))
```

```heex
<html lang={assigns[:locale] || "en"} dir={assigns[:dir] || "ltr"}>
```

## One part of a page

`dir` works on any element, for a quote or a preview:

```heex
<div dir="rtl">
  <.input id="city" name="city" value="" aria-label="المدينة" />
</div>
```

Things that open over the page, such as a menu, take the direction of the place they are written in.

## Your own markup

Tailwind has two names for every side. Use the ones that mean start and end, not left and right:

| Instead of | Write |
|---|---|
| `ml-4`, `mr-4` | `ms-4`, `me-4` |
| `pl-4`, `pr-4` | `ps-4`, `pe-4` |
| `left-0`, `right-0` | `start-0`, `end-0` |
| `text-left`, `text-right` | `text-start`, `text-end` |
| `border-l`, `border-r` | `border-s`, `border-e` |
| `rounded-l-md`, `rounded-r-md` | `rounded-s-md`, `rounded-e-md` |

An arrow that means "next" must turn round. One that means "download" must not:

```heex
<.icon name="chevron-right" class="rtl:-scale-x-100" />
```

## What does not turn

- **Phone numbers, codes and amounts.** Browsers keep the digits in order, but a leading `+` can jump to the wrong end. Wrap the number: `<span dir="ltr">+255 700 000 000</span>`.
- **Charts.** The [chart](/components/chart) component runs from left to right in every language. The simpler [time_chart](/components/time_chart) turns with the page.
- **Fonts.** The theme sets none. Choose one with the letters you need.

## Try it without a translation

Open your app, and in the browser's console run `document.documentElement.dir = "rtl"`. What stands on the wrong side is usually a class with `left` or `right` in it.
