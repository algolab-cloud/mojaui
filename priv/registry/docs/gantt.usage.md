## Usage

Give it an `id`, a `label` and a list of tasks. The server works out the time line, the bars and the lines between them.

```heex
<.gantt
  id="move"
  label="Office move"
  tasks={[
    %{id: "pack", label: "Pack", start: ~D[2026-10-05], end: ~D[2026-10-09], progress: 60},
    %{id: "carry", label: "Carry", start: ~D[2026-10-12], end: ~D[2026-10-13], after: ["pack"]},
    %{id: "open", label: "Open", start: ~D[2026-10-14], milestone: true, after: ["carry"]}
  ]}
/>
```

## Composition

The rows come from `tasks`; the slots change what is in them.

```text
gantt
├── :actions            at the end of the bar over the chart
├── :name               the name of a task
├── :col                a column beside the names
├── :bar                what is on a bar
├── :tooltip_content    the tooltip of a bar
└── :empty              when there are no tasks
```

```heex
<.gantt id="move" label="Office move" tasks={@tasks} on_scale_change="scale" scale={@scale}>
  <:actions><.button phx-click="new">New task</.button></:actions>
  <:col :let={row} label="Who">{row.task[:who]}</:col>
</.gantt>
```

The bar goes to today, one screen of time on or back, and shows a menu of scales with `on_scale_change`:

```elixir
def handle_event("scale", %{"value" => scale}, socket),
  do: {:noreply, assign(socket, scale: scale)}
```

`controls={false}` leaves the bar out.

## Change by hand

`on_change` lets people move and stretch the bars and set the progress. Add `narrow="timeline"` if they should do so on a phone too: the list shown there by default cannot be changed.

```heex
<.gantt id="move" label="Office move" tasks={@tasks} on_change="change" narrow="timeline" />
```

Letting go sends one event. Keep the change with `put_change/2`, from the same module. To refuse it, leave the tasks as they are: the bar goes back by itself.

```elixir
def handle_event("change", %{"end" => last} = params, socket) do
  if last > "2026-10-30" do
    {:noreply, put_flash(socket, :error, "All must be done by 30 October.")}
  else
    {:noreply, update(socket, :tasks, &put_change(&1, params))}
  end
end
```

The event comes from the browser. Check on the server that this person may change this task; `put_change/2` does not look at `locked`.

## Dates

`end` is the last day of the task, not the day after it. A task of one day has the same `start` and `end`. In the event both are ISO strings, such as `"2026-10-13"`.

The line for today follows the server's day in UTC. Pass `today` to use the day where the person is.
