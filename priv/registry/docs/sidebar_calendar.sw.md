Ukurasa wa programu wenye kalenda na orodha za kutia alama kwenye menyu ya pembeni, ukionyesha siku iliyochaguliwa.

Sehemu tayari, daraja A. Menyu ya pembeni ina `calendar` na orodha chini yake; kichwa kinataja siku iliyochaguliwa na ukurasa unaionyesha. `:panel` inachukua nafasi ya kalenda na orodha, kwa kitu kingine kama mti wa faili; toa pia `breadcrumb`.

## Sifa

### sidebar_calendar

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `value`: siku iliyochaguliwa: `Date` au `"2026-10-16"`.
- `month`: kama kwenye `calendar`.
- `on_date_change`: kama `on_change` ya `calendar`; hutuma `value`.
- `groups`: ramani `%{id: …, label: …, items: […]}`, na `open` ya hiari.
- `on_toggle`: hutuma `group` na `id` kitu kinapotiwa alama.
- `brand`: jina juu ya menyu ya pembeni.
- `brand_note`: mstari mdogo chini ya `brand`.
- `brand_icon`: aikoni kando ya `brand`.
- `user`: aliyeingia: `%{name: …, email: …}`. Inaonyesha kitufe cha akaunti.
- `breadcrumb`: njia kwenye kichwa: ramani `%{label: …}`; ya mwisho ni ukurasa wa sasa. Chaguo-msingi ni kipengele cha sasa.
- `open`: imefunguliwa au imekunjwa, kama kwenye `sidebar`.
- `on_open_change`: kama kwenye `sidebar`.
- `target`: `phx-target` ya matukio.
- `cookie`: kama kwenye `sidebar`; `false` haihifadhi.
- `shortcut`: kama kwenye `sidebar`; `false` kwa kutokuwa nayo.
- `label`: jina la urambazaji. Chaguo-msingi ni "Menyu kuu".
- `sidebar_class`: madarasa ya ziada ya chombo cha menyu ya pembeni.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `account_menu`: `dropdown_menu_item` za kitufe cha akaunti.
- `actions`: vitufe mwishoni mwa kichwa.
- `inner_block`: ukurasa.
- `panel`: badala ya kalenda na orodha.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
