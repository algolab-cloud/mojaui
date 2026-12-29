## Matumizi

```heex
<.field :let={c} field={@form[:accent]} label="Rangi kuu">
  <.color_picker {c} swatches={[{"Matumbawe", "oklch(0.7 0.17 30)"}, {"Jani", "oklch(0.65 0.15 150)"}]} />
</.field>
```

## Ndani ya ukurasa

```heex
<.color_picker id="ink" name="ink" variant="inline" format="rgb" alpha label="Rangi ya maandishi" />
```

## Rangi zilizotolewa tu

Kwa `parts={[]}` zinabaki rangi za kuchagua pekee.

```heex
<.color_picker id="label" name="label" parts={[]} swatches={[{"Matumbawe", "oklch(0.7 0.17 30)"}, {"Jani", "oklch(0.65 0.15 150)"}]} label="Rangi ya lebo" />
```

## Ikague kabla ya kuitumia

Thamani ni maandishi kutoka kwenye kivinjari. Ipitishe kwenye `valid?/1` kabla ya kuihifadhi au kuiandika kwenye style. `to_hex/1` inageuza yoyote kati ya miundo minne kuwa hex.

## Ipe jina

Nje ya `field`, weka `label`; kitufe kinasema lebo na rangi iliyochaguliwa.
