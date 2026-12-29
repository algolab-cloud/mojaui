## Matumizi

Chaguo ni `{label, value}`, au `{label, value, children}` kwa lenye ngazi chini yake.

```heex
<.cascader
  id="place"
  name="place"
  label="Kata"
  levels={["Mkoa", "Wilaya", "Kata"]}
  options={[
    {"Dar es Salaam", "dar", [{"Ilala", "ilala", [{"Upanga", "upanga"}, {"Kariakoo", "kariakoo"}]}]},
    {"Arusha", "arusha", [{"Karatu", "karatu", [{"Rhotia", "rhotia"}]}]}
  ]}
/>
```

## Ngazi kando kwa kando

```heex
<.cascader id="goods" name="goods" view="columns" any_level clearable label="Bidhaa" options={[{"Paa", "roof", [{"Mabati", "sheets"}, {"Misumari", "nails"}]}]} />
```

`any_level` inamruhusu mtu achague kundi zima pia. Kwenye simu ngazi zinabaki moja baada ya nyingine.

## Thamani moja, isiyojirudia

Fomu inatuma `value` ya chaguo lililochaguliwa, si ngazi za juu yake; `path/2` inatoa hizo. Kila thamani lazima iwe ya pekee kwenye mti mzima, kwa hiyo tumia id na si jina: sehemu mbili zinaweza kuwa na jina moja.

## Orodha ndefu sana

Mti mzima unaenda kwenye kivinjari. Zaidi ya chaguo elfu kadhaa, tafuta kwenye seva kwa `combobox/1`.
