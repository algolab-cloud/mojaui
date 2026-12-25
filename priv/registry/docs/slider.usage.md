## Usage

```heex
<.slider id="volume" name="volume" value={40} aria-label="Volume" />
```

A list of numbers gives a handle for each. In a form the field holds the list, and the server gets it back lowest first:

```heex
<.field :let={c} field={@form[:price]} label="Price">
  <.slider {c} min={0} max={500} step={10} min_distance={50} />
</.field>
```

```elixir
def handle_event("filter", %{"filter" => %{"price" => [low, high]}}, socket) do
```

`phx-change` on the form runs while a handle moves. Add `phx-debounce` to the slider when each change costs a query.

## Vertical

```heex
<.slider id="low" name="low" value={60} orientation="vertical" aria-label="Low tones" />
```

## Accessibility

Every handle is a native range input: it is reached with `Tab`, moved with the arrow keys and named on its own. Give a slider a label, a field or an `aria-label`; with several handles that names the group. Show the number as text near the slider when it matters.
