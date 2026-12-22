Dashibodi: takwimu, chati ya muda, jedwali lenye utafutaji na orodha fupi, kando ya menyu ya pembeni.

Sehemu tayari, daraja A. Fremu ni `sidebar_simple`; ndani kuna `stat`, `time_chart`, `toolbar`, `data_table` na `data_list`, bila kisanduku kuzunguka kila kimoja. Haihifadhi data: mfumo wako unatoa kila namba na safu na unajibu matukio. Sehemu isiyotolewa haionyeshwi; iliyo tupu inasema hivyo.

## Sifa

### dashboard_simple

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, na `count` ya hiari.
- `title`: kichwa cha ukurasa kwa visomaji vya skrini. Chaguo-msingi ni "Dashibodi".
- `loading`: vishika-nafasi katika kila sehemu.
- `stats`: takwimu: ramani za sifa za `stat`.
- `chart`: `%{title, x_label, series, data}`, na kwa hiari `note` na `every`.
- `table_title`: jina la jedwali. Chaguo-msingi ni "Rekodi".
- `rows`: kama kwenye `data_table`.
- `query`: kama kwenye `data_table`.
- `total`: kama kwenye `data_table`.
- `on_sort`: kama kwenye `data_table`.
- `on_page`: kama kwenye `data_table`.
- `on_select`: kama kwenye `data_table`.
- `error`: kama kwenye `data_table`.
- `on_retry`: kama kwenye `data_table`.
- `filter`: fomu ya upau wa zana, yenye sehemu ya kutafuta `q`. Bila hiyo hakuna upau.
- `on_filter`: `phx-change` ya upau wa zana.
- `on_clear_search`: hutumwa na kitufe cha kufuta cha sehemu ya kutafuta.
- `search_label`: jina la sehemu ya kutafuta. Chaguo-msingi ni "Tafuta".
- `recent`: orodha fupi.
- `recent_title`: chaguo-msingi ni "Za karibuni".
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
- `col`: safu wima ya jedwali, kama kwenye `data_table`.
- `filters`: vidhibiti vingine kwenye upau wa zana.
- `table_actions`: vitufe mwishoni mwa upau wa zana.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
