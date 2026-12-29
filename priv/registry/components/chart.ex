defmodule MojaUI.Components.Chart do
  @moduledoc """
  An interactive chart drawn by Apache ECharts, themed with the `--chart-*` tokens.

  Markup plus a colocated hook (`phx-hook=".Chart"`), no UI SDK. The server
  renders a container with the chart's options as JSON; the hook draws them. It
  is optional: the host adds `echarts` itself, and the other chart components
  (`time_chart`, `bar_list`, `funnel_chart`) need nothing.

      <.chart
        id="calls"
        label="Calls per day"
        class="h-72"
        headers={["Day", "Calls"]}
        rows={[["Mon", 12], ["Tue", 18], ["Wed", 9]]}
        options={%{
          xAxis: %{type: "category", data: ["Mon", "Tue", "Wed"]},
          yAxis: %{type: "value"},
          series: [%{type: "bar", data: [12, 18, 9]}]
        }}
      />

  `options` is an ordinary ECharts option map. Colours: write `"var(--chart-1)"`
  (any token) anywhere a colour goes and the hook resolves it, in the current
  theme and again when the theme flips between light and dark. The series
  default to `--chart-1` to `--chart-5` in order, and axes, grid lines, labels
  and the tooltip take the muted, border and popover tokens, so a plain option
  map already looks like the rest of the page. A JSON option cannot hold a
  function, so two things are named instead: `axisLabel: %{formatterKind:
  "compact" | "percent"}` and `tooltip: %{valueKind: "compact" | "percent"}`.

  Everything in `options` is data, never markup. ECharts puts a tooltip's
  `formatter` into the page as HTML, so the hook escapes it: only `<br/>` (or a
  line break) is kept. A `link` must be `http`, `https`, `mailto` or `tel`.

  ## Looks to choose from

  Each is a name, so the server can choose it and a user can store it. Set it on
  the chart for every series, or in one series of `options` for that one alone
  (`%{type: "bar", data: […], fill: "hatched"}`):

    * `fill`: what bars, areas, slices and radar shapes are filled with. `solid`,
      `gradient` (fades towards the baseline), `fade` (the other way round),
      `duotone`, `outline`, `dots`, `lines`, `hatched`, `checks`, `blocks` (a bar
      cut into blocks; the top one ends where the value is) or `none` (an area without a fill).
    * `stroke`: `solid`, `dashed` or `flowing`, whose dashes run for four seconds
      when the chart is drawn, and again under the pointer.
    * `glow`: `true` for a soft light in the colour of the series.
    * `dots`: the points of a line. `none`, `dot`, `ring`, `square`, `diamond`,
      `halo` (a dot in a wide faint ring).
    * `pending: 2`, in a series only: its last two values are not final. A line is
      dashed there, a bar hatched. The tooltip and the legend show it as one series.
      A line in a stack is not dashed: ECharts stacks whole series only.

  And for the chart as a whole: `reveal` (how the finished drawing comes into view),
  `highlight` (the series under the pointer stays, the others step back),
  `trace` (what comes after the pointer steps back),
  `legend` and `legend_shape`, `tooltip`, `background`, `brush` (a strip below to
  zoom with), `group` (charts whose tooltips move together) and `loading`.

  A pattern also tells series apart without colour: give each its own `fill`.

  A `heatmap` series gets its scale from one colour, light to full (`color` in the
  series, or `--chart-1`), and a `sankey` series colours its first column and
  leaves the rest grey, so a flow can be followed back to where it came from.

  ## Events

  `on_select` sends an event when a bar, point, slice, cell or node is pressed, with
  `%{"id" => …, "series" => …, "name" => …, "value" => …, "index" => …}`. A chart
  has no keys, so offer the same choice somewhere else too: a table, a select.

  `nil` in a series is a missing value: ECharts leaves a gap. Numbers made by
  `"compact"` and `"percent"` follow the page's `lang`.

  A new `options` value from the server (a LiveView patch) moves the chart
  to the new values with animation; the first draw is immediate, so a stack never
  shows a false value while it grows. `reveal` uncovers that finished drawing, so it
  never shows a false value either. Animation is off under `prefers-reduced-motion`
  and follows `--motion`. The chart
  fills its container and follows its size; give the container a height with
  `class`.

  ## Adding `echarts` to the host

  The hook reads `window.echarts`, so the library is bundled by the host's own
  JavaScript, once, and only if the host wants charts. In `assets/js/app.js`
  (or a file it imports), after `npm install echarts`:

      import * as echarts from "echarts/core"
      import {BarChart, LineChart} from "echarts/charts"
      import {GridComponent, TooltipComponent, LegendComponent} from "echarts/components"
      import {SVGRenderer} from "echarts/renderers"

      echarts.use([BarChart, LineChart, GridComponent, TooltipComponent, LegendComponent, SVGRenderer])
      window.echarts = echarts

  Register only the chart types you draw; `import * as echarts from "echarts"`
  works too and is simply larger. Use `SVGRenderer` (the default `renderer`) or
  `CanvasRenderer` with `renderer="canvas"`.

  To download it only on a page that shows a chart, set `window.loadEcharts`
  instead of `window.echarts`: a function that returns a promise and puts the
  library on `window.echarts`. The first chart calls it. The Charts guide shows
  how, with the bundler a new Phoenix app comes with.

  Nothing here needs `unsafe-eval` or an inline script. ECharts' tooltip does use
  inline styles; under a content security policy without
  `style-src 'unsafe-inline'`, set `tooltip: %{renderMode: "richText"}`, which
  draws the tooltip inside the chart.

  Without `window.echarts` the chart does not break the page: the container
  shows a short, translated message (`data-state="missing"`) and the browser
  console says what to add.

  ## Accessibility

  `label` is required: the chart is a single image to a screen reader. Give it
  `headers` and `rows` as well and a visually hidden table carries the same
  numbers, which a picture cannot. Charts are not keyboard-operable; the table
  is the accessible form.

  ## Keyboard

  Pattern: none

  No keys of its own. The chart is not focusable; tooltips follow the pointer.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "chart"

  @fills ~w(solid gradient fade duotone outline dots lines hatched checks blocks none)
  @strokes ~w(solid dashed flowing)
  @dots ~w(none dot ring square diamond halo)
  @reveals ~w(none start end center edges up sweep)
  @legends ~w(auto none top bottom start end)
  @legend_shapes ~w(dot square bar ring)
  @tooltips ~w(card glass inverse none)
  @backgrounds ~w(none dots grid lines checks)

  attr :id, :string, required: true, doc: "The chart's id; the hook needs it."
  attr :options, :map, required: true, doc: "An ECharts option map, sent to the browser as JSON."

  attr :label, :string,
    default: nil,
    doc: "The chart's accessible name. Required: a picture has no text of its own."

  attr :headers, :list, default: nil, doc: "Column headings of the hidden table."
  attr :rows, :list, default: nil, doc: "Rows of the hidden table, each a list of cells."

  attr :renderer, :string,
    default: "svg",
    values: ~w(svg canvas),
    doc: "Which ECharts renderer to ask for. The host must have registered it."

  attr :fill, :string,
    default: nil,
    values: [nil | @fills],
    doc: "What the bars, areas and slices are filled with. A series can name its own."

  attr :stroke, :string,
    default: nil,
    values: [nil | @strokes],
    doc: "The kind of line. A series can name its own."

  attr :glow, :boolean, default: false, doc: "A soft light around the marks, in their colour."

  attr :dots, :string,
    default: nil,
    values: [nil | @dots],
    doc: "The points of a line. A series can name its own."

  attr :reveal, :string,
    default: "none",
    values: @reveals,
    doc:
      "How the drawing comes into view the first time it is seen: from an edge, from the middle, from both edges, from the bottom, or around like a clock hand."

  attr :highlight, :boolean,
    default: false,
    doc: "The series under the pointer stays, the others step back."

  attr :trace, :boolean,
    default: false,
    doc: "What comes after the pointer steps back, for a chart with axes."

  attr :legend, :string,
    default: "auto",
    values: @legends,
    doc: "Where the legend is. `auto` shows one for two series or more, where `options` puts it."

  attr :legend_shape, :string,
    default: "dot",
    values: @legend_shapes,
    doc: "The mark before each name in the legend."

  attr :tooltip, :string,
    default: "card",
    values: @tooltips,
    doc: "The look of the tooltip: a card, frosted glass, dark on light (inverse), or none."

  attr :background, :string,
    default: "none",
    values: @backgrounds,
    doc: "A faint pattern behind the drawing."

  attr :brush, :boolean,
    default: false,
    doc: "A strip below the chart, to zoom in on a part. The host registers `DataZoomComponent`."

  attr :group, :string,
    default: nil,
    doc: "Charts with the same group show their tooltips together."

  attr :loading, :boolean,
    default: false,
    doc: "The numbers are on their way: a waiting picture in place of the chart."

  attr :on_select, :string,
    default: nil,
    doc: "An event sent when a mark is pressed, with its series, name, value and index."

  attr :target, :any, default: nil, doc: "The `phx-target` of `on_select`."

  attr :class, :any, default: nil, doc: "Give the chart its height, for example `h-72`."
  attr :rest, :global

  def chart(assigns) do
    require_label!(assigns)

    if assigns.renderer not in ~w(svg canvas) do
      raise ArgumentError,
            "<.chart renderer=#{inspect(assigns.renderer)}> must be \"svg\" or \"canvas\"."
    end

    for {name, allowed} <- [
          fill: [nil | @fills],
          stroke: [nil | @strokes],
          dots: [nil | @dots],
          reveal: @reveals,
          legend: @legends,
          legend_shape: @legend_shapes,
          tooltip: @tooltips,
          background: @backgrounds
        ] do
      one_of!(name, Map.fetch!(assigns, name), allowed)
    end

    for series <- List.wrap(assigns.options[:series] || assigns.options["series"]),
        is_map(series),
        {name, allowed} <- [fill: @fills, stroke: @strokes, dots: @dots] do
      one_of!("series " <> to_string(name), series[name] || series[to_string(name)], [
        nil | allowed
      ])
    end

    assigns =
      assign(assigns,
        json: Phoenix.json_library().encode!(assigns.options),
        look: look(assigns),
        missing_text:
          dgettext(
            "moja_ui",
            "The chart could not be drawn because the chart library is not loaded."
          )
      )

    ~H"""
    <div id={@id} data-slot="chart" class={cn(["relative h-72 w-full", @class])} {@rest}>
      <div
        :if={@background != "none"}
        aria-hidden="true"
        data-slot="chart-background"
        class={[
          "pointer-events-none absolute inset-0 text-foreground/12",
          "[mask-image:radial-gradient(closest-side,black_55%,transparent)]",
          background(@background)
        ]}
      >
      </div>
      <div
        :if={@loading}
        data-slot="chart-loading"
        class="absolute inset-0 flex items-end gap-[3%] px-2 pb-2"
      >
        <p class="sr-only">{dgettext("moja_ui", "Loading")}</p>
        <span
          :for={{height, index} <- Enum.with_index([38, 56, 44, 70, 60, 84, 52, 66, 46])}
          aria-hidden="true"
          class="flex-1 animate-pulse rounded-t-sm bg-muted motion-reduce:animate-none"
          style={"height: #{height}%; animation-delay: #{index * 120}ms"}
        ></span>
      </div>
      <%!-- The name sits outside the ignored element, so a patch can change it. --%>
      <div
        role="img"
        aria-label={@label}
        aria-busy={@loading && "true"}
        class={[
          "relative h-full w-full transition-opacity duration-(--motion-base)",
          @loading && "pointer-events-none opacity-0"
        ]}
      >
        <div
          id={"#{@id}-canvas"}
          phx-hook=".Chart"
          phx-update="ignore"
          data-options={@json}
          data-look={@look}
          data-select={@on_select}
          phx-target={@target}
          data-renderer={@renderer}
          data-missing={@missing_text}
          class="h-full w-full"
        >
        </div>
      </div>
      <div :if={@headers && @rows} class="sr-only" data-slot="chart-table">
        <table>
          <caption>{@label}</caption>
          <thead>
            <tr>
              <th :for={h <- @headers} scope="col">{h}</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={row <- @rows}>
              <th scope="row">{List.first(row)}</th>
              <td :for={cell <- Enum.drop(row, 1)}>{if is_nil(cell), do: "—", else: cell}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Chart">
      // Draws the ECharts options in `data-options`. ECharts is not bundled
      // here: the host puts it on `window.echarts`, at once or when
      // `window.loadEcharts` is called (see the component doc).
      const CSS_VAR = /^var\((--[\w-]+)\)$/;

      // ECharts parses colours itself, to derive hover shades, and only
      // understands hex, rgb() and hsl(). An oklch() token paints but its hover
      // shade comes out empty, so each resolved colour is normalised to rgba()
      // by painting one pixel.
      const colorCache = new Map();
      let colorContext = null;

      const toRgba = (color) => {
        if (colorCache.has(color)) return colorCache.get(color);
        colorContext ??= Object.assign(document.createElement("canvas"), {
          width: 1,
          height: 1,
        }).getContext("2d", { willReadFrequently: true });
        let out = color;
        if (colorContext && CSS.supports("color", color)) {
          colorContext.clearRect(0, 0, 1, 1);
          colorContext.fillStyle = color;
          colorContext.fillRect(0, 0, 1, 1);
          const [r, g, b, a] = colorContext.getImageData(0, 0, 1, 1).data;
          out = `rgba(${r}, ${g}, ${b}, ${+(a / 255).toFixed(3)})`;
        }
        colorCache.set(color, out);
        return out;
      };

      const resolveVars = (node, styles, surface) => {
        if (typeof node === "string") {
          if (node === "var(--moja-surface)") return surface;
          if (node.startsWith("color-mix(")) {
            return toRgba(node.replace(/var\((--[\w-]+)\)/g, (_, name) => styles.getPropertyValue(name).trim() || "transparent"));
          }
          const match = node.match(CSS_VAR);
          if (!match) return node;
          const value = styles.getPropertyValue(match[1]).trim();
          return value ? toRgba(value) : node;
        }
        if (Array.isArray(node)) return node.map((child) => resolveVars(child, styles, surface));
        if (node && typeof node === "object") {
          const out = {};
          for (const [key, value] of Object.entries(node)) out[key] = resolveVars(value, styles, surface);
          return out;
        }
        return node;
      };

      // Alpha on a colour that toRgba has already written as rgba().
      const alpha = (color, by) => {
        const [r, g, b, a = 1] = (toRgba(color).match(/[\d.]+/g) ?? [0, 0, 0]).map(Number);
        return `rgba(${r}, ${g}, ${b}, ${+(a * by).toFixed(3)})`;
      };

      // The colour behind the chart: a gap between two fills is drawn in it.
      const surfaceOf = (el) => {
        for (let node = el; node; node = node.parentElement) {
          const color = toRgba(getComputedStyle(node).backgroundColor);
          if (!color.endsWith(", 0)")) return color;
        }
        return "rgb(255, 255, 255)";
      };

      const isDark = (color) => {
        const [r, g, b] = color.match(/[\d.]+/g).map(Number);
        return 0.299 * r + 0.587 * g + 0.114 * b < 128;
      };

      const isObject = (x) => x && typeof x === "object" && !Array.isArray(x);

      // Defaults go under the caller's options; arrays are replaced, not merged.
      const merge = (base, over) => {
        const out = { ...base };
        for (const [key, value] of Object.entries(over)) {
          out[key] = isObject(value) && isObject(base[key]) ? merge(base[key], value) : value;
        }
        return out;
      };

      // Numbers in the language of the page. A missing value is a dash, not 0.
      const formatters = (lang) => {
        const make = (style, suffix = "") => {
          const number = new Intl.NumberFormat(lang || undefined, {
            maximumFractionDigits: 1,
            ...style,
          });
          const one = (value) =>
            value === null || value === "" || !Number.isFinite(+value)
              ? "—"
              : number.format(+value) + suffix;
          return (value) => [].concat(value ?? null).map(one).join(", ");
        };
        return { compact: make({ notation: "compact" }), percent: make({}, "%") };
      };

      const ENTITIES = { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" };
      const escapeHtml = (text) =>
        text
          .replace(/[&<>"]/g, (char) => ENTITIES[char])
          .replace(/&lt;br\s*\/?&gt;|\n/g, "<br/>");

      const safeLink = (link) => {
        try {
          const { protocol } = new URL(link, document.baseURI);
          return ["http:", "https:", "mailto:", "tel:"].includes(protocol) ? link : "";
        } catch {
          return "";
        }
      };

      // Options are data, but ECharts writes tooltips (and the toolbox's data
      // view) as HTML and opens links itself. `html` is true inside those.
      const sanitise = (node, key = "", html = false) => {
        if (typeof node === "string") {
          if (key === "link" || key === "sublink") return safeLink(node);
          if (html) return escapeHtml(node);
          return /color$/i.test(key) && /["<>]/.test(node) ? "transparent" : node;
        }
        if (Array.isArray(node)) return node.map((child) => sanitise(child, key, html));
        if (!isObject(node)) return node;
        return Object.fromEntries(
          Object.entries(node).map(([name, child]) => [
            name,
            sanitise(
              child,
              name,
              html || name === "dataView" || (name === "tooltip" && isObject(child)),
            ),
          ]),
        );
      };

      const axes = (options) =>
        ["xAxis", "yAxis", "angleAxis", "radiusAxis"].flatMap((key) =>
          [].concat(options[key] ?? []),
        );

      const applyKinds = (options, lang) => {
        const FORMATTERS = formatters(lang);
        for (const axis of axes(options)) {
          const kind = axis.axisLabel?.formatterKind;
          if (kind) {
            delete axis.axisLabel.formatterKind;
            if (FORMATTERS[kind]) axis.axisLabel.formatter = FORMATTERS[kind];
          }
        }
        const kind = options.tooltip?.valueKind;
        if (kind) {
          delete options.tooltip.valueKind;
          if (FORMATTERS[kind]) options.tooltip.valueFormatter = FORMATTERS[kind];
        }
      };

      // One series is named by the chart's label; a legend would repeat it.
      const needsLegend = (options) => {
        const series = [].concat(options.series ?? []);
        return (
          series.length > 1 ||
          series.some((s) => ["pie", "radar"].includes(s.type) && s.data?.length > 1)
        );
      };

      // --- Looks -------------------------------------------------------------
      // Named in `data-look` or in a series, drawn with ordinary ECharts options.

      const list = (x) => (x == null ? [] : [].concat(x));

      const SYMBOLS = { dot: "circle", ring: "circle", square: "rect", diamond: "diamond", halo: "circle" };
      const LEGENDS = {
        dot: { icon: "circle", itemWidth: 8, itemHeight: 8 },
        square: { icon: "roundRect", itemWidth: 10, itemHeight: 10 },
        bar: { icon: "roundRect", itemWidth: 16, itemHeight: 4 },
        // A path with a hole: the empty circle of ECharts is white inside, in dark mode too.
        ring: {
          icon: "path://M0 5a5 5 0 1 0 10 0a5 5 0 1 0-10 0M2 5a3 3 0 1 1 6 0a3 3 0 1 1-6 0",
          itemWidth: 10,
          itemHeight: 10,
        },
      };
      const FLOW = [7, 5];

      const PATTERNS = {
        dots: { symbol: "circle", dashArrayX: [[3, 5], [0, 4, 3, 1]], dashArrayY: [3, 1] },
        lines: { symbol: "rect", dashArrayX: [1, 0], dashArrayY: [2, 4] },
        hatched: { symbol: "rect", dashArrayX: [1, 0], dashArrayY: [2, 5], rotation: -Math.PI / 4 },
        checks: { symbol: "rect", dashArrayX: [[4, 4], [0, 4, 4, 0]], dashArrayY: [4, 0] },
        blocks: { symbol: "rect", dashArrayX: [1, 0], dashArrayY: [8, 3] },
      };

      // A straight gradient from `from` to `to`, in fractions of the shape. The tooltip
      // and the legend take the first colour as the colour of the series, so the full
      // colour always comes first.
      const ramp = (color, stops, from, to) => ({
        type: "linear",
        x: from[0],
        y: from[1],
        x2: to[0],
        y2: to[1],
        colorStops: stops.map(([offset, by]) => ({ offset, color: alpha(color, by) })),
      });

      // One faint colour everywhere: the full colour ends before the shape begins.
      const pale = (color, by) => ramp(color, [[0, 1], [0.4, by], [1, by]], [0, -1], [0, 1]);

      // What an item style needs for one named fill. `flip` is a bar that grows the
      // other way: below zero, or on an axis that runs from right to left.
      const fillStyle = (kind, color, { sideways, area, flip, turn = 0 }) => {
        let [tip, foot] = sideways ? [[1, 0], [0, 0]] : [[0, 0], [0, 1]];
        if (flip) [tip, foot] = [foot, tip];
        if (kind === "none")
          return area ? { color: alpha(color, 0) } : { color: pale(color, 0), borderColor: color, borderWidth: 1.5 };
        if (kind === "outline") return { color: pale(color, 0.14), borderColor: color, borderWidth: 1.5 };
        if (kind === "gradient") return { color: ramp(color, area ? [[0, 0.5], [1, 0.02]] : [[0, 1], [1, 0.25]], tip, foot) };
        if (kind === "fade") return { color: ramp(color, area ? [[0, 0.5], [1, 0.02]] : [[0, 1], [1, 0.25]], foot, tip) };
        if (kind === "duotone") {
          const halves = area ? [[0, 0.45], [0.5, 0.45], [0.5, 0.2], [1, 0.2]] : [[0, 1], [0.5, 1], [0.5, 0.55], [1, 0.55]];
          return { color: area || sideways ? ramp(color, halves, [0, 0], [0, 1]) : ramp(color, halves, [1, 0], [0, 0]) };
        }
        if (PATTERNS[kind]) {
          const blocks = kind === "blocks";
          const decal = { ...PATTERNS[kind], color: alpha(color, blocks ? (area ? 0.45 : 1) : 0.75) };
          // Lines and blocks lie across the bar, whichever way it goes.
          if (sideways && (blocks || kind === "lines")) decal.rotation = Math.PI / 2;
          // Areas lie over each other, so the next one has its pattern turned.
          const quarter = Math.PI / (kind === "dots" || kind === "checks" ? 4 : 2);
          decal.rotation = (decal.rotation ?? 0) + (turn % 2) * quarter;
          return { color: pale(color, blocks ? 0 : 0.18), decal };
        }
        return { color: area ? alpha(color, 0.35) : color };
      };

      const glowStyle = (color, blur) => ({ shadowBlur: blur, shadowColor: alpha(color, 0.6) });

      const valueOf = (point) => {
        const value = isObject(point) ? point.value : point;
        return Array.isArray(value) ? value.at(-1) : value;
      };

      // An SVG filter on a line without any height hides the line.
      const isFlat = (data) => new Set(list(data).map(valueOf).filter((v) => v != null)).size < 2;

      const plain = (color) => (typeof color === "string" ? color : color?.colorStops?.[0]?.color);

      // What the points need besides their shape.
      const dotStyle = (dots, color, surface) => {
        if (dots === "halo") return { borderColor: alpha(color, 0.25), borderWidth: 9 };
        if (dots !== "ring") return {};
        const paint = ramp(color, [[0, 1]], [0, -1], [0, 1]);
        paint.colorStops.push({ offset: 0.4, color: surface }, { offset: 1, color: surface });
        return { color: paint, borderColor: color, borderWidth: 2 };
      };

      // Returns what `fit` looks after: lines with an open end, and lines that glow.
      const applyLooks = (options, look, surface) => {
        const palette = list(options.color).map(plain);
        const tone = (index) => palette[index % palette.length];
        const sideways = list(options.yAxis)[0]?.type === "category";
        const reversed = Boolean(list(sideways ? options.xAxis : options.yAxis)[0]?.inverse);
        const marks = new Map();
        // As ECharts gives them out: a series with a colour of its own takes none.
        const given = new Map();
        const colors = list(options.series).map((series, index) => {
          const own = plain(series.itemStyle?.color) ?? plain(series.lineStyle?.color) ?? plain(list(series.color)[0]);
          if (own) return own;
          const name = series.name ?? index;
          if (!given.has(name)) given.set(name, tone(given.size));
          return given.get(name);
        });
        let touched = false;
        const open = [];
        const glowing = [];

        list(options.series).forEach((series, index) => {
          const { fill, stroke, glow, dots, pending } = {
            fill: look.fill,
            stroke: look.stroke,
            glow: look.glow,
            dots: look.dots,
            ...series,
          };
          const own = series.fill;
          for (const key of ["fill", "stroke", "glow", "dots", "pending"]) delete series[key];

          const color = colors[index];
          if (fill || stroke || glow || dots || pending) touched = true;

          if (look.highlight && !series.emphasis?.focus) {
            const focus = { pie: "self", radar: "self", heatmap: "self", sankey: "adjacency" };
            series.emphasis = { ...series.emphasis, focus: focus[series.type] ?? "series" };
            const back = { opacity: 0.25 };
            series.blur = merge({ itemStyle: back, lineStyle: back, areaStyle: back, label: { opacity: 0.4 } }, series.blur ?? {});
          }

          if (series.type === "line") {
            const line = {};
            if (fill && (own || series.areaStyle)) {
              const { decal, color: paint } = fillStyle(fill, color, { area: true, turn: index });
              series.areaStyle = { opacity: 1, ...series.areaStyle, color: paint };
              // ECharts reads the pattern of an area from the item style.
              if (decal) series.itemStyle = { ...series.itemStyle, decal };
            }
            if (stroke === "solid") line.type = "solid";
            if (stroke === "dashed") line.type = [5, 5];
            if (stroke === "flowing") line.type = FLOW;
            if (glow) Object.assign(line, glowStyle(color, isFlat(series.data) ? 0 : 14));
            if (dots) {
              series.showSymbol = dots !== "none";
              if (dots !== "none") series.symbol = SYMBOLS[dots];
              series.symbolSize ??= 7;
              series.itemStyle = { ...dotStyle(dots, color, surface), ...series.itemStyle };
            }
            if (Object.keys(line).length || pending || dots || fill) {
              series.lineStyle = { ...line, ...series.lineStyle };
              series.lineStyle.color ??= color;
              series.itemStyle = { ...series.itemStyle, color: series.itemStyle?.color ?? color };
            }
            if (glow && look.brush) {
              series.id ??= `moja-line-${index}`;
              glowing.push({ id: series.id, data: series.data, was: isFlat(series.data) });
            }
            const cut = list(series.data).length - pending - 1;
            if (pending > 0 && cut >= 0 && !series.stack) open.push({ index, cut, width: series.lineStyle.width ?? 2, series });
            return;
          }

          if (series.type === "radar") {
            series.data = list(series.data).map((item, at) => {
              const own = plain(item.lineStyle?.color) ?? plain(item.itemStyle?.color) ?? tone(at);
              const next = { ...item };
              if (fill) {
                const { decal, color: paint } = fillStyle(fill, own, { area: true, turn: at });
                next.areaStyle = { opacity: 1, ...item.areaStyle, color: paint };
                if (decal) next.itemStyle = { color: own, ...item.itemStyle, decal };
              }
              const line = {};
              if (stroke === "dashed" || stroke === "flowing") line.type = stroke === "dashed" ? [5, 5] : FLOW;
              if (glow) Object.assign(line, glowStyle(own, 12));
              next.lineStyle = { ...line, ...item.lineStyle };
              if (dots) {
                next.symbol = SYMBOLS[dots] ?? "none";
                next.symbolSize ??= 6;
                next.itemStyle = { color: own, ...next.itemStyle, ...dotStyle(dots, own, surface) };
              }
              return next;
            });
            return;
          }

          if (!["bar", "pictorialBar", "pie", "funnel", "scatter"].includes(series.type)) return;

          const bars = ["bar", "pictorialBar"].includes(series.type) && series.coordinateSystem !== "polar";
          const each = ["pie", "funnel"].includes(series.type) || series.colorBy === "data";
          const data = list(series.data);
          const paint = (kind, tint, style, value) => {
            const flip = bars && value < 0 !== reversed;
            const next = {
              ...style,
              ...(kind ? fillStyle(kind, tint, { sideways: bars && sideways, flip }) : { color: tint }),
            };
            return glow ? { ...glowStyle(tint, 16), ...next } : next;
          };
          if (!each && (fill || glow)) series.itemStyle = paint(fill, color, series.itemStyle);
          const flips = fill === "gradient" || fill === "fade";
          series.data = data.map((point, at) => {
            const item = isObject(point) ? point : { value: point };
            const late = pending > 0 && at >= data.length - pending;
            const kind = item.fill ?? (late ? (fill === "hatched" ? "dots" : "hatched") : fill);
            const tint = plain(item.itemStyle?.color) ?? (each ? tone(at) : color);
            const value = valueOf(point);
            const special = item.fill || late || (flips && value < 0);
            if (kind === "blocks" && each) marks.set(item.name, { color: tint, decal: "none" });
            if (!special && !((fill || glow) && (each || item.itemStyle?.color))) return point;
            const { fill: _, ...rest } = item;
            return {
              ...rest,
              itemStyle: paint(kind, tint, { ...(each ? series.itemStyle : {}), ...item.itemStyle }, value),
              // The line to a label takes the first colour of the fill, which may be faint.
              ...(series.type === "pie" && {
                labelLine: { ...item.labelLine, lineStyle: { color: tint, ...item.labelLine?.lineStyle } },
              }),
            };
          });
          if (fill === "blocks" && !each) marks.set(series.name, { color, decal: "none" });
        });

        // A series that got a colour here takes none from ECharts, which would then give
        // it to the next one.
        if (touched) {
          list(options.series).forEach((series, index) => {
            if (["line", "bar", "scatter", "pictorialBar"].includes(series.type) && series.colorBy !== "data") {
              series.color ??= colors[index];
            }
          });
        }

        // A mark in the legend is too small to be cut into blocks, and one with an edge
        // in the colour of the page looks smaller than the others.
        for (const series of list(options.series)) {
          if (series.type === "bar" && series.itemStyle?.borderColor === surface) {
            marks.set(series.name, { ...marks.get(series.name), borderWidth: 0 });
          }
        }
        if (marks.size && !Array.isArray(options.legend) && !options.legend?.data) {
          const names = list(options.series).flatMap((series) =>
            ["pie", "funnel", "radar"].includes(series.type)
              ? list(series.data).map((item) => item?.name)
              : [series.name],
          );
          options.legend = {
            ...options.legend,
            data: [...new Set(names)]
              .filter((name) => name != null)
              .map((name) => ({ name, itemStyle: marks.get(name) ?? {} })),
          };
        }

        // The end of a line that is not final: the line itself has every value, and gaps
        // in the colour of the page are laid over its last part. So the tooltip, the
        // legend and the highlight see one series.
        const gaps = open.map(({ index, cut, width, series }) => ({
          id: `moja-gaps-${index}`,
          name: series.name,
          type: "line",
          data: series.data,
          smooth: series.smooth,
          smoothMonotone: series.smoothMonotone,
          step: series.step,
          connectNulls: series.connectNulls,
          xAxisIndex: series.xAxisIndex,
          yAxisIndex: series.yAxisIndex,
          symbol: "none",
          silent: true,
          animation: false,
          tooltip: { trigger: "none" },
          lineStyle: { type: [4, 5], cap: "butt", width: width + 1.5, opacity: 1, color: "rgba(0, 0, 0, 0)" },
          emphasis: { disabled: true },
          blur: { lineStyle: { opacity: 1 } },
        }));
        if (gaps.length) options.series = [...list(options.series), ...gaps];
        return { glowing, open: open.map(({ index, cut }) => ({ id: `moja-gaps-${index}`, cut, sideways, surface })) };
      };

      // One colour from faint to full: a heatmap reads as more or less, not as kinds.
      const STEPS = [10, 30, 52, 76, 100];
      const scaleOf = (color) =>
        STEPS.map((step) => `color-mix(in oklab, ${color} ${step}%, var(--muted))`);

      const applyHeat = (options, lang) => {
        const heat = list(options.series).filter((series) => series.type === "heatmap");
        if (!heat.length) return;
        const values = heat
          .flatMap((series) => list(series.data).map(valueOf))
          .filter((value) => Number.isFinite(value));
        // Not `Math.max(...values)`: a call takes only so many arguments.
        const min = options.visualMap?.min ?? values.reduce((a, b) => Math.min(a, b), 0);
        const max = options.visualMap?.max ?? (values.reduce((a, b) => Math.max(a, b), 0) || 1);
        const number = new Intl.NumberFormat(lang || undefined, { maximumFractionDigits: 1 });
        const scale = {
          min,
          max,
          orient: "horizontal",
          left: "center",
          bottom: 0,
          itemWidth: 10,
          itemHeight: 96,
          textStyle: { color: "var(--muted-foreground)" },
          text: [number.format(max), number.format(min)],
          inRange: { color: scaleOf(heat[0].color ?? "var(--chart-1)") },
        };
        if (!Array.isArray(options.visualMap)) options.visualMap = merge(scale, options.visualMap ?? {});
        for (const series of heat) {
          delete series.color;
          series.itemStyle = { borderRadius: 4, borderWidth: 2, borderColor: "var(--moja-surface)", ...series.itemStyle };
        }
        if (options.calendar) {
          const name = (style, year, month, day) =>
            new Intl.DateTimeFormat(lang || undefined, { ...style, timeZone: "UTC" }).format(
              Date.UTC(year, month, day),
            );
          // 1 January 2023 was a Sunday, where ECharts starts a week.
          const days = [...Array(7)].map((_, at) => name({ weekday: "short" }, 2023, 0, at + 1));
          options.calendar = list(options.calendar).map((calendar) =>
            merge(
              {
                top: 28,
                bottom: 36,
                // Short names are not short in every language.
                left: Math.max(40, 14 + 7 * Math.max(...days.map((day) => day.length))),
                right: 8,
                splitLine: { show: false },
                itemStyle: { color: "var(--muted)", borderWidth: 2, borderColor: "var(--moja-surface)" },
                dayLabel: {
                  firstDay: 1,
                  color: "var(--muted-foreground)",
                  nameMap: days,
                },
                monthLabel: {
                  color: "var(--muted-foreground)",
                  nameMap: [...Array(12)].map((_, at) => name({ month: "short" }, 2023, at, 1)),
                },
                yearLabel: { show: false },
              },
              calendar,
            ),
          );
        }
      };

      // The first column in the chart colours, everything after it grey: with a hue
      // for each node a flow would need more colours than anyone can tell apart.
      const applyFlow = (options) => {
        for (const series of list(options.series)) {
          if (series.type !== "sankey") continue;
          const later = new Set(list(series.links ?? series.edges).map((link) => link.target));
          const nodes = series.data ?? series.nodes ?? [];
          let first = 0;
          const painted = nodes.map((node) => ({
            ...node,
            itemStyle: {
              color:
                later.has(node.name) || first > 4
                  ? "var(--muted-foreground)"
                  : list(options.color)[first++] ?? `var(--chart-${first})`,
              ...node.itemStyle,
            },
          }));
          delete series.nodes;
          Object.assign(
            series,
            merge(
              {
                left: 8,
                right: 96,
                top: 12,
                bottom: 12,
                nodeWidth: 10,
                nodeGap: 14,
                draggable: false,
                // Its first draw goes on behind a cover that ECharts forgets to take off
                // when the drawing takes no time.
                animation: false,
                itemStyle: { borderWidth: 0, borderRadius: 3 },
                lineStyle: { color: "gradient", opacity: 0.35, curveness: 0.5 },
                label: { color: "var(--foreground)", fontSize: 12 },
                emphasis: { focus: "adjacency", lineStyle: { opacity: 0.6 } },
                blur: { itemStyle: { opacity: 0.25 }, lineStyle: { opacity: 0.08 }, label: { opacity: 0.4 } },
              },
              series,
            ),
            { data: painted },
          );
        }
      };

      // The legend, the strip and the plot share the box, and none covers another.
      const applyPlaces = (options, look, rtl) => {
        const side = { start: rtl ? "right" : "left", end: rtl ? "left" : "right" };
        const { legend } = look;
        const own = isObject(options.legend) ? options.legend : {};
        const room = {};
        if (legend === "none") options.legend = { show: false };
        else if (legend !== "auto") {
          const small = { color: "var(--muted-foreground)" };
          // It scrolls when it is too long, so it never needs more room than this.
          const place = side[legend]
            ? { orient: "vertical", top: "middle", [side[legend]]: 0, textStyle: { ...small, width: 80, overflow: "truncate" } }
            : { left: "center", [legend]: 0, textStyle: small };
          options.legend = {
            show: true,
            type: "scroll",
            align: rtl ? "right" : "left",
            pageIconSize: 10,
            pageIconColor: small.color,
            pageIconInactiveColor: "var(--border)",
            pageTextStyle: small,
            ...place,
            ...own,
          };
          room[side[legend] ?? legend] = side[legend] ? 112 : 36;
        }
        if (!Array.isArray(options.legend)) options.legend = { ...LEGENDS[look.legendShape], ...options.legend };

        if (look.brush && !options.dataZoom) {
          const below = legend === "bottom" || (legend === "auto" && own.bottom != null && (own.show ?? needsLegend(options)));
          const bottom = below ? 30 : 4;
          const sideways = list(options.yAxis)[0]?.type === "category";
          // Without a left and a right it is as wide as the plot.
          options.dataZoom = [
            {
              type: "slider",
              ...(sideways ? { yAxisIndex: 0, right: 4, width: 32 } : { xAxisIndex: 0, bottom, height: 32 }),
              filterMode: "filter",
              moveHandleSize: 0,
              brushSelect: false,
              showDetail: false,
              borderColor: "transparent",
              backgroundColor: "color-mix(in oklab, var(--muted) 60%, transparent)",
              fillerColor: "color-mix(in oklab, var(--chart-1) 14%, transparent)",
              handleIcon: "path://M0 3a3 3 0 0 1 3-3h4a3 3 0 0 1 3 3v24a3 3 0 0 1-3 3h-4a3 3 0 0 1-3-3z",
              handleSize: "80%",
              handleStyle: { color: "var(--background)", borderColor: "var(--chart-1)" },
              dataBackground: {
                lineStyle: { color: "var(--muted-foreground)", opacity: 0.4 },
                areaStyle: { color: "var(--muted-foreground)", opacity: 0.1 },
              },
              selectedDataBackground: {
                lineStyle: { color: "var(--chart-1)", opacity: 0.8 },
                areaStyle: { color: "var(--chart-1)", opacity: 0.15 },
              },
              emphasis: { handleStyle: { color: "var(--background)", borderColor: "var(--ring)" } },
            },
          ];
          if (sideways) room.right = 48;
          else room.bottom = bottom + 44;
        }

        if (!Object.keys(room).length) return;
        if (!Array.isArray(options.grid)) {
          const grid = { ...options.grid };
          for (const [edge, size] of Object.entries(room)) {
            grid[edge] = typeof grid[edge] === "number" ? Math.max(grid[edge], size) : (grid[edge] ?? size);
          }
          options.grid = grid;
        }
        // Round charts have no grid. A pie takes a box, the others a centre and a size.
        const shift = { top: ["50%", "57%"], bottom: ["50%", "43%"], left: ["60%", "50%"], right: ["40%", "50%"] };
        const edge = side[legend] ?? legend;
        if (!shift[edge]) return;
        for (const series of list(options.series)) {
          if (["pie", "funnel"].includes(series.type) && !series.center) series[edge] ??= room[edge];
        }
        for (const key of ["radar", "polar"]) {
          if (options[key]) {
            options[key] = list(options[key]).map((round) => ({ center: shift[edge], radius: "60%", ...round }));
          }
        }
      };

      const TOOLTIPS = {
        glass: {
          backgroundColor: "color-mix(in oklab, var(--popover) 65%, transparent)",
          extraCssText:
            "border-radius: var(--radius); box-shadow: var(--elevation-3); backdrop-filter: blur(12px);",
        },
        inverse: {
          backgroundColor: "var(--foreground)",
          borderColor: "var(--foreground)",
          textStyle: { color: "var(--background)", fontSize: 12 },
        },
        none: { show: false },
      };

      // --- The entrance --------------------------------------------------------
      // The finished drawing is uncovered, so no frame of it shows a false value.
      const INSETS = { start: "0 100% 0 0", end: "0 0 0 100%", center: "0 50%", up: "100% 0 0 0" };

      const uncover = (el, kind, duration, rtl) => {
        const timing = { duration, easing: "cubic-bezier(0.65, 0, 0.35, 1)", fill: "backwards" };
        if (kind === "edges") {
          el.style.mask =
            "linear-gradient(black, black) left / 50.5% 100% no-repeat, linear-gradient(black, black) right / 50.5% 100% no-repeat";
          return el.animate({ maskSize: ["0% 100%, 0% 100%", "50.5% 100%, 50.5% 100%"] }, timing);
        }
        if (kind === "sweep") {
          try {
            CSS.registerProperty({ name: "--moja-sweep", syntax: "<angle>", inherits: false, initialValue: "360deg" });
          } catch {
            // Registered by a chart before this one.
          }
          el.style.mask = "conic-gradient(black var(--moja-sweep), transparent 0)";
          return el.animate({ "--moja-sweep": ["0deg", "360deg"] }, timing);
        }
        const from = rtl && kind !== "up" ? { start: "end", end: "start", center: "center" }[kind] : kind;
        return el.animate({ clipPath: [`inset(${INSETS[from]})`, "inset(0)"] }, timing);
      };

      const themeDefaults = (options, fontFamily) => ({
        color: [1, 2, 3, 4, 5].map((n) => `var(--chart-${n})`),
        backgroundColor: "transparent",
        // The first draw is immediate. ECharts grows each part of a stack from
        // its own base, so a growing stack shows false values and false gaps.
        animationDuration: 0,
        animationDurationUpdate: 400,
        animationEasingUpdate: "cubicOut",
        textStyle: { color: "var(--muted-foreground)", fontFamily, fontSize: 12 },
        tooltip: {
          backgroundColor: "var(--popover)",
          borderColor: "var(--border)",
          borderWidth: 1,
          textStyle: { color: "var(--popover-foreground)", fontSize: 12 },
          padding: [8, 12],
          extraCssText: "border-radius: var(--radius); box-shadow: var(--elevation-3);",
          axisPointer: {
            lineStyle: { color: "var(--border)", type: "solid" },
            crossStyle: { color: "var(--muted-foreground)" },
            shadowStyle: { color: "var(--foreground)", opacity: 0.05 },
          },
        },
        legend: { show: needsLegend(options), textStyle: { color: "var(--muted-foreground)" } },
        grid: { left: 8, right: 24, top: 24, bottom: 8, containLabel: true },
      });

      const axisDefaults = (axis) =>
        merge(
          {
            axisLine: { lineStyle: { color: "var(--border)" } },
            axisTick: { show: false },
            axisLabel: { color: "var(--muted-foreground)" },
            splitLine: { lineStyle: { color: "var(--border)" } },
          },
          axis,
        );

      export default {
        mounted() {
          this.reduced = window.matchMedia("(prefers-reduced-motion: reduce)");
          this.begin();
        },

        updated() {
          if (this.chart) this.draw();
          else this.begin();
          if (this.waiting && !this.look().loading) this.reveal();
        },

        async begin() {
          if (!window.echarts && typeof window.loadEcharts === "function") {
            // A patch while the library is on its way starts nothing twice. The
            // box has its height already, so nothing moves when it is drawn.
            this.el.dataset.state = "loading";
            if (this.loading) return;
            this.loading = true;
            try {
              await window.loadEcharts();
            } catch (error) {
              console.error(`mojaui chart #${this.el.id}: window.loadEcharts failed.`, error);
            }
            this.loading = false;
            if (this.gone) return;
          }
          if (!window.echarts) return this.showMissing();
          this.el.replaceChildren();
          this.start();
        },

        destroyed() {
          this.gone = true;
          this.resizer?.disconnect();
          this.themer?.disconnect();
          this.watcher?.disconnect();
          this.rest();
          window.removeEventListener("beforeprint", this.uncovered);
          this.chart?.dispose();
        },

        look() {
          return JSON.parse(this.el.dataset.look || "{}");
        },

        // `--motion` is 0 under reduced motion and where the host turned it off.
        motion() {
          if (this.reduced.matches) return 0;
          const motion = parseFloat(getComputedStyle(this.el).getPropertyValue("--motion"));
          return Number.isFinite(motion) ? motion : 1;
        },

        // Once, when the chart is first seen. Until then the entrance stands at its
        // start; a page that is printed does not wait for it.
        reveal() {
          const { reveal, loading } = this.look();
          this.waiting = loading;
          if (loading || this.revealed || !reveal || reveal === "none") return;
          this.revealed = true;
          const motion = this.motion();
          if (!motion) return;
          this.rest();
          const rtl = getComputedStyle(this.el).direction === "rtl";
          const entrance = uncover(this.el, reveal, 1100 * motion, rtl);
          entrance.pause();
          entrance.finished.catch(() => {}).then(() => (this.el.style.mask = ""));
          this.uncovered = () => entrance.finish();
          window.addEventListener("beforeprint", this.uncovered, { once: true });
          this.watcher = new IntersectionObserver(
            ([entry]) => {
              if (!entry.isIntersecting) return;
              this.watcher.disconnect();
              entrance.play();
              this.flow();
            },
            { threshold: 0.15 },
          );
          this.watcher.observe(this.el.parentElement);
        },

        // The dashes of a `flowing` line. They rest after four seconds, so nothing on
        // the page moves for longer than a reader can stand, and run under the pointer.
        // Its own clock: ECharts stops its animations at each hover and new layout.
        flow() {
          const motion = this.motion();
          if (!motion || !this.chart || this.flowing) return;
          const lines = this.chart
            .getZr()
            .storage.getDisplayList(true)
            .filter(({ style }) => Array.isArray(style?.lineDash) && style.lineDash.join() === FLOW.join());
          if (!lines.length) return;
          const start = performance.now();
          const step = (now) => {
            const time = Math.max(0, now - start);
            for (const line of lines) line.setStyle("lineDashOffset", (-(FLOW[0] + FLOW[1]) * time) / (900 * motion));
            this.flowing = time < 4000 ? requestAnimationFrame(step) : null;
          };
          this.flowing = requestAnimationFrame(step);
        },

        rest() {
          cancelAnimationFrame(this.flowing);
          this.flowing = null;
        },

        // What depends on where the points are. The gaps at the end of a line that is
        // not final begin at its last final point, and a line that is flat in the part
        // the reader zoomed to loses its glow.
        fit() {
          if (!this.chart || !this.looks) return;
          const { open, glowing } = this.looks;
          const series = open.map(({ id, cut, sideways, surface }) => {
            const at = this.chart.convertToPixel({ [sideways ? "yAxisIndex" : "xAxisIndex"]: 0 }, cut);
            const line = sideways ? { x: 0, y: at, x2: 0, y2: at - 1 } : { x: at, y: 0, x2: at + 1, y2: 0 };
            const clear = alpha(surface, 0);
            const colorStops = [[0, clear], [0.5, clear], [0.5, surface], [1, surface]].map(([offset, color]) => ({ offset, color }));
            return { id, lineStyle: { color: { type: "linear", global: true, ...line, colorStops } } };
          });
          if (glowing.length) {
            const { startValue = 0, endValue = Infinity } = this.chart.getOption().dataZoom?.[0] ?? {};
            for (const line of glowing) {
              const flat = isFlat(line.data.slice(startValue, endValue + 1));
              if (flat !== line.was) series.push({ id: line.id, lineStyle: { shadowBlur: flat ? 0 : 14 } });
              line.was = flat;
            }
          }
          if (series.length) this.chart.setOption({ series });
        },

        // With `trace`, a veil in the colour of the page lies over what comes after the
        // pointer. Nothing is redrawn, and the numbers stay where they are.
        trace({ offsetX: x, offsetY: y } = {}) {
          const box = this.look().trace && this.chart.getModel().getComponent("grid")?.coordinateSystem?.getRect();
          this.veil?.hide();
          if (!box || x == null || !box.contain(x, y)) return;
          if (!this.veil) {
            this.veil = new window.echarts.graphic.Rect({ silent: true, z: 10 });
            this.chart.getZr().add(this.veil);
          }
          const { yAxis, xAxis } = this.chart.getOption();
          const sideways = yAxis[0].type === "category";
          const back = Boolean((sideways ? yAxis : xAxis)[0].inverse);
          const shape = sideways
            ? { x: box.x, width: box.width, y: back ? y : box.y, height: back ? box.y + box.height - y : y - box.y }
            : { y: box.y, height: box.height, x: back ? box.x : x, width: back ? x - box.x : box.x + box.width - x };
          this.veil.attr({ shape, style: { fill: surfaceOf(this.el), opacity: 0.75 } });
          this.veil.show();
        },

        select(mark) {
          const event = this.el.dataset.select;
          if (!event || mark.componentType !== "series") return;
          const detail = {
            id: this.el.parentElement.parentElement.id,
            series: mark.seriesName?.startsWith("series\0") ? null : mark.seriesName ?? null,
            name: mark.name ?? null,
            value: mark.value ?? null,
            index: mark.dataIndex,
          };
          if (this.el.hasAttribute("phx-target")) {
            const target = this.el.getAttribute("phx-target");
            this.pushEventTo(/^\d+$/.test(target) ? Number(target) : target, event, detail);
          } else this.pushEvent(event, detail);
        },

        showMissing() {
          this.el.dataset.state = "missing";
          const note = document.createElement("p");
          note.className =
            "flex h-full items-center justify-center text-center text-sm text-muted-foreground";
          note.textContent = this.el.dataset.missing;
          this.el.replaceChildren(note);
          if (this.warned) return;
          this.warned = true;
          console.error(
            `mojaui chart #${this.el.id}: window.echarts is not defined. Run "npm install echarts" and set window.echarts in your app.js (see the Chart docs).`,
          );
        },

        start() {
          this.resizer ??= new ResizeObserver(() => {
            this.chart?.resize();
            this.fit();
          });
          this.resizer.observe(this.el);
          // A theme change repaints with the other token values.
          this.themer ??= new MutationObserver(() => this.draw(true));
          this.themer.observe(document.documentElement, {
            attributes: true,
            attributeFilter: ["class", "data-theme"],
          });
          this.el.addEventListener("pointerenter", () => this.flow());
          this.draw(true);
          this.flow();
          this.reveal();
        },

        draw(recreate = false) {
          // A patch removes the state, and may bring the same options again.
          this.el.dataset.state = "ready";
          const state = this.el.dataset.options + this.el.dataset.look;
          if (!recreate && this.drawn === state) return;
          this.drawn = state;
          const look = this.look();

          let options;
          try {
            options = JSON.parse(this.el.dataset.options);
          } catch {
            console.error(`mojaui chart #${this.el.id}: data-options is not valid JSON.`);
            return;
          }

          // What the reader chose stays: the part they zoomed to, the series they hid.
          const before = this.chart?.getOption();

          this.rest();
          if (recreate && this.chart) {
            this.chart.dispose();
            this.chart = null;
          }
          if (!this.chart) {
            this.chart = window.echarts.init(this.el, null, {
              renderer: this.el.dataset.renderer || "svg",
            });
            // ECharts places each text itself, counting from its left end. The tooltip
            // beside the drawing keeps the direction of the page.
            this.el.firstElementChild.style.direction = "ltr";
            this.chart.on("click", (mark) => this.select(mark));
            this.chart.on("datazoom", () => this.fit());
            this.veil = null;
            this.chart.getZr().on("mousemove", (event) => this.trace(event));
            this.chart.getZr().on("globalout", () => this.trace());
            // Observing again reports the size once more. The box may have been
            // hidden just now and be back before the observer looks, unchanged.
            this.resizer.unobserve(this.el);
            this.resizer.observe(this.el);
          }

          this.chart.group = look.group || undefined;
          if (look.group) window.echarts.connect(look.group);

          const styles = getComputedStyle(this.el);
          const surface = surfaceOf(this.el);
          const lang = this.el.closest("[lang]")?.lang;
          const defaults = themeDefaults(options, styles.fontFamily);
          const tooltip = options.tooltip;
          options = sanitise(options);
          // Drawn as text inside the chart, so there is nothing to escape.
          if (tooltip?.renderMode === "richText") options.tooltip = tooltip;
          for (const key of ["xAxis", "yAxis", "angleAxis", "radiusAxis"]) {
            if (options[key]) options[key] = [].concat(options[key]).map(axisDefaults);
          }
          if (options.radar) {
            options.radar = [].concat(options.radar).map((radar) => ({
              axisName: { color: "var(--muted-foreground)" },
              axisLine: { lineStyle: { color: "var(--border)" } },
              splitLine: { lineStyle: { color: "var(--border)" } },
              splitArea: { show: false },
              ...radar,
            }));
          }
          applyKinds(options, lang);
          applyHeat(options, lang);
          applyFlow(options);
          applyPlaces(options, look, styles.direction === "rtl");
          defaults.tooltip = merge(defaults.tooltip, TOOLTIPS[look.tooltip] ?? {});
          options = merge(defaults, options);
          // ECharts measures a label without the tails of its letters.
          for (const grid of list(options.grid)) {
            if (grid.containLabel && typeof grid.bottom === "number") grid.bottom = Math.max(grid.bottom, 4);
          }
          options = resolveVars(options, styles, surface);
          options.series = [].concat(options.series ?? []);
          this.looks = applyLooks(options, look, surface);
          if (look.brush && before?.dataZoom?.[0]) {
            const { start, end } = before.dataZoom[0];
            options.dataZoom = list(options.dataZoom).map((zoom) => ({ ...zoom, start, end }));
          }
          if (before?.legend?.[0]?.selected && !options.legend.selected) {
            options.legend.selected = before.legend[0].selected;
          }
          // Some series types (a pie) bring their own first-draw animation, which
          // wins over the chart's. The first draw is immediate for them too.
          if (options.series) {
            options.series = []
              .concat(options.series)
              .map((series) => ({ animationDuration: options.animationDuration, ...series }));
          }
          options.animation = options.animation ?? this.motion() > 0;
          // Names beside a slice get an edge in the colour of the page.
          options.darkMode ??= isDark(surface);

          try {
            this.chart.setOption(options, { notMerge: true });
            this.fit();
          } catch (error) {
            // Most often a chart type or component the host has not registered.
            console.error(`mojaui chart #${this.el.id}: ECharts could not draw the options.`, error);
          }
        },
      };
    </script>
    """
  end

  defp look(assigns) do
    Phoenix.json_library().encode!(%{
      fill: assigns.fill,
      stroke: assigns.stroke,
      glow: assigns.glow,
      dots: assigns.dots,
      reveal: assigns.reveal,
      highlight: assigns.highlight,
      trace: assigns.trace,
      legend: assigns.legend,
      legendShape: assigns.legend_shape,
      tooltip: assigns.tooltip,
      brush: assigns.brush,
      group: assigns.group,
      loading: assigns.loading
    })
  end

  defp background("dots"),
    do:
      "[background-image:radial-gradient(currentColor_1px,transparent_1.5px)] [background-size:16px_16px]"

  defp background("grid"),
    do:
      "[background-image:linear-gradient(currentColor_1px,transparent_1px),linear-gradient(90deg,currentColor_1px,transparent_1px)] [background-size:24px_24px]"

  defp background("lines"),
    do:
      "[background-image:repeating-linear-gradient(135deg_in_srgb,currentColor_0_1px,transparent_1px_9px)]"

  defp background("checks"),
    do:
      "[background-image:repeating-conic-gradient(in_srgb,currentColor_0_25%,transparent_0_50%)] [background-size:16px_16px] opacity-40"

  defp one_of!(name, value, allowed) do
    if value not in allowed do
      raise ArgumentError,
            "<.chart #{name}=#{inspect(value)}> must be one of #{inspect(Enum.reject(allowed, &is_nil/1))}."
    end
  end

  defp require_label!(%{label: label}) when label in [nil, ""] do
    raise ArgumentError,
          "<.chart> is a picture and has no text of its own, so it needs a `label` (its accessible name). " <>
            "Add label={dgettext(\"moja_ui\", \"…\")}."
  end

  defp require_label!(_assigns), do: :ok
end
