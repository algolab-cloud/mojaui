# Charts

There are two ways. Small charts are drawn by the server in plain HTML. Larger ones, with a tooltip that follows the pointer, are drawn in the browser by Apache ECharts.

| You want | Use | JavaScript |
|---|---|---|
| Columns over hours or days | [time_chart](/components/time_chart) | None |
| Names with a bar each | [bar_list](/components/bar_list) | None |
| Steps that lose people on the way | [funnel_chart](/components/funnel_chart) | None |
| A figure with a small line beside it | [stat](/components/stat) | None |
| Lines, areas, pies, radar, a tooltip | [chart](/components/chart) | ECharts, from npm |

## A first chart

```sh
mix moja_ui.add time_chart
```

```heex
<.time_chart
  id="orders-by-day"
  title="Orders by day"
  x_label="Day"
  series={[%{name: "Shop", color: "chart-1"}, %{name: "Online", color: "chart-2"}]}
  data={[
    %{label: "Mon", values: [12, 5]},
    %{label: "Tue", values: [18, 7]},
    %{label: "Wed", values: [9, 11]}
  ]}
/>
```

Each entry of `data` is one column, with a value for each series. That is all: it works before any script has loaded.

<!-- example: time_chart/calls_by_hour -->

## Bring in ECharts

The `chart` component draws with ECharts, which you add yourself. An app without such charts then carries none of it.

```sh
mix moja_ui.add chart
npm install echarts --prefix assets
```

Make a file `assets/js/echarts.js` with the parts you use:

```js
import * as echarts from "echarts/core"
import {BarChart, LineChart} from "echarts/charts"
import {GridComponent, TooltipComponent, LegendComponent} from "echarts/components"
import {SVGRenderer} from "echarts/renderers"

echarts.use([BarChart, LineChart, GridComponent, TooltipComponent, LegendComponent, SVGRenderer])
window.echarts = echarts
```

And import it in `assets/js/app.js`:

```js
import "./moja_ui"
import "./echarts"
```

For a pie, add `PieChart` to both lists, for a radar `RadarChart` and `RadarComponent`. If the library is missing, the page still works: the chart's place shows a short message, and the browser's console says what to add.

### Only on the pages that show a chart

ECharts is a large part of an app's JavaScript. To download it only where a chart is, make it a file of its own.

1. In `config/config.exs`, give esbuild both files: `js/app.js js/echarts.js --bundle …`.
2. In `app.js`, write `import "./load_echarts"` in place of `import "./echarts"`, and make that file:

```js
// assets/js/load_echarts.js
const src = document.currentScript?.dataset.echarts || "/assets/js/echarts.js"
let loading

window.loadEcharts = () =>
  (loading ??= new Promise((resolve, reject) => {
    const script = document.createElement("script")
    script.src = src
    script.onload = resolve
    script.onerror = () => {
      loading = null
      script.remove()
      reject(new Error(`${src} did not load`))
    }
    document.head.append(script)
  }))
```

3. In `root.html.heex`, say where the file is, on the script tag of `app.js`:

```heex
<script
  defer
  phx-track-static
  type="text/javascript"
  src={~p"/assets/js/app.js"}
  data-echarts={~p"/assets/js/echarts.js"}
>
</script>
```

The first chart calls `window.loadEcharts` and draws when the file is there. The chart's box has its height from the start, so nothing on the page moves. Under a content security policy, `script-src 'self'` is enough. An app that sets `window.echarts` itself needs none of this.

## Describe the chart

`options` is an ECharts option as an Elixir map. Any example from its documentation can be written this way, as long as it has no functions in it.

```heex
<.chart
  id="temperature"
  label="Temperature, last 12 readings"
  class="h-72"
  headers={["Reading", "Degrees"]}
  rows={Enum.map(@readings, &[&1.at, &1.value])}
  options={temperature(@readings)}
/>
```

```elixir
defp temperature(readings) do
  %{
    tooltip: %{trigger: "axis"},
    xAxis: %{type: "category", data: Enum.map(readings, & &1.at)},
    yAxis: %{type: "value"},
    series: [
      %{
        name: "Degrees",
        type: "line",
        smooth: true,
        data: Enum.map(readings, & &1.value),
        lineStyle: %{color: "var(--chart-3)"},
        itemStyle: %{color: "var(--chart-3)"}
      }
    ]
  }
end
```

- **Height.** Give it with `class`. The width follows the page.
- **Colours.** Leave them out and the series take `--chart-1` to `--chart-5`. Or write a variable of the theme as above. They change with dark mode.
- **Numbers.** `axisLabel: %{formatterKind: "compact"}` writes 12K for 12000, and `"percent"` writes a percentage. In a tooltip it is `valueKind`.
- **Missing values.** `nil` leaves a gap in a line.

## Live data

Change the assign, and the chart moves to the new values. There is no hook to write.

```elixir
def mount(_params, _session, socket) do
  if connected?(socket), do: :timer.send_interval(2_000, :reading)
  {:ok, assign(socket, readings: for(n <- 1..12, do: %{at: n, value: 20 + rem(n * 7, 11)}))}
end

def handle_info(:reading, socket) do
  next = %{at: List.last(socket.assigns.readings).at + 1, value: Enum.random(15..35)}
  {:noreply, update(socket, :readings, &Enum.take(&1 ++ [next], -12))}
end
```

In a real app the message comes from `Phoenix.PubSub` when something happens. The whole option goes to the browser on each change, so keep the points to what fits the width: a few hundred, not ten thousand. Add them up by hour or day in the database.

<!-- example: chart/live -->

## For people who cannot see it

A chart is a picture. `label` says what it shows and is required. Give `headers` and `rows` as well: they become a table that only screen readers read, with the numbers themselves. `time_chart` makes that table by itself.

Do not let colour alone carry the meaning. Name the series in a legend, and in `time_chart` give one of them `hatch: true` for stripes.

## More

The [Charts](/charts/area) pages show one of each kind with its code.
