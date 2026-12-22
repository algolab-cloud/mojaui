Ukurasa wa programu kati ya menyu kuu na menyu ya pili ya pembeni yenye maelezo ya kilichofunguliwa.

Sehemu tayari, daraja A. Menyu ya pili upande wa mwisho ina `:details`. Kila moja ina kitufe chake na hali yake; `Ctrl + B` ni ya menyu kuu. Kwenye simu kila moja ni paneli yake. `:details` inachorwa mara mbili: ongeza `suffix` ya `:let` kwenye kila `id` ndani yake.

## Sifa

### sidebar_end

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, na `count` ya hiari.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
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
- `details_title`: kichwa cha menyu ya pili. Chaguo-msingi ni "Maelezo".
- `details_open`: menyu ya pili, imefunguliwa au la.
- `on_details_open_change`: kama `on_open_change`, kwa menyu ya pili.
- `details_cookie`: cookie yake; `false` haihifadhi.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `account_menu`: `dropdown_menu_item` za kitufe cha akaunti.
- `actions`: vitufe mwishoni mwa kichwa.
- `inner_block`: ukurasa.
- `details`: kilicho ndani ya menyu ya pili.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
