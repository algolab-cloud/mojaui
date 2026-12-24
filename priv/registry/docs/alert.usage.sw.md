## Usage

```heex
<.alert>
  <:icon><.icon name="info" /></:icon>
  <.alert_title>Angalizo</.alert_title>
  <.alert_description>Mabadiliko yako yamehifadhiwa.</.alert_description>
</.alert>
```

## Composition

```text
alert
├─ :icon
├─ alert_title
└─ alert_description
```

Hakuna sehemu ya kitendo: weka kitufe kwa `class="absolute end-3 top-3"` na uipe tahadhari `relative pe-28`.

## Ufikikaji

Tahadhari ya kawaida ina `role="status"` na ya kuharibu ina `role="alert"`, ambayo kisoma skrini huisoma mara moja. Usitegemee rangi peke yake: sema maana kwenye kichwa.

## Alert au toast

`alert` hubaki kwenye ukurasa karibu na inachohusu. Toast (`sonner`) huripoti jambo lililotokea sasa hivi kisha hutoweka.
