# Kulia kwenda kushoto

Kiarabu, Kiebrania, Kiajemi na Kiurdu husomwa kutoka kulia kwenda kushoto, na ukurasa hupangwa hivyo pia. Vijenzi vinafuata sifa ya `dir`. Unaiweka mara moja.

## Iwashe

```heex
<html lang="ar" dir="rtl">
```

Maandishi, aikoni, kisanduku kando ya lebo yake, upau wa pembeni na kitufe cha kufunga dialog vyote vinahamia upande mwingine. Menyu inafunguka kwa upande mwingine, na vitufe vya mshale wa kushoto na kulia vinafuata kinachoonekana.

<!-- example: carousel/rtl -->

## Fuata lugha

Programu yako ikiwa na lugha kadhaa, chukua mwelekeo kutoka kwenye lugha. Plug hii ni ile ya [Lugha](/docs/languages) ikiwa na mstari mmoja zaidi:

```elixir
@rtl ~w(ar fa he ur)

# in call/2, after assign(:locale, locale)
|> assign(:dir, if(locale in @rtl, do: "rtl", else: "ltr"))
```

```heex
<html lang={assigns[:locale] || "en"} dir={assigns[:dir] || "ltr"}>
```

## Sehemu moja ya ukurasa

`dir` inafanya kazi kwenye kipengee chochote, kwa nukuu au onyesho:

```heex
<div dir="rtl">
  <.input id="city" name="city" value="" aria-label="المدينة" />
</div>
```

Vitu vinavyofunguka juu ya ukurasa, kama menyu, vinachukua mwelekeo wa mahali vilipoandikwa.

## HTML yako mwenyewe

Tailwind ina majina mawili kwa kila upande. Tumia yanayomaanisha mwanzo na mwisho, si kushoto na kulia:

| Badala ya | Andika |
|---|---|
| `ml-4`, `mr-4` | `ms-4`, `me-4` |
| `pl-4`, `pr-4` | `ps-4`, `pe-4` |
| `left-0`, `right-0` | `start-0`, `end-0` |
| `text-left`, `text-right` | `text-start`, `text-end` |
| `border-l`, `border-r` | `border-s`, `border-e` |
| `rounded-l-md`, `rounded-r-md` | `rounded-s-md`, `rounded-e-md` |

Mshale unaomaanisha "endelea" lazima ugeuke. Unaomaanisha "pakua" usigeuke:

```heex
<.icon name="chevron-right" class="rtl:-scale-x-100" />
```

## Kisichogeuka

- **Namba za simu, misimbo na kiasi cha pesa.** Vivinjari vinaweka tarakimu kwa mpangilio, lakini `+` ya mwanzo inaweza kurukia mwisho usiofaa. Izungushie namba: `<span dir="ltr">+255 700 000 000</span>`.
- **Chati.** Kijenzi cha [chart](/components/chart) kinakwenda kutoka kushoto hadi kulia katika kila lugha. [time_chart](/components/time_chart) iliyo rahisi inageuka na ukurasa.
- **Fonti.** Mandhari haiweki yoyote. Chagua yenye herufi unazohitaji.

## Ijaribu bila tafsiri

Fungua programu yako, na kwenye konsoli ya kivinjari endesha `document.documentElement.dir = "rtl"`. Kilichokaa upande usiofaa kwa kawaida ni darasa lenye `left` au `right` ndani yake.
