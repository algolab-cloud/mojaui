## Usage

Give the area a size and a `label`, so keyboard users can reach and scroll it.

```heex
<.scroll_area id="notes" label="Call notes" class="h-72 w-64 rounded-md border">
  <div class="p-4">Notes</div>
</.scroll_area>
```

Use `orientation="horizontal"` or `"both"` for wide content.
