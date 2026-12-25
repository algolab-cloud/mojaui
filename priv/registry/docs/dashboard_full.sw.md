Dashibodi kamili: takwimu na mabadiliko yake, chati yenye chaguo la muda, na jedwali la kufanyia kazi.

Sehemu tayari. Menyu ya pembeni inakunjwa kuwa aikoni na ukurasa umelala juu yake kama karatasi. Jedwali linapanga, linachuja, lina kurasa, linaficha safu wima, linaruhusu kuchagua, na safu inafunguka katika `sheet` yenye fomu yako. Haihifadhi data wala haibadilishi: mfumo wako unatoa kila namba na safu na unajibu matukio.

Takwimu ni ramani ya sifa za `stat`. Chati ni `%{title, x_label, series: [%{name: …}], data: [%{label: …, values: […]}]}`, na kivinjari kinahitaji ECharts, kama kwa `chart`. Sehemu isiyotolewa haionyeshwi; iliyo tupu inasema hivyo.

## Safu wima

`:col` yenye `key` inaweza kufichwa. `on_column` hutuma `key` kama `value` na kama inaonekana kama `checked`; mfumo wako unahifadhi orodha `hidden`. Safu isiyo na `key` inaonekana wakati wote.

## Safu

`on_row` hutuma id ya safu kama `id`. Paneli ikifungwa, bakiza `detail` na ubadilishe `detail_open` tu, ili yaliyomo yabaki wakati inaondoka.

## Sifa

### dashboard_full

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, na `count` ya hiari.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `secondary`: vilevile, chini ya menyu ya pembeni.
- `title`: kichwa cha ukurasa kwa visomaji vya skrini. Chaguo-msingi ni "Dashibodi".
- `loading`: vishika-nafasi katika kila sehemu.
- `stats`: takwimu: ramani za sifa za `stat`.
- `chart`: `%{title, x_label, series, data}`, na kwa hiari `note`.
- `ranges`: chaguo za muda za chati: `%{value: …, label: …}`.
- `range`: `value` ya iliyochaguliwa.
- `on_range`: hutuma iliyochaguliwa kama `value`.
- `table_title`: jina la jedwali. Chaguo-msingi ni "Rekodi".
- `rows`: kama kwenye `data_table`.
- `query`: kama kwenye `data_table`.
- `total`: kama kwenye `data_table`.
- `on_sort`: kama kwenye `data_table`.
- `on_page`: kama kwenye `data_table`.
- `on_select`: kama kwenye `data_table`.
- `error`: kama kwenye `data_table`.
- `on_retry`: kama kwenye `data_table`.
- `views`: vichujio vya haraka juu ya jedwali: `%{value: …, label: …}`, na `count` ya hiari.
- `view`: `value` ya iliyochaguliwa.
- `on_view`: hutuma iliyochaguliwa kama `value`.
- `filter`: fomu yenye sehemu ya kutafuta `q`. Bila hiyo hakuna utafutaji.
- `on_filter`: `phx-change` ya utafutaji.
- `on_clear_search`: hutumwa na kitufe cha kufuta cha sehemu ya kutafuta.
- `search_label`: jina la sehemu ya kutafuta. Chaguo-msingi ni "Tafuta".
- `hidden`: `key` za safu wima zisizoonekana.
- `on_column`: inaonyesha menyu ya "Safu wima". Hutuma `key` kama `value`, na `checked`.
- `on_row`: hutumwa na `id` ya safu inapobonyezwa.
- `detail`: safu iliyo kwenye paneli.
- `detail_open`: kama paneli iko wazi.
- `on_detail_open_change`: kama `on_open_change` ya `sheet`; hutuma `open`.
- `detail_title`: kichwa cha paneli. Chaguo-msingi ni "Maelezo".
- `detail_note`: mstari chini ya kichwa cha paneli.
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
- `inner_block`: zaidi ya ukurasa, chini ya jedwali.
- `col`: safu wima ya jedwali, kama kwenye `data_table`.
- `table_actions`: vitufe baada ya menyu ya "Safu wima".
- `bulk`: vitendo juu ya safu zilizochaguliwa, kama kwenye `data_table`.
- `row_menu`: `dropdown_menu_item` za menyu ya safu. `:let` inatoa safu.
- `detail_body`: yaliyomo kwenye paneli, kama fomu. `:let` inatoa safu.
- `detail_footer`: vitufe vya paneli. `:let` inatoa safu.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita menyu ya pembeni, chaguo za chati, vichujio, jedwali na kurasa zake |
| `Enter`, `Space` | Kwenye jina la safu, inafungua safu; kwenye kitufe cha menyu, inafungua menyu |
| `Escape` | Inafunga menyu iliyo wazi au paneli ya safu |
