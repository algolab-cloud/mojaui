Ukurasa wa programu ulioinuliwa kama karatasi juu ya eneo la menyu ya pembeni, na msaada chini.

Sehemu tayari. Fremu ni ya `sidebar_simple` kwa mwonekano wa `inset` wa menyu ya pembeni: menyu na eneo linalozunguka ukurasa ni rangi moja, na ukurasa umelala juu yake wenye pembe za mviringo. Vipengele viko katika makundi yenye kichwa, vinaweza kuwa na ngazi ya pili, na `secondary` ina viungo vidogo vya chini.

Kundi ni `%{id: "work", label: "Kazi", items: [...]}`, na vipengele ni kama kwenye `sidebar_submenus`; `label` si lazima.

## Sifa

### sidebar_raised

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `groups`: ramani `%{id: …, label: …, items: […]}`. Vipengele ni kama kwenye `sidebar_submenus`.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `secondary`: viungo vidogo vya chini: `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`.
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
