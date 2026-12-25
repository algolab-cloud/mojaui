Ukurasa wa programu wenye upau mmoja juu, na menyu ya pembeni na ukurasa chini yake.

Sehemu tayari. Upau unabaki wakati ukurasa unasogea na una kitufe cha menyu ya pembeni, jina la programu, njia, utafutaji na vitufe vyako. Menyu ni ile ya `sidebar_submenus`, na viungo vya `secondary` chini.

Urefu wa upau ni `--header-height` (3.5rem). Kuweka kitu chako chini yake, tumia `top-(--header-height)`.

## Sifa

### sidebar_topbar

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `items`: kama kwenye `sidebar_submenus`.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `secondary`: viungo vidogo vya chini: `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`.
- `search`: kinachoandikwa kwenye utafutaji. `nil` inaacha utafutaji.
- `on_search`: `phx-change` ya utafutaji. Hutuma `q`.
- `search_label`: jina la utafutaji. Chaguo-msingi ni "Tafuta".
- `loading`: vishika-nafasi mahali pa menyu.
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

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
