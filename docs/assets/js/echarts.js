// The docs site's chart library. The `chart` component reads `window.echarts`,
// so a host decides whether to bundle ECharts at all; this is the docs site's
// side of that. It is a file of its own, fetched by the first chart on a page
// (load_echarts.js). Only the parts the gallery draws are registered.
import * as echarts from "echarts/core"
import {BarChart, LineChart, PieChart, RadarChart, GaugeChart, HeatmapChart, SankeyChart} from "echarts/charts"
import {
  GridComponent,
  PolarComponent,
  RadarComponent,
  TooltipComponent,
  LegendComponent,
  MarkLineComponent,
  DataZoomSliderComponent,
  VisualMapComponent,
  CalendarComponent,
} from "echarts/components"
import {SVGRenderer} from "echarts/renderers"

echarts.use([
  BarChart,
  LineChart,
  PieChart,
  RadarChart,
  GaugeChart,
  HeatmapChart,
  SankeyChart,
  GridComponent,
  PolarComponent,
  RadarComponent,
  TooltipComponent,
  LegendComponent,
  MarkLineComponent,
  DataZoomSliderComponent,
  VisualMapComponent,
  CalendarComponent,
  SVGRenderer,
])

window.echarts = echarts
