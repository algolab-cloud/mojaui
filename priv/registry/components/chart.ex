defmodule MojaUI.Components.Chart do
  @moduledoc """
  An interactive chart drawn by Apache ECharts, themed with the `--chart-*` tokens.

  Class B: markup plus a colocated hook (`phx-hook=".Chart"`), no UI SDK. The
  server renders a container with the chart's options as JSON; the hook draws
  them. It is optional: the host adds `echarts` itself, and the other chart
  components (`time_chart`, `bar_list`, `funnel_chart`) need nothing.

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

  A new `options` value from the server (a LiveView patch) redraws the chart
  with animation; animation is off under `prefers-reduced-motion`. The chart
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

  attr :class, :any, default: nil, doc: "Give the chart its height, for example `h-72`."
  attr :rest, :global

  def chart(assigns) do
    require_label!(assigns)

    if assigns.renderer not in ~w(svg canvas) do
      raise ArgumentError,
            "<.chart renderer=#{inspect(assigns.renderer)}> must be \"svg\" or \"canvas\"."
    end

    assigns =
      assign(assigns,
        json: Phoenix.json_library().encode!(assigns.options),
        missing_text:
          dgettext(
            "moja_ui",
            "The chart could not be drawn because the chart library is not loaded."
          )
      )

    ~H"""
    <div id={@id} data-slot="chart" class={cn(["relative h-72 w-full", @class])} {@rest}>
      <div
        id={"#{@id}-canvas"}
        phx-hook=".Chart"
        phx-update="ignore"
        role="img"
        aria-label={@label}
        data-options={@json}
        data-renderer={@renderer}
        data-missing={@missing_text}
        class="h-full w-full"
      >
      </div>
      <table :if={@headers && @rows} class="sr-only" data-slot="chart-table">
        <caption>{@label}</caption>
        <thead>
          <tr>
            <th :for={h <- @headers} scope="col">{h}</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={row <- @rows}>
            <th scope="row">{List.first(row)}</th>
            <td :for={cell <- Enum.drop(row, 1)}>{cell}</td>
          </tr>
        </tbody>
      </table>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Chart">
      // Draws the ECharts options in `data-options`. ECharts is not bundled
      // here: the host puts it on `window.echarts` (see the component doc).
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

      const resolveVars = (node, styles) => {
        if (typeof node === "string") {
          const match = node.match(CSS_VAR);
          if (!match) return node;
          const value = styles.getPropertyValue(match[1]).trim();
          return value ? toRgba(value) : node;
        }
        if (Array.isArray(node)) return node.map((child) => resolveVars(child, styles));
        if (node && typeof node === "object") {
          const out = {};
          for (const [key, value] of Object.entries(node)) out[key] = resolveVars(value, styles);
          return out;
        }
        return node;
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

      const compact = (value) => {
        const abs = Math.abs(value);
        if (abs >= 1e6) return `${+(value / 1e6).toFixed(1)}M`;
        if (abs >= 1e3) return `${+(value / 1e3).toFixed(1)}K`;
        return `${+(+value).toFixed(1)}`;
      };

      const FORMATTERS = { compact, percent: (value) => `${+(+value).toFixed(1)}%` };

      const axes = (options) =>
        ["xAxis", "yAxis", "angleAxis", "radiusAxis"].flatMap((key) =>
          [].concat(options[key] ?? []),
        );

      const applyKinds = (options) => {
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

      const themeDefaults = () => ({
        color: [1, 2, 3, 4, 5].map((n) => `var(--chart-${n})`),
        backgroundColor: "transparent",
        textStyle: { color: "var(--muted-foreground)", fontFamily: "inherit", fontSize: 12 },
        tooltip: {
          backgroundColor: "var(--popover)",
          borderColor: "var(--border)",
          borderWidth: 1,
          textStyle: { color: "var(--popover-foreground)", fontSize: 12 },
          extraCssText: "border-radius: 8px; box-shadow: 0 4px 12px rgb(0 0 0 / 0.12);",
        },
        legend: { textStyle: { color: "var(--muted-foreground)" }, icon: "circle", itemWidth: 8, itemHeight: 8 },
        grid: { left: 8, right: 8, top: 24, bottom: 8, containLabel: true },
      });

      const axisDefaults = (axis) => ({
        axisLine: { lineStyle: { color: "var(--border)" } },
        axisTick: { show: false },
        axisLabel: { color: "var(--muted-foreground)" },
        splitLine: { lineStyle: { color: "var(--border)" } },
        ...axis,
      });

      export default {
        mounted() {
          this.reduced = window.matchMedia("(prefers-reduced-motion: reduce)");
          if (!window.echarts) return this.showMissing();
          this.start();
        },

        updated() {
          if (this.chart) this.draw();
        },

        destroyed() {
          this.resizer?.disconnect();
          this.themer?.disconnect();
          this.chart?.dispose();
        },

        showMissing() {
          this.el.dataset.state = "missing";
          const note = document.createElement("p");
          note.className =
            "flex h-full items-center justify-center text-center text-sm text-muted-foreground";
          note.textContent = this.el.dataset.missing;
          this.el.replaceChildren(note);
          console.error(
            `MojaUI chart #${this.el.id}: window.echarts is not defined. Run "npm install echarts" and set window.echarts in your app.js (see the Chart docs).`,
          );
        },

        start() {
          this.resizer = new ResizeObserver(() => this.chart?.resize());
          this.resizer.observe(this.el);
          // A theme change repaints with the other token values.
          this.themer = new MutationObserver(() => this.draw(true));
          this.themer.observe(document.documentElement, {
            attributes: true,
            attributeFilter: ["class", "data-theme"],
          });
          this.draw(true);
        },

        draw(recreate = false) {
          let options;
          try {
            options = JSON.parse(this.el.dataset.options);
          } catch {
            console.error(`MojaUI chart #${this.el.id}: data-options is not valid JSON.`);
            return;
          }

          if (recreate && this.chart) {
            this.chart.dispose();
            this.chart = null;
          }
          this.chart ??= window.echarts.init(this.el, null, {
            renderer: this.el.dataset.renderer || "svg",
          });

          const defaults = themeDefaults();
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
          applyKinds(options);
          options = merge(defaults, options);
          options = resolveVars(options, getComputedStyle(document.documentElement));
          options.animation = options.animation ?? !this.reduced.matches;

          this.chart.setOption(options, { notMerge: true });
          this.el.dataset.state = "ready";
        },
      };
    </script>
    """
  end

  defp require_label!(%{label: label}) when label in [nil, ""] do
    raise ArgumentError,
          "<.chart> is a picture and has no text of its own, so it needs a `label` (its accessible name). " <>
            "Add label={dgettext(\"moja_ui\", \"…\")}."
  end

  defp require_label!(_assigns), do: :ok
end
