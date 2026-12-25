Matukio kwa mpangilio wa muda, yaliyopangwa kwa siku.

Daraja A: HTML na CSS tu, hakuna JavaScript. Weka `timeline_item` moja kwa kila tukio ndani ya `timeline`, kwa mpangilio wa kuonyesha:

```heex
<.timeline id="history" label="Historia">
  <.timeline_item :for={event <- @events} id={"event-#{event.id}"} at={event.at} icon="phone" title={event.title}>
    {event.text}
  </.timeline_item>
</.timeline>
```

Ukitumia mtiririko (stream) wa LiveView, weka `phx-update="stream"` kwenye `timeline` na upe kila tukio `id` ya DOM ya mtiririko. Kila tukio lina kichwa cha siku yake na kanuni ndogo ya `<style>` inayoficha kichwa tukio lililotangulia likiwa la siku hiyo hiyo, kwa hiyo kivinjari huonyesha kila siku mara moja tangu mwanzo, hata matukio yanapoongezwa, kuhamishwa au kuondolewa. Programu yenye sera ya usalama inayokataza mitindo ya ndani itaonyesha kichwa kwenye kila tukio.

Saa zinaonyeshwa kama zilivyotolewa: toa `at` kwa saa za eneo la msomaji, na `today` pia pale tarehe ya eneo hilo inapoweza kutofautiana na ya UTC.

## Sifa

### timeline

- `id`: `id` ya orodha, inahitajika.
- `label`: jina la orodha. Bila hiyo ni "Matukio kwa mfuatano".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine kwenye `<ol>`, kama `phx-update="stream"`.
- `inner_block`: sehemu za `timeline_item`.

### timeline_item

- `id`: inahitajika kwenye mtiririko.
- `at`: `DateTime`, `NaiveDateTime` au `Date`. Tarehe haionyeshi saa.
- `today`: tarehe ya msomaji, kwa "Leo" na "Jana". Bila hiyo ni leo kwa UTC.
- `day_label`: hubadilisha kichwa cha siku.
- `time_label`: hubadilisha saa, kama "sasa hivi".
- `icon`: jina la aikoni ya Lucide ya alama.
- `title`: kichwa cha tukio.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `avatar`: picha ya mtu badala ya aikoni.
- `inner_block`: maandishi ya tukio.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |

Haina vitufe vyake. Viungo na vitufe vilivyo ndani ya tukio hufikiwa kwa `Tab`.
