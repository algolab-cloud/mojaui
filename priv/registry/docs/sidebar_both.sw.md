Ukurasa wa programu kati ya menyu ya kurasa na mpango wa siku: kalenda na matukio ya siku hiyo.

Sehemu tayari. Fremu ni ya `sidebar_simple`. Upande wa mwanzo kuna viungo vikuu, vipendwa na folda za kurasa; upande wa mwisho menyu ya pili ina `calendar` ndogo na matukio ya siku iliyochaguliwa. Kila moja ina kitufe chake na hali yake, na kwenye simu kila moja ni paneli yake.

Tukio ni `%{time: "09:30", title: "Kuhesabu bidhaa", note: "Duka kuu"}`. `on_day` hutuma siku kama `value`; mfumo wako unabadilisha `day` na `events`.

## Sifa

### sidebar_both

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, na `count` ya hiari.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `favourites`: vipengele chini ya kichwa chao.
- `favourites_title`: chaguo-msingi ni "Vipendwa".
- `folders`: vipengele vyenye `children`, kama kwenye `sidebar_submenus`.
- `folders_title`: chaguo-msingi ni "Folda".
- `day`: siku iliyochaguliwa: `Date` au `"2026-10-16"`.
- `on_day`: kama `on_change` ya `calendar`; hutuma `value`.
- `events`: ramani `%{time: …, title: …}`, na `note` ya hiari.
- `planner_title`: jina la menyu ya pili. Chaguo-msingi ni "Mpango wa siku".
- `planner_open`: menyu ya pili, imefunguliwa au la.
- `on_planner_open_change`: kama `on_open_change`, kwa menyu ya pili.
- `planner_cookie`: kuki yake; `false` haihifadhi.
- `loading`: vishika-nafasi katika menyu zote mbili.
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
- `planner_foot`: chini ya matukio ya siku, kama kitufe cha kuongeza. `:let` inatoa `%{mobile, suffix}`.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
