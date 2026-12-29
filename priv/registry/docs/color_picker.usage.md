## Usage

```heex
<.field :let={c} field={@form[:accent]} label="Accent colour">
  <.color_picker {c} swatches={[{"Coral", "oklch(0.7 0.17 30)"}, {"Leaf", "oklch(0.65 0.15 150)"}]} />
</.field>
```

## In the page

```heex
<.color_picker id="ink" name="ink" variant="inline" format="rgb" alpha label="Colour of the text" />
```

## Only given colours

With `parts={[]}` the swatches are all there is.

```heex
<.color_picker id="label" name="label" parts={[]} swatches={[{"Coral", "oklch(0.7 0.17 30)"}, {"Leaf", "oklch(0.65 0.15 150)"}]} label="Colour of the label" />
```

## Check it before you use it

The value is a text from the browser. Pass it through `valid?/1` before you keep it or write it into a style. `to_hex/1` turns any of the four formats into hex.

## Give it a name

Outside a `field`, set `label`; the button then says the label and the chosen colour.
