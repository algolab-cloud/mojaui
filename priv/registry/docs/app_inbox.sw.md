Kikasha: folda, orodha ya ujumbe, na ulio wazi kando yake wa kusoma na kujibu.

Sehemu tayari. Inafuata upana iliyopewa: kuanzia 64rem folda ziko pembeni, kuanzia 48rem orodha na ujumbe vinagawana ukurasa, na chini ya hapo kimoja kinaonekana kwa wakati, na kitufe cha kurudi kwenye orodha.

Folda ni `%{id: …, label: …, icon: …}` na `count` ya hiari. Ujumbe ni `%{id: …, from: …, subject: …, time: …}`, na kwa hiari `preview`, `email`, `unread` na `tags` (orodha ya maneno). Zote zinapokea `navigate`, `patch` au `href`, kwa hiyo kila moja ina anwani na kitufe cha nyuma cha kivinjari kinafanya kazi.

Ipe sehemu hii urefu: orodha na ujumbe kila kimoja kinasogea mahali pake.

## Sifa

### app_inbox

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `folders`: folda, au bila.
- `folder`: `id` ya folda iliyo wazi.
- `messages`: ujumbe wa orodha, kwa mpangilio.
- `message`: ujumbe ulio wazi, kama mmoja wa `messages`.
- `back`: njia ya orodha, inayofunguliwa na kitufe cha kurudi pale kimoja tu kinaonekana.
- `search`: kinachoandikwa kwenye utafutaji. `nil` inaacha utafutaji.
- `on_search`: `phx-change` ya utafutaji. Hutuma `q`.
- `unread`: kama ujumbe usiosomwa tu unaonekana.
- `on_unread`: inaonyesha chaguo "Zote" au "Haujasomwa". Hutuma `value`: `all` au `unread`.
- `target`: `phx-target` ya matukio.
- `loading`: vishika-nafasi mahali pa orodha.
- `error`: ujumbe mahali pa orodha, au `true`.
- `on_retry`: inaonyesha "Jaribu tena" kando ya `error`.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `folders_top`: juu ya folda, kama kitufe cha kuandika.
- `body`: maandishi ya ujumbe ulio wazi. `:let` inatoa ujumbe.
- `actions`: vitufe juu ya ujumbe ulio wazi. `:let` inautoa.
- `reply`: chini ya ujumbe ulio wazi, kama fomu. `:let` inautoa.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Tab` inapita folda, utafutaji, orodha na ujumbe ulio wazi; `Enter` inafungua ujumbe.
