## Usage

```heex
<.label for="quantity">Quantity</.label>
<.number_input id="quantity" name="quantity" value={1} min={1} max={10} />
```

## Accessibility

The step buttons have their own names, which you can change with `decrease_label` and `increase_label`. Use a plain `input/1` for codes and phone numbers: they are not quantities.
