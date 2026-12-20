// The docs site's chart library. The `chart` component reads `window.echarts`,
// so a host decides whether to bundle ECharts at all; this is the docs site's
// side of that. Only the parts the gallery draws are registered.
import * as echarts from "echarts/core"
import {BarChart, LineChart, PieChart, RadarChart, GaugeChart} from "echarts/charts"
import {
  GridComponent,
  PolarComponent,
  RadarComponent,
  TooltipComponent,
  LegendComponent,
  MarkLineComponent,
} from "echarts/components"
import {SVGRenderer} from "echarts/renderers"

echarts.use([
  BarChart,
  LineChart,
  PieChart,
  RadarChart,
  GaugeChart,
  GridComponent,
  PolarComponent,
  RadarComponent,
  TooltipComponent,
  LegendComponent,
  MarkLineComponent,
  SVGRenderer,
])

window.echarts = echarts
