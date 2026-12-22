Ukurasa wa programu wenye menyu ya pembeni ya safu mbili: sehemu, na orodha ya iliyochaguliwa.

Sehemu tayari, daraja A. Fremu ni ya `sidebar_simple`. Safu nyembamba ya aikoni inachagua sehemu; kando yake ni orodha ya sehemu hiyo, yenye utafutaji na swichi ya "Zisizosomwa tu" pale mfumo wako unapozitoa. Ikikunjwa, aikoni tu zinabaki. Kwenye simu ni paneli moja: sehemu kwanza, kisha orodha.

## Sifa

### sidebar_columns

- `id`: vitambulisho vya sehemu zake vinatokana nayo. Menyu ya pembeni ni `<id>-sidebar`.
- `sections`: ramani `%{id: …, label: …, icon: …}`: safu nyembamba.
- `section`: `id` ya sehemu iliyochaguliwa.
- `on_section`: jina la tukio au `%JS{}`; hutuma `id` ya sehemu.
- `entries`: orodha ya sehemu iliyochaguliwa: ramani `%{title: …}`, na `sub`, `value`, `unread`, `current` na `navigate`, `patch` au `href`.
- `search`: kinachotafutwa. `nil` inaacha sehemu ya kutafuta.
- `on_search`: `phx-change` ya fomu ya kutafuta; hutuma `q`.
- `unread`: kama zisizosomwa tu zinaonekana. `nil` inaacha swichi.
- `on_unread`: jina la tukio au `%JS{}` la swichi.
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
