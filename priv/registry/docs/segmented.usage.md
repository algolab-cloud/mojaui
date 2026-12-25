## Usage

```heex
<.range_buttons label="Period" items={[%{value: "7", label: "7 days"}, %{value: "30", label: "30 days"}]} value="7" on_change="range" />
```

`segmented_tabs/1` takes the same items for switching views.

## Segmented, tabs or toggle group

Use these when the server owns the choice and re-draws the content. `tabs/1` switches panels that are already on the page.
