## Matumizi

```heex
<.calendar id="due" value={@due} on_change="due_changed" />
```

`value` ni tarehe ya ISO au `Date`. `month` huchagua mwezi unaoonyeshwa kwanza.

```heex
<.calendar id="stay" mode="range" months={2} value={@stay} on_change="stay_changed" />
```

`mode="multiple"` na `mode="range"` hupokea na kutuma orodha ya tarehe: `["2026-10-12", "2026-10-16"]`. Kipindi kinaweza pia kuwa `Date.Range` au `{from, to}`. Seva huarifiwa mara moja, siku zote mbili za mwisho zikichaguliwa.

## Ufikikaji

Gridi ni kituo kimoja cha tab: mishale husogea kwa siku na wiki, `PageUp` na `PageDown` kwa mwezi. Katika kipindi, `Escape` huondoa siku ya kwanza ambayo bado haina ya mwisho. `show_week_numbers` pia huipa kila safu jina kwa visoma skrini.

## Calendar au date picker

Tumia `calendar` mwezi ukitakiwa ubaki kwenye ukurasa. Tumia `date_picker` kwa sehemu inayoufungua, na `date_input` watu wanapoandika tarehe.
