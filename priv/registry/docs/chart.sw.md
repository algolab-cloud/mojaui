Chati shirikishi inayochorwa na Apache ECharts, yenye mandhari ya tokeni za `--chart-*`.

HTML pamoja na hook iliyowekwa pamoja (`phx-hook=".Chart"`), hakuna UI SDK. Seva huchora kontena yenye chaguo za chati kama JSON; hook huzichora. Ni hiari: mwenyeji huongeza `echarts` mwenyewe, na vijenzi vingine vya chati (`time_chart`, `bar_list`, `funnel_chart`) havihitaji chochote.

```heex
<.chart
  id="calls"
  label="Simu kwa siku"
  class="h-72"
  headers={["Siku", "Simu"]}
  rows={[["Jtatu", 12], ["Jnne", 18], ["Jtano", 9]]}
  options={%{
    xAxis: %{type: "category", data: ["Jtatu", "Jnne", "Jtano"]},
    yAxis: %{type: "value"},
    series: [%{type: "bar", data: [12, 18, 9]}]
  }}
/>
```

`options` ni ramani ya kawaida ya chaguo za ECharts. Rangi: andika `"var(--chart-1)"` (tokeni yoyote) popote rangi inapokwenda na hook huitatua, katika mandhari ya sasa na tena mandhari yanapobadilika kati ya mwanga na giza. Mfululizo huanza na `--chart-1` hadi `--chart-5` kwa mpangilio, na mihimili, mistari ya gridi, maandishi na kidokezo hutumia tokeni za muted, border na popover. JSON haiwezi kubeba kazi, kwa hiyo mambo mawili hutajwa kwa jina: `axisLabel: %{formatterKind: "compact" | "percent"}` na `tooltip: %{valueKind: "compact" | "percent"}`.

Kila kitu ndani ya `options` ni data, si HTML. ECharts huweka `formatter` ya kidokezo kwenye ukurasa kama HTML, kwa hiyo hook huisafisha: `<br/>` (au mstari mpya) pekee huachwa. `link` lazima iwe `http`, `https`, `mailto` au `tel`. `nil` katika mfululizo ni thamani isiyopo: ECharts huacha pengo. Nambari za `"compact"` na `"percent"` hufuata `lang` ya ukurasa.

`options` mpya kutoka kwa seva (kiraka cha LiveView) huisogeza chati hadi thamani mpya kwa uhuishaji; mchoro wa kwanza hutokea papo hapo. Uhuishaji huzimwa chini ya `prefers-reduced-motion`. Chati hujaza kontena yake na kufuata ukubwa wake; ipe kontena urefu kwa `class`.

## Kuongeza `echarts` kwa mwenyeji

Hook husoma `window.echarts`, kwa hiyo maktaba huunganishwa na JavaScript ya mwenyeji mwenyewe, mara moja, na tu ikiwa anataka chati. Katika `assets/js/app.js`, baada ya `npm install echarts`:

```js
import * as echarts from "echarts/core"
import {BarChart, LineChart} from "echarts/charts"
import {GridComponent, TooltipComponent, LegendComponent} from "echarts/components"
import {SVGRenderer} from "echarts/renderers"

echarts.use([BarChart, LineChart, GridComponent, TooltipComponent, LegendComponent, SVGRenderer])
window.echarts = echarts
```

Ili ipakuliwe tu kwenye ukurasa wenye chati, weka `window.loadEcharts` badala ya `window.echarts`: function inayorudisha promise na kuweka maktaba kwenye `window.echarts`. Chati ya kwanza huiita. Mwongozo wa Chati unaonyesha jinsi ya kufanya.

Sajili aina za chati unazochora tu. Bila `window.echarts` chati haivunji ukurasa: kontena huonyesha ujumbe mfupi uliotafsiriwa (`data-state="missing"`) na konsoli ya kivinjari husema nini cha kuongeza.

Hakuna kinachohitaji `unsafe-eval`. Chini ya sera ya usalama wa maudhui isiyo na `style-src 'unsafe-inline'`, weka `tooltip: %{renderMode: "richText"}`: kidokezo huchorwa ndani ya chati.

## Ufikiaji

`label` inahitajika: chati ni picha moja kwa kisoma-skrini. Ukiipa pia `headers` na `rows`, jedwali lililofichwa hubeba nambari zile zile, jambo ambalo picha haiwezi.

## Sifa

- `chart`: `id` (lazima), `options` (lazima), `label` (lazima), `headers`, `rows`, `renderer` (`svg` kawaida, `canvas`), `class` (mfano `h-72`), `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Chati haipati kitovu; vidokezo hufuata kielekezi.
