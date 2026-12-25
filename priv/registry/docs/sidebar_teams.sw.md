Ukurasa wa programu wenye menyu ya pembeni ya timu kadhaa: kibadilishi cha timu, ngazi mbili, miradi na menyu ya akaunti.

Sehemu tayari. Fremu ni ya `sidebar_simple` na menyu ni ya `sidebar_submenus`. Inakunjwa kuwa safu ya aikoni, ambako kibadilishi kinaonyesha alama ya timu na menyu ndogo inafunguka kando ya aikoni yake.

Timu ni `%{id: …, name: …, note: …, icon: …}`. `on_team` hutuma id ya iliyochaguliwa kama `value`; mfumo wako unabadilisha `team` na unachoonyesha. Kwa timu moja hakuna cha kubadilisha, na jina lake linakaa peke yake.

## Sifa

### sidebar_teams

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `teams`: ramani `%{id: …, name: …}`, na `note` na `icon` za hiari.
- `team`: `id` ya timu inayoonyeshwa. Chaguo-msingi ni ya kwanza.
- `on_team`: hutuma id ya timu iliyochaguliwa kama `value`.
- `items`: kama kwenye `sidebar_submenus`. Kipe kila kimoja `icon`: kwenye safu ya aikoni ndiyo pekee inayoonekana.
- `current`: `id` ya kipengele au mradi unaoonyeshwa.
- `items_title`: kichwa kidogo juu ya vipengele.
- `projects`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`. `[]` inasema hakuna.
- `projects_title`: chaguo-msingi ni "Miradi".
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
- `team_actions`: `dropdown_menu_item` chini ya timu, kama "Ongeza timu".
- `project_menu`: `dropdown_menu_item` za menyu ya mradi. `:let` inatoa mradi.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
