Ukurasa wa mipangilio: sehemu zake pembeni, mistari yenye kidhibiti kimoja kila mmoja, na upau wa kuhifadhi.

Sehemu tayari. Sehemu za mipangilio ni viungo, kwa hiyo kila moja ina anwani yake. Pale nafasi ni nyembamba kuliko 48rem ni mstari mmoja unaosogea.

Sehemu ni `%{id: …, label: …, icon: …}` yenye `navigate`, `patch` au `href`.

`settings_group` ni kundi moja la mistari na kichwa chake; `danger` inaonyesha kundi la mambo yasiyoweza kurudishwa. `setting` ni mstari mmoja: ni nini mwanzoni, na kidhibiti chake mwishoni. `save_bar` inabaki chini ya kinachosogea wakati kuna cha kuhifadhi; mfumo wako unasema lini.

## Sifa

### app_settings

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `sections`: ramani `%{id: …, label: …, icon: …}` zenye `navigate`, `patch` au `href`.
- `section`: `id` ya sehemu inayoonyeshwa.
- `title`: kichwa cha ukurasa. Chaguo-msingi ni "Mipangilio".
- `description`: mstari chini ya kichwa.
- `loading`: vishika-nafasi mahali pa sehemu.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `actions`: vitufe kando ya kichwa.
- `inner_block`: sehemu yenyewe: `settings_group`.

### settings_group

- `title`: kichwa cha kundi.
- `description`: mstari chini ya kichwa.
- `danger`: kwa mambo yasiyoweza kurudishwa.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `inner_block`: mistari: `setting`.

### setting

- `label`: jina la mpangilio.
- `description`: mstari kuhusu mpangilio.
- `for`: id ya kidhibiti, ambayo inafanya jina kuwa lebo yake.
- `stacked`: kidhibiti chini ya jina pale nafasi ni ndogo, kwa sehemu ya kuandika.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `inner_block`: kidhibiti.

### save_bar

- `form`: id ya fomu inayotumwa na "Hifadhi".
- `text`: chaguo-msingi ni "Una mabadiliko ambayo hayajahifadhiwa."
- `on_discard`: inaonyesha "Acha mabadiliko" na kutuma tukio hili.
- `target`: `phx-target` ya `on_discard`.
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Tab` inapita sehemu na vidhibiti.
