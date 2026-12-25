Orodha ya ujumbe inayoweza kusogezwa ambayo hufuata ujumbe mpya zaidi.

HTML pamoja na hook iliyowekwa pamoja (`phx-hook=".MessageScroller"`),
hakuna UI SDK. Msomaji wa matukio unaendeshwa na LiveView `stream`:

```heex
<.message_scroller id="chat" class="h-96">
  <.message_scroller_viewport>
    <.message_scroller_content id="chat-messages" phx-update="stream">
      <.message_scroller_item :for={{dom_id, m} <- @streams.messages} id={dom_id}>
        <.message>…</.message>
      </.message_scroller_item>
    </.message_scroller_content>
  </.message_scroller_viewport>
  <.message_scroller_button />
</.message_scroller>
```

Hook inashika sheria tatu:

- **Hufuata tu msomaji akiwa chini.** Vipengele vipya na maudhui yanayokua
  (jibu linalotiririka, picha inayopakia) huvuta mwonekano hadi mwisho tu
  msomaji akiwa ndani ya `threshold` ya saizi za chini. Msomaji anaposogea
  juu, hakuna kinachosogeza mwonekano.
- **Huhifadhi nafasi ujumbe wa zamani unapowekwa juu.** Kipengele kilicho na
  `scroll_anchor` — vinginevyo kipengele cha kwanza — hubaki mahali pake
  vipengele vinapoingizwa juu yake.
- **Huonyesha kitufe cha kuruka.** Msomaji akiwa mbali na chini, kila
  `message_scroller_button` ya `direction="end"` huonekana
  (`data-active="true"`); husogea hadi mwisho kwa utulivu, au mara moja
  chini ya mwendo uliopunguzwa. Kitufe cha `direction="start"` huonekana
  msomaji akiwa mbali na juu.

Ukiweka `anchor_turns`, kipengele kipya chenye `scroll_anchor` huanza zamu mpya:
huenda juu ya mwonekano, chini ya mistari ya mwisho ya yaliyotangulia, na jibu
hukua kwenye nafasi iliyo chini yake. Jibu likijaza mwonekano, mwisho hufuatwa
kama kawaida. Weka alama kwenye ujumbe wa msomaji mwenyewe: huenda juu hata kama
alikuwa amesogea mbali. Kupakia ujumbe wa zamani, na kufungua mazungumzo,
hakuanzishi zamu.

Mwangaza wa chini wa mwonekano hufifia kwa uwiano na umbali uliosalia —
`scroll-fade-b` ya shadcn kama `mask-image` inayofuatwa na hook. Maudhui ni
`role="log"` yenye `aria-live="polite"`: ujumbe mpya hutangazwa na visoma
skrini. Jibu linalotiririka lingesomwa kipande kwa kipande: weka
`announce={false}` kwenye maudhui, na useme kwamba liko tayari katika
`role="status"` nje ya orodha.

## Sifa

- `message_scroller`: `id` (lazima), `auto_scroll` (kweli kawaida),
  `threshold` (pikseli 40), `anchor_turns` (uongo kawaida), `class`, `rest`, `inner_block`.
- `message_scroller_viewport`: `class`, `rest`, `inner_block`.
- `message_scroller_content`: `id` (kwa `phx-update="stream"`),
  `announce` (kweli kawaida; `false` maandishi yanapotiririka), `class`, `rest`, `inner_block`.
- `message_scroller_item`: `id`, `scroll_anchor` (uongo kawaida), `class`,
  `rest`, `inner_block`.
- `message_scroller_button`: `direction` (`end`/`start`), `variant`
  (`secondary` kawaida), `size` (`icon-sm` kawaida), `label`, `class`,
  `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Kitufe cha kuruka ni `button` ya kawaida: `Tab`
hukifikia, `Enter` au `Space` huamilisha. Mwonekano husogea kwa `PageDown`,
`PageUp` na vitufe vya mishale unapokuwa na kitovu.
