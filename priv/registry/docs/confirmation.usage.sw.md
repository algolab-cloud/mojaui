## Matumizi

```heex
<.item variant="outline" size="sm" role="group" aria-labelledby="ask-title">
  <.item_content>
    <.item_title id="ask-title">Nitume vikumbusho 14 kwa barua pepe?</.item_title>
    <.item_description>Kwa wateja wenye ankara ya zamani.</.item_description>
  </.item_content>
  <.item_actions>
    <.button variant="outline" size="sm" phx-click="answer" phx-value-answer="no">Kataa</.button>
    <.button size="sm" phx-click="answer" phx-value-answer="yes">Ruhusu</.button>
  </.item_actions>
</.item>
```

Uliza kwenye seva na usubiri huko: msaidizi asiendelee hadi jibu lifike. Kagua nani anajibu, kama kwa tukio lingine lolote.

Baada ya jibu, onyesha `trace_step` mahali hapo hapo. Tumia hali ya `skipped` kwa kilichokataliwa.

## Muundo

```text
item
├── item_media
├── item_content
│   ├── item_title
│   └── item_description
└── item_actions
    └── button
trace_step (baada ya jibu)
```

## Ufikikaji

Swali ndilo jina la kundi, kwa hiyo vitufe husomwa pamoja nalo. Vitufe vikitoweka, hamishia kitovu kwenye matokeo, kama mfano unavyofanya.
