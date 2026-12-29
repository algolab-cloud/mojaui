Kile ambacho orodha au jedwali linaonyesha likiwa halina safu: hakuna kitu bado, imeshindwa, au inapakia.

Maandishi ya HTML tu, hakuna JavaScript. Orodha huwa katika moja ya hali nne: safu zake, au moja ya hizi tatu. Onyesha moja yao mahali pa safu, kamwe si fremu tupu.

```heex
<.list_skeleton :if={@loading} />
<.list_error :if={@error} on_retry="reload" />
<.list_empty :if={@calls == []} title="No calls yet" />
```

`list_empty` ni aikoni, kichwa, mstari wa maelezo na kitendo kisicho cha lazima, imejengwa kwa sehemu za `empty`. Itumie kwa orodha isiyo na kitu bado na pia kwa vichujio visivyopata kitu, na maandishi yaseme ni ipi kati ya hizo.

`list_error` ni ujumbe wenye kitufe cha "Jaribu tena" kinachotuma `on_retry`. Ina `role="alert"`, kwa hiyo inatangazwa inapotokea.

`list_skeleton` ni safu za muda (`rows`) zenye maandishi yaliyofichwa "Inapakia".

Hazina mpaka wake: orodha, kadi au jedwali linalozizunguka ndilo lenye mpaka. Kila maandishi yana chaguo-msingi lililotafsiriwa; pitisha yako kupitia `dgettext` ili kusema orodha ina nini.

## Sifa

### list_empty

- `icon`: jina la `icon/1` kwenye kigae.
- `title`: kichwa. Kawaida ni "Hakuna kitu hapa bado" iliyotafsiriwa.
- `description`: mstari chini ya kichwa.
- `size`: `sm` huchukua nafasi ndogo, kwa orodha iliyo ndani ya kadi au safu wima.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.
- `action`: kitufe chini ya maandishi, kama "Futa vichujio" au "Ongeza cha kwanza".

### list_error

- `message`: ujumbe. Kawaida ni "Imeshindwa kupakia. Angalia mtandao kisha ujaribu tena." iliyotafsiriwa.
- `on_retry`: jina la tukio au `%JS{}` ya kitufe cha "Jaribu tena". Bila hiyo hakuna kitufe.
- `target`: `phx-target` ya `on_retry`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.

### list_skeleton

- `rows`: idadi ya safu za muda.
- `cols`: mistari ya muda kwa kila safu. Skrini nyembamba inaonyesha miwili.
- `label`: maandishi yaliyofichwa. Kawaida ni "Inapakia" iliyotafsiriwa.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. Kitufe cha "Jaribu tena" na kitendo ni vitufe vya kawaida.
