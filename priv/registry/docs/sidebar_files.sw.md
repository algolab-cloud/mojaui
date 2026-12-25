Ukurasa wa programu wenye mti wa faili kwenye menyu ya pembeni, na orodha ya zilizobadilika.

Sehemu tayari. Fremu ni ya `sidebar_simple` na faili ni `tree` ya viungo, kwa hiyo mishale, `Home`, `End` na kuandika jina vinafanya kazi ndani yake. Juu yake kuna orodha fupi ya faili zilizobadilika, kila moja na kilichoipata.

Faili ni kipengele cha `tree`: `%{value: "lib/shop.ex", label: "shop.ex", patch: …}`, na folda ina `children`. Usipotoa `breadcrumb`, kichwa kinaonyesha njia ya `current`, folda kwa folda.

Badiliko ni `%{value: …, label: …, state: "modified", patch: …}`, na `state` ni `modified`, `added` au `deleted`.

## Sifa

### sidebar_files

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `files`: faili na folda, kama `items` za `tree`.
- `current`: `value` ya faili inayoonyeshwa.
- `expanded`: folda zilizo wazi, kama `open` ya `tree`. Chaguo-msingi ni folda zinazozunguka `current`.
- `on_expand`: kama `on_open_change` ya `tree`.
- `on_load`: kama kwenye `tree`, kwa folda zenye `lazy: true`.
- `files_title`: chaguo-msingi ni "Faili".
- `changes`: ramani `%{value: …, label: …, state: …}` zenye `navigate`, `patch` au `href`.
- `changes_title`: chaguo-msingi ni "Mabadiliko".
- `loading`: vishika-nafasi mahali pa faili.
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
