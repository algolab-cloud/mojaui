Ukurasa wa programu wenye menyu ya pembeni ya ngazi mbili, na utafutaji juu yake.

Sehemu tayari. Fremu ni ya `sidebar_simple`. Kipengele chenye `children` kina ngazi ya pili: `submenus="collapsible"` inaifungua na kuifunga, `submenus="open"` inaionyesha wakati wote.

```heex
<.sidebar_submenus id="app" brand="Mwongozo" items={@items} current={@page}
  search={@q} on_search="search">
  …ukurasa…
</.sidebar_submenus>
```

Menyu ndogo ya ukurasa wa sasa inaanza ikiwa wazi; vivyo hivyo yenye `open: true`. Baada ya hapo kivinjari kinakumbuka zilizo wazi.

## Utafutaji

Toa `search` (kinachoandikwa) na `on_search`, inayotuma `q`. Mfumo wako unajibu kwa `items` zinazolingana. Wakati `search` ina maneno, menyu ndogo zote zinaonekana. Kama hakuna kinacholingana, inasema hivyo.

`sub_nav`, menyu ya ngazi mbili, na `sidebar_search` ni za sehemu nyingine pia.

## Sifa

### sidebar_submenus

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `items`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`, au zenye `children`: orodha ya namna hiyohiyo. Kwa hiari `count` na `open`.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `submenus`: kama ngazi ya pili inafunguka na kufungwa, au inaonekana wakati wote.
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

### sub_nav

- `id`: id ya sehemu.
- `items`: kama kwenye `sidebar_submenus`.
- `current`: `id` ya kipengele cha ukurasa unaoonyeshwa.
- `sb`: kinachotolewa na `:let` ya `sidebar`.
- `submenus`: kama kwenye `sidebar_submenus`.
- `rail`: kwa menyu ya pembeni inayokunjwa kuwa aikoni: hapo menyu ndogo inafunguka kando ya aikoni yake.

### sidebar_search

- `id`: id ya fomu.
- `value`: kinachoandikwa.
- `on_search`: `phx-change` ya utafutaji. Hutuma `q`.
- `target`: `phx-target` ya `on_search`.
- `label`: jina lake. Chaguo-msingi ni "Tafuta".
- `class`: madarasa ya ziada, yanaunganishwa mwisho.

### nav_skeleton

- `rows`: idadi ya mistari.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Ctrl + B`, `⌘ + B` | Inakunja au kufungua menyu ya pembeni; kwenye simu, inafungua au kufunga paneli |
| `Tab` | Inapita kitufe cha menyu, njia ya ukurasa, viungo vya menyu na kitufe cha akaunti |
| `Enter`, `Space` | Kwenye kitufe cha akaunti, inafungua menyu yake |
| `Escape` | Inafunga menyu ya akaunti, au paneli kwenye simu |
