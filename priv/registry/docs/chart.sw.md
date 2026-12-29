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

## Mionekano ya kuchagua

Kila mwonekano ni jina, kwa hiyo seva inaweza kuuchagua na mtumiaji anaweza kuuhifadhi. Uweke kwenye chati kwa mfululizo wote, au ndani ya mfululizo mmoja wa `options` kwa huo peke yake (`%{type: "bar", data: […], fill: "hatched"}`):

- `fill`: kinachojaza pau, maeneo, vipande na maumbo ya rada. `solid`, `gradient` (hufifia kuelekea msingi), `fade` (kinyume chake), `duotone`, `outline`, `dots`, `lines`, `hatched`, `checks`, `blocks` (pau iliyokatwa vipande; cha juu huishia thamani ilipo) au `none` (eneo bila kujazwa, pau yenye ukingo tu).
- `stroke`: `solid`, `dashed` au `flowing`, ambayo vistari vyake hutembea kwa sekunde nne chati inapochorwa, na tena chini ya kielekezi.
- `glow`: `true` kwa mwanga laini wenye rangi ya mfululizo.
- `dots`: nukta za mstari. `none`, `dot`, `ring`, `square`, `diamond`, `halo`.
- `pending: 2`, ndani ya mfululizo tu: thamani zake mbili za mwisho si za mwisho kabisa. Mstari huwa na vistari hapo, pau huwa na milia. Mstari ulio ndani ya rundo (`stack`) hauwekewi vistari.

Na kwa chati nzima: `reveal` (jinsi mchoro uliokamilika unavyoonekana), `highlight` (mfululizo ulio chini ya kielekezi hubaki, mingine hufifia), `trace` (kinachofuata baada ya kielekezi hufifia), `legend` na `legend_shape`, `tooltip`, `background`, `brush` (ukanda wa kukuza sehemu), `group` (chati ambazo vidokezo vyake huonekana pamoja) na `loading`.

Muundo pia hutofautisha mfululizo bila rangi: upe kila mmoja `fill` yake.

Mfululizo wa `heatmap` hupata kipimo chake kutoka rangi moja, hafifu hadi kamili (`color` ndani ya mfululizo, au `--chart-1`). Mfululizo wa `sankey` hutia rangi safu ya kwanza na kuacha zinazofuata za kijivu, ili mtiririko ufuatwe hadi ulikotoka.

## Matukio

`on_select` hutuma tukio pau, nukta, kipande, kisanduku au nodi inapobonyezwa, likiwa na `%{"id" => …, "series" => …, "name" => …, "value" => …, "index" => …}`. Chati haina vitufe vya kibodi, kwa hiyo toa chaguo hilo hilo mahali pengine pia: jedwali au orodha ya kuchagua.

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

- `chart`: `id` (lazima), `options` (lazima), `label` (lazima), `headers`, `rows`, `renderer` (`svg` kawaida, `canvas`), `fill`, `stroke`, `glow`, `dots`, `reveal` (`none` kawaida, `start`, `end`, `center`, `edges`, `up`, `sweep`), `highlight`, `trace`, `legend` (`auto` kawaida, `none`, `top`, `bottom`, `start`, `end`), `legend_shape` (`dot` kawaida, `square`, `bar`, `ring`), `tooltip` (`card` kawaida, `glass`, `inverse`, `none`), `background` (`none` kawaida, `dots`, `grid`, `lines`, `checks`), `brush` (mwenyeji husajili `DataZoomComponent`), `group`, `loading`, `on_select`, `target`, `class` (mfano `h-72`), `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Chati haipati kitovu; vidokezo hufuata kielekezi.
