# Chati

Kuna njia mbili. Chati ndogo zinachorwa na seva kwa HTML ya kawaida. Kubwa zaidi, zenye maelezo yanayofuata kipanya, zinachorwa ndani ya kivinjari na Apache ECharts.

| Unataka | Tumia | JavaScript |
|---|---|---|
| Nguzo kwa saa au siku | [time_chart](/components/time_chart) | Hakuna |
| Majina yenye mstari kila moja | [bar_list](/components/bar_list) | Hakuna |
| Hatua ambazo watu wanapungua njiani | [funnel_chart](/components/funnel_chart) | Hakuna |
| Takwimu yenye mstari mdogo kando | [stat](/components/stat) | Hakuna |
| Mistari, maeneo, pie, rada, tooltip | [chart](/components/chart) | ECharts, kutoka npm |

## Chati ya kwanza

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

Kila kipengee cha `data` ni nguzo moja, chenye thamani kwa kila mfululizo. Ni hayo tu: inafanya kazi kabla script yoyote haijapakiwa.

<!-- example: time_chart/calls_by_hour -->

## Leta ECharts

Kijenzi cha `chart` kinachora kwa ECharts, ambayo unaiongeza mwenyewe. Hivyo programu isiyo na chati kama hizo haibebi chochote chake.

```sh
mix moja_ui.add chart
npm install echarts --prefix assets
```

Tengeneza faili `assets/js/echarts.js` yenye sehemu unazotumia:

```js
import * as echarts from "echarts/core"
import {BarChart, LineChart} from "echarts/charts"
import {GridComponent, TooltipComponent, LegendComponent} from "echarts/components"
import {SVGRenderer} from "echarts/renderers"

echarts.use([BarChart, LineChart, GridComponent, TooltipComponent, LegendComponent, SVGRenderer])
window.echarts = echarts
```

Na iingize ndani ya `assets/js/app.js`:

```js
import "./moja_ui"
import "./echarts"
```

Kwa pie, ongeza `PieChart` kwenye orodha zote mbili, kwa rada `RadarChart` na `RadarComponent`. Maktaba ikikosekana, ukurasa bado unafanya kazi: mahali pa chati panaonyesha ujumbe mfupi, na konsoli ya kivinjari inasema cha kuongeza.

### Kwenye kurasa zenye chati tu

ECharts ni sehemu kubwa ya JavaScript ya programu. Ili ipakuliwe tu penye chati, ifanye faili yake yenyewe.

1. Ndani ya `config/config.exs`, ipe esbuild faili zote mbili: `js/app.js js/echarts.js --bundle …`.
2. Ndani ya `app.js`, andika `import "./load_echarts"` mahali pa `import "./echarts"`, na utengeneze faili hiyo:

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

3. Ndani ya `root.html.heex`, sema faili iko wapi, kwenye tagi ya script ya `app.js`:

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

Chati ya kwanza inaita `window.loadEcharts` na kuchorwa faili ikishafika. Kisanduku cha chati kina urefu wake tangu mwanzo, kwa hiyo hakuna kinachosogea kwenye ukurasa. Chini ya sera ya usalama wa maudhui, `script-src 'self'` inatosha. Programu inayoweka `window.echarts` yenyewe haihitaji haya.

## Eleza chati

`options` ni chaguo za ECharts zikiwa map ya Elixir. Mfano wowote wa maelezo yake unaweza kuandikwa hivi, ilimradi hauna function ndani yake.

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

- **Urefu.** Uweke kwa `class`. Upana unafuata ukurasa.
- **Rangi.** Ziache na mfululizo utachukua `--chart-1` hadi `--chart-5`. Au andika kigeu cha mandhari kama hapo juu. Zinabadilika na hali ya giza.
- **Namba.** `axisLabel: %{formatterKind: "compact"}` inaandika 12K kwa 12000, na `"percent"` inaandika asilimia. Ndani ya tooltip ni `valueKind`.
- **Thamani zinazokosekana.** `nil` inaacha pengo kwenye mstari.

## Chagua mwonekano

Mwonekano wa chati ni seti ya majina, kwa hiyo hakuna map ya chaguo ya kujifunza, na chaguo la mtumiaji linaweza kuhifadhiwa. Jina kwenye chati linahusu mfululizo wote; jina hilo hilo ndani ya mfululizo mmoja linauhusu huo tu.

