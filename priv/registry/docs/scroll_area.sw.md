Eneo linalosogeza maudhui yake, lenye upau mwembamba wa kusogeza wenye rangi za mandhari.

Daraja A: maandishi ya HTML tu, hakuna JavaScript, na hakuna upau wa kusogeza wa kwetu. Ni kipengele cha kawaida chenye `overflow: auto` na sifa za kawaida `scrollbar-width` na `scrollbar-color`, kwa hiyo usogezaji wa kivinjari chenyewe (gurudumu, mguso, vitufe) unahifadhiwa. Hii inatofautiana na ile ya shadcn, inayochora upau wake kwa Radix.

```heex
<.scroll_area class="h-72 w-48 rounded-md border" label="Lebo">
  <div class="p-4">…</div>
</.scroll_area>
```

Lipe eneo ukubwa (`h-72`, `max-h-96`, `w-96`); linasogeza maudhui yakiwa makubwa kuliko eneo. `orientation` huchagua mhimili: `vertical` (kawaida), `horizontal` au `both`.

Eneo linaweza kupewa kitovu (`tabindex="0"`) na lina jina (`role="region"` pamoja na `aria-label`), kwa hiyo mtu anayetumia kibodi anaweza kulisogeza kwa vitufe vya mishale (na eneo la wima pia kwa `Page Up`, `Page Down`, `Home` na `End`), na msomaji wa skrini hutaja ni nini. `label` kwa kawaida ni "Eneo linaloweza kusogezwa" lililotafsiriwa; weka jina mahususi zaidi ukurasa ukiwa na maeneo kadhaa.

## Sifa

- `orientation`: mhimili unaosogeza: `vertical`, `horizontal` au `both`.
- `label`: jina la eneo kwa teknolojia saidizi (`aria-label`). Kwa kawaida ni "Eneo linaloweza kusogezwa" lililotafsiriwa.
- `class`: madarasa ya ziada, yanaunganishwa mwisho. Lipe eneo ukubwa hapa.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha eneo.
- `inner_block`: maudhui yanayosogezwa.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamisha kitovu ndani ya eneo na nje yake |
| `ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight` | Husogeza eneo lenye kitovu kidogo kwenye mhimili unaosogezwa |
| `PageUp`, `PageDown`, `Space`, `Home`, `End` | Husogeza eneo la wima kwa ukurasa mmoja, au hadi mwanzo au mwisho |
