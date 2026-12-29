Takwimu yenye jina, badiliko, maelezo na grafu ndogo ndani ya mstari.

HTML tu, hakuna JavaScript. Takwimu ni wazi kwa kawaida: hakuna fremu wala kadi, ni jina, nambari na, ukitoa `spark`, grafu nyembamba kando yake. `stat_band` huweka takwimu kadhaa kwenye safu; `framed` huchora mpaka na mistari myembamba ya kutenganisha.

```heex
<.stat_band id="overview" cols={4}>
  <.stat label="Simu za leo" value="128" delta="12%" delta_dir="up"
    spark={[12, 18, 15, 22, 30, 28]} spark_label="Simu, siku sita zilizopita" />
  <.stat label="Zilizokosa" value="9" delta="3%" delta_dir="down" delta_good="down" />
  <.stat label="Laini zinazotumika" value="12" of="16" />
</.stat_band>
```

Nambari ni za upana sawa (tabular). `prefix` na `unit` huwekwa ndogo kabla na baada ya nambari (`TZS`, `%`); `of` ni kikomo ("12 kati ya 16").

Badiliko hupakwa rangi kulingana na kama ni habari njema: `delta_dir` husema nambari ilielekea wapi na `delta_good` ni upande gani ni mzuri. Rangi si ishara pekee: mshale huchorwa, na visoma-skrini husikia "Juu 12%" au `delta_label`.

`sparkline` pia ni ya umma. Ni mstari mwembamba (pamoja na eneo hafifu hiari) juu ya nambari, unaoishia kwenye nukta. Hupata rangi yake kutoka `currentColor`. Ni pambo isipokuwa ukitoa `label`, ambayo huifanya picha yenye jina hilo.

`hover="grow"` huacha namba ikue kidogo kielekezi kikiwa juu ya kipimo, au kibodi ikiwa kwenye kiungo chake. Kipimo chenyewe hakisogei.

## Sifa

- `stat_band`: `id`, `cols` (2 hadi 6, kawaida 4), `framed` (uongo kawaida), `class`, `rest`, `inner_block`.
- `stat`: `label` (lazima), `value` (lazima), `prefix`, `unit`, `of`, `of_label`, `note`, `delta`, `delta_dir` (`up`, `down`, `flat`), `delta_good` (`up`, `down`), `delta_label`, `spark`, `spark_label`, `tone` (`default`, `accent`, `alert`, `muted`), `id`, `class`, `rest`, kipande `action`.
- `sparkline`: `points` (lazima), `width`, `height`, `area`, `label`, `class`, `rest`.
- `hover`: `none` au `grow`: namba inakua kidogo chini ya kielekezi.
- `animate`: tarakimu zinazunguka thamani inapobadilika, na grafu inajichora. Inahitaji `id`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Hakuna chochote hapa kinachopata kitovu.