```heex
<.chart
  id="calls"
  label="Calls by month"
  class="h-72"
  fill="gradient"
  reveal="start"
  legend="bottom"
  tooltip="glass"
  highlight
  options={
    %{
      tooltip: %{trigger: "axis"},
      xAxis: %{type: "category", data: @months},
      yAxis: %{type: "value"},
      series: [
        %{name: "Answered", type: "bar", data: @answered, pending: 1},
        %{name: "Missed", type: "bar", data: @missed, fill: "hatched"}
      ]
    }
  }
/>
```

| Unataka | Andika |
|---|---|
| Pau, maeneo au vipande visivyo vya rangi moja tu | `fill`: `gradient`, `fade`, `duotone`, `outline`, `blocks` |
| Mfululizo unaotofautika bila rangi, hata kwenye karatasi | `fill`: `dots`, `lines`, `hatched`, `checks` |
| Mstari mwingine | `stroke`: `dashed`, `flowing`; `dots`: `dot`, `ring`, `square`, `diamond`, `halo`; `glow` |
| Kusema kwamba thamani za mwisho zinaweza kubadilika | `pending: 1` ndani ya mfululizo |
| Chati ionekane kwa mwendo | `reveal`: `start`, `end`, `center`, `edges`, `up`, `sweep` |
| Msomaji aone mfululizo mmoja, au muda hadi sasa | `highlight`, `trace` |
| Msomaji akuze sehemu | `brush` |
| Chati mbili zionyeshe siku ile ile pamoja | `group` ile ile kwa zote mbili |
| Picha ya kusubiri hadi nambari zifike | `loading={@loading}` |

`reveal` hufunua mchoro uliokamilika, kwa hiyo hakuna wakati unaoonyesha thamani isiyo sahihi. Hufanyika mara moja, chati inapoonekana kwa mara ya kwanza, na haifanyiki kabisa kwa msomaji aliyeomba mwendo mdogo.

`brush` inahitaji sehemu moja zaidi ya ECharts: ongeza `DataZoomComponent` kwenye orodha zote mbili za `echarts.js`. Kwa heatmap ongeza `HeatmapChart`, `VisualMapComponent` na, kwa siku, `CalendarComponent`; kwa mtiririko, `SankeyChart`.

Mstari unaweza pia kupita rangi kadhaa: `lineStyle: %{color: %{type: "linear", x: 0, y: 0, x2: 1, y2: 0, colorStops: [%{offset: 0, color: "var(--chart-1)"}, %{offset: 1, color: "var(--chart-3)"}]}}`.

<!-- example: chart/playground -->

### Alama inapobonyezwa

```heex
<.chart … on_select="month" />
```

```elixir
def handle_event("month", %{"index" => index}, socket) do
  {:noreply, assign(socket, month: index)}
end
```

Tukio huleta `series`, `name`, `value` na `index`. Ndani ya LiveComponent ongeza `target={@myself}`. Chati haina vitufe vya kibodi, kwa hiyo toa chaguo hilo hilo kwenye jedwali au orodha ya kuchagua.

<!-- example: chart/select -->

## Data inayobadilika

Badilisha assign, na chati inahamia kwenye thamani mpya. Hakuna hook ya kuandika.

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

Katika programu halisi ujumbe unatoka `Phoenix.PubSub` jambo linapotokea. Chaguo zote zinakwenda kwenye kivinjari kila badiliko, kwa hiyo weka nukta zinazotosha upana: mia chache, si elfu kumi. Zijumlishe kwa saa au siku ndani ya hifadhidata.

<!-- example: chart/live -->

## Kwa wasioweza kuiona

Chati ni picha. `label` inasema inaonyesha nini na inahitajika. Toa `headers` na `rows` pia: zinakuwa jedwali linalosomwa na wasomaji wa skrini tu, lenye namba zenyewe. `time_chart` inatengeneza jedwali hilo yenyewe.

Usiache rangi peke yake ibebe maana. Taja mfululizo kwenye maelezo ya chati, na katika `time_chart` upe mmoja wao `hatch: true` ili uwe na mistari.

## Zaidi

Kurasa za [Chati](/charts/area) zinaonyesha moja ya kila aina na msimbo wake.
