Hatua zenye namba za kazi ndefu, zikionyesha kilichokamilika na mtu alipo.

Daraja A: alama tu, hakuna JavaScript. `:step` moja kwa kila hatua, kwa mpangilio:

```heex
<.stepper value={@step} label="Usanidi">
  <:step label="Akaunti" patch="?step=1" />
  <:step label="Anwani" patch="?step=2" />
  <:step label="Maelezo" optional patch="?step=3" />
</.stepper>
```

`value` ni hatua ya sasa: namba yake, ukianzia 1, au `value` yake. Hatua zilizo kabla yake zimekamilika na zilizo baada yake bado. `value` iliyopita hatua ya mwisho ina maana zote zimekamilika. Hatua inaweza pia kusema `done` yenyewe, mpangilio ukiwa huru, na `error` inapohitaji marekebisho.

Hatua yenye `navigate`, `patch` au `href` ni kiungo; bila hizo ni maandishi tu. Stepper ya mlalo kwenye skrini nyembamba (chini ya 640 px) huwa "2 kati ya 5" pamoja na jina la hatua ya sasa na mstari mwembamba; ya wima hubaki ilivyo.

## Sifa

- `id`: `id` ya kipengele, si lazima.
- `label`: jina la orodha ya hatua. Bila hiyo ni neno "Hatua".
- `value`: hatua ya sasa: namba yake ukianzia 1, au `value` ya `:step` yake.
- `orientation`: `horizontal` huweka hatua kwa upana, `vertical` kwa kushuka.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `step`: hatua moja, yenye `label`, `value`, `description`, `optional`, `error`, `done`, `navigate`, `patch` na `href`.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |

Haina vitufe vyake. `Tab` husogea kati ya hatua ambazo ni viungo na `Enter` hufuata kiungo.
