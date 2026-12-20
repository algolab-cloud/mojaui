Faili, picha au kiungo kilichoambatishwa kwenye ujumbe au fomu, pamoja na hali yake.

Daraja A: HTML tu, hakuna JavaScript. Sura ni ya `attachment` ya shadcn/ui new-york v4.

```heex
<.attachment state="uploading" id="a1">
  <.attachment_media><.spinner /></.attachment_media>
  <.attachment_content>
    <.attachment_title>report.pdf</.attachment_title>
    <.attachment_description>42%</.attachment_description>
  </.attachment_content>
</.attachment>
```

`state` ni `idle` (sanduku la kuangushia lenye mstari mkato), `uploading`, `processing`, `error` au `done`. Ikoni hupepesa wakati faili inapakiwa au inachakatwa; hali hizo mbili huweka `aria-busy="true"`. Hali ya `error` hufanya mpaka na maelezo kuwa mekundu. `attachment_trigger` hufanya kiambatisho kizima kuwa kitufe au kiungo; `label` yake ni lazima kwa sababu haina maandishi yake. `attachment_group` ni safu inayosogea upande; hupokea kitovu ili kibodi iweze kuisogeza. Ipe jina kwa `aria-label`.

## Sifa

- `attachment`: `id`, `state` (`done` kawaida), `size` (`default`, `sm`, `xs`), `orientation` (`horizontal`, `vertical`), `class`, `rest`, `inner_block`.
- `attachment_media`: `variant` (`icon`, `image`), `class`, `rest`, `inner_block`.
- `attachment_content`, `attachment_title`, `attachment_description`, `attachment_actions`, `attachment_group`: `class`, `rest`, `inner_block`.
- `attachment_action`: `variant` (`ghost` kawaida), `size` (`icon-xs` kawaida), `label` (lazima kwa saizi za ikoni), `class`, `rest`.
- `attachment_trigger`: `label` (lazima), `navigate`, `patch`, `href`, `type`, `class`, `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Kichocheo na vitendo ni vitufe au viungo vya kawaida: `Tab` huvifikia, `Enter` au `Space` huviamilisha. `Tab` pia hufikia `attachment_group`, ambayo husogea kwa vitufe vya mishale.
