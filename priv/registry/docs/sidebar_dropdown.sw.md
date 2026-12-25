Ukurasa wa programu wenye menyu fupi ya pembeni ambayo sehemu zake zinafunguka kama menyu kando yake.

Sehemu tayari. Fremu ni ya `sidebar_simple`. Kila kipengele chenye `children` ni mstari mmoja unaofungua kurasa zake katika `dropdown_menu`: kando ya menyu ya pembeni, au chini yake kwenye simu. Menyu ya pembeni inabaki fupi hata kurasa zikiwa nyingi.

Vipengele ni kama kwenye `sidebar_submenus`. Mstari wa ukurasa wa sasa una alama, na ndani ya menyu yake ukurasa una tiki.

## Sifa

### sidebar_dropdown

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, au zenye `children`: orodha ya namna hiyohiyo.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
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
- `note`: kadi ndogo chini ya menyu ya pembeni. `:let` inatoa `%{mobile, suffix}` ya menyu ya pembeni.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
