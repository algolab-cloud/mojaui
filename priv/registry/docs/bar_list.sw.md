Orodha ya paa za mlalo zilizopangwa kwa cheo: jina, njia yenye kujaza, thamani na sehemu yake.

HTML tu, hakuna JavaScript. Wazi kwa kawaida (bila fremu); `framed` huchora mpaka. Njia ni `rounded-full`, nambari ni za upana sawa, na paa pana zaidi ni thamani kubwa zaidi.

```heex
<.bar_list
  id="who-answered"
  title="Nani alipokea leo"
  note="Simu"
  items={[
    %{label: "Neema Mushi", value: 3},
    %{label: "Msaidizi wa AI", value: 5, tone: "primary", display: "simu 5"}
  ]}
/>
```

Kila kipengele ni ramani yenye `:label` na `:value` (nambari), na hiari `:display` (thamani kama maandishi, mfano "TZS 1.2M") na `:tone` (`"chart-1"` hadi `"chart-5"`, au `"primary"`). Sehemu ni sehemu ya thamani katika jumla ya thamani zote. Bila vipengele, `empty` huonyeshwa badala ya orodha.

`title` ni kichwa na pia jina la orodha kwa teknolojia saidizi. Paa ni pambo: thamani na sehemu ziko kwenye maandishi kando yake.

`hover="dim"` hufifisha pau nyingine kielekezi kikiwa kwenye mstari. Maneno yanabaki kama yalivyo.

## Sifa

- `bar_list`: `title` (lazima), `items` (lazima), `note`, `show_share` (kweli kawaida), `framed` (uongo kawaida), `empty`, `id`, `class`, `rest`.
- `hover`: `none` au `dim`: pau nyingine zinafifia kielekezi kikiwa kwenye mstari.
- `animate`: pau zinajaa kutoka mwanzo orodha inapoonekana mara ya kwanza.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Hakuna chochote hapa kinachopata kitovu.
