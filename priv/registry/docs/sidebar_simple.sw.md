Ukurasa wa programu wenye menyu ya pembeni, kichwa chenye njia ya ukurasa na menyu ya akaunti.

Sehemu tayari. Imeundwa na `sidebar`, `breadcrumb`, `dropdown_menu` na `avatar`. Kuanzia 768 px menyu inakaa kando ya ukurasa; chini ya hapo ni paneli. Mfumo wako unatoa vipengele, cha sasa na aliyeingia, na unajibu viungo.

## Sifa

### sidebar_simple

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, na `count` ya hiari.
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

### sidebar_layout

- `collapsible`: jinsi inavyojikunja: nje ya ukurasa, au kuwa safu ya aikoni.
- `variant`: umbo la menyu ya pembeni.
- `rail`: ukanda kwenye ukingo wa menyu unaoifungua na kuifunga.
- `landmark`: `false` pale menyu inataja `<nav>` yake.
- `width`: upana wa menyu ya pembeni, kama si 16rem.
- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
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
- `beside`: kinachokaa baada ya ukurasa, kama menyu ya pili.
- `head`: juu ya menyu ya pembeni, badala ya `brand`. `:let` inatoa `%{mobile, suffix}` ya `sidebar`.
- `foot`: juu ya kitufe cha akaunti, chini. `:let` inatoa `%{mobile, suffix}` ya `sidebar`.
- `nav`: menyu. `:let` inatoa `%{mobile, suffix}` ya `sidebar`.

### sidebar_brand

- `name`: jina la programu.
- `note`: mstari mdogo chini ya jina.
- `icon`: aikoni kando ya jina.

### page_path

- `items`: kama `breadcrumb` ya sehemu.

### account_menu

- `id`: id ya menyu.
- `user`: aliyeingia: `%{name: …, email: …}`. Inaonyesha kitufe cha akaunti.
- `inner_block`: `dropdown_menu_item` za menyu.

### sidebar_nav

- `id`: id ya menyu.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, na `count` ya hiari.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `sb`: kile `:let` ya `sidebar` inachotoa.
- `tooltips`: jina la kila kipengele kando yake kwenye safu ya aikoni.
- `grouped`: iko tayari ndani ya kundi lake.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
