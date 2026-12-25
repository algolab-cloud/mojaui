## Matumizi

```heex
<.slider id="volume" name="volume" value={40} aria-label="Sauti" />
```

Orodha ya namba hutoa kishikio kwa kila moja. Ndani ya fomu, uga hushika orodha hiyo, na seva huipata ikianza na ndogo:

```heex
<.field :let={c} field={@form[:price]} label="Bei">
  <.slider {c} min={0} max={500} step={10} min_distance={50} />
</.field>
```

```elixir
def handle_event("filter", %{"filter" => %{"price" => [low, high]}}, socket) do
```

`phx-change` ya fomu hufanya kazi kishikio kinaposogea. Ongeza `phx-debounce` kwenye kitelezi kila badiliko likihitaji kuuliza hifadhidata.

## Wima

```heex
<.slider id="low" name="low" value={60} orientation="vertical" aria-label="Sauti nene" />
```

## Ufikikaji

Kila kishikio ni input asilia ya range: hufikiwa kwa `Tab`, husogezwa kwa vitufe vya mshale na kina jina lake. Kipe kitelezi lebo, field au `aria-label`; vikiwa vishikio kadhaa, hilo ni jina la kundi. Onyesha namba kama maandishi karibu na kitelezi inapokuwa muhimu.
