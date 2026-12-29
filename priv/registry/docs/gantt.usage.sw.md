## Matumizi

Ipe `id`, `label` na orodha ya kazi. Seva hupata mstari wa muda, pau na mistari kati yake.

```heex
<.gantt
  id="move"
  label="Kuhamisha ofisi"
  tasks={[
    %{id: "pack", label: "Kufunga", start: ~D[2026-10-05], end: ~D[2026-10-09], progress: 60},
    %{id: "carry", label: "Kubeba", start: ~D[2026-10-12], end: ~D[2026-10-13], after: ["pack"]},
    %{id: "open", label: "Kufungua", start: ~D[2026-10-14], milestone: true, after: ["carry"]}
  ]}
/>
```

## Muundo

Mistari hutoka kwenye `tasks`; nafasi hubadilisha kilichomo.

```text
gantt
├── :actions            mwisho wa upau juu ya chati
├── :name               jina la kazi
├── :col                safu kando ya majina
├── :bar                kilicho kwenye pau
├── :tooltip_content    kidokezo cha pau
└── :empty              pasipo kazi
```

```heex
<.gantt id="move" label="Kuhamisha ofisi" tasks={@tasks} on_scale_change="scale" scale={@scale}>
  <:actions><.button phx-click="new">Kazi mpya</.button></:actions>
  <:col :let={row} label="Nani">{row.task[:who]}</:col>
</.gantt>
```

Upau huenda leo, skrini moja ya muda mbele au nyuma, na huonyesha menyu ya vipimo ukiwa na `on_scale_change`:

```elixir
def handle_event("scale", %{"value" => scale}, socket),
  do: {:noreply, assign(socket, scale: scale)}
```

`controls={false}` huacha upau.

## Kubadilisha kwa mkono

`on_change` huwaruhusu watu kusogeza na kuvuta pau, na kuweka maendeleo. Ongeza `narrow="timeline"` ikiwa wafanye hivyo kwenye simu pia: orodha inayoonyeshwa hapo kwa kawaida haiwezi kubadilishwa.

```heex
<.gantt id="move" label="Kuhamisha ofisi" tasks={@tasks} on_change="change" narrow="timeline" />
```

Kuachia hutuma tukio moja. Hifadhi badiliko kwa `put_change/2`, ya moduli hiyohiyo. Kulikataa, acha kazi zilivyo: pau hurudi yenyewe.

```elixir
def handle_event("change", %{"end" => last} = params, socket) do
  if last > "2026-10-30" do
    {:noreply, put_flash(socket, :error, "Yote yaishe kufikia tarehe 30 Oktoba.")}
  else
    {:noreply, update(socket, :tasks, &put_change(&1, params))}
  end
end
```

Tukio hutoka kwenye kivinjari. Hakikisha kwenye seva kwamba mtu huyu anaruhusiwa kubadilisha kazi hii; `put_change/2` haiangalii `locked`.

## Tarehe

`end` ni siku ya mwisho ya kazi, si siku inayofuata. Kazi ya siku moja ina `start` na `end` sawa. Kwenye tukio zote mbili ni maneno ya ISO, kama `"2026-10-13"`.

Mstari wa leo hufuata siku ya seva kwa UTC. Toa `today` kutumia siku ya mahali alipo mtu.
