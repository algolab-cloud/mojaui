Dirisha la mipangilio lenye menyu ya pembeni ya sehemu ndani yake.

Sehemu tayari juu ya `dialog` na sehemu za `sidebar`. Sehemu za mipangilio ziko pembeni; kwenye simu ni mstari mmoja unaosogea, juu ya sehemu yenyewe.

Sehemu ni `%{id: "sound", label: "Sauti", icon: "bell"}`. `on_section` hutuma `id`; mfumo wako unabadilisha `section` na yaliyomo. Dirisha linabaki na ukubwa uleule, kwa hiyo haliruki kati ya sehemu.

## Sifa

### sidebar_dialog

- `id`: id ya dirisha. Vitambulisho vya sehemu zake vinatokana nayo.
- `title`: jina la dirisha, juu ya sehemu.
- `description`: husomwa na kisomaji cha skrini baada ya kichwa.
- `sections`: ramani `%{id: …, label: …, icon: …}`.
- `section`: `id` ya sehemu inayoonyeshwa.
- `on_section`: hutuma `id` sehemu inapobonyezwa.
- `target`: `phx-target` ya matukio.
- `open`: kama kwenye `dialog`.
- `on_open_change`: kama kwenye `dialog`.
- `loading`: vishika-nafasi mahali pa sehemu.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `trigger`: maneno ya kitufe kinacholifungua.
- `inner_block`: yaliyomo ya sehemu.
- `footer`: vitufe vinavyobaki chini wakati yaliyomo yanasogea.

## Kibodi

Mtindo: Dialog (Modal)

| Kitufe | Kitendo |
|---|---|
| `Tab` | Inapita sehemu, yaliyomo na kitufe cha kufunga, na inabaki ndani |
| `Enter`, `Space` | Kwenye sehemu, inaionyesha |
| `Escape` | Inafunga dirisha na kurudisha umakini kwenye kitufe kilicholifungua |
