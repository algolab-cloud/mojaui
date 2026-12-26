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

  `nil` in a series is a missing value: ECharts leaves a gap. Numbers made by
  `"compact"` and `"percent"` follow the page's `lang`.

  A new `options` value from the server (a LiveView patch) moves the chart
  to the new values with animation; the first draw is immediate, so a stack never
  shows a false value while it grows. Animation is off under `prefers-reduced-motion`. The chart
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
      <%!-- The name sits outside the ignored element, so a patch can change it. --%>
      <div role="img" aria-label={@label} class="h-full w-full">
        <div
          id={"#{@id}-canvas"}
          phx-hook=".Chart"
          phx-update="ignore"
          data-options={@json}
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

      const themeDefaults = (options, fontFamily) => ({
        color: [1, 2, 3, 4, 5].map((n) => `var(--chart-${n})`),
        backgroundColor: "transparent",
        // The first draw is immediate. ECharts grows each part of a stack from
        // its own base, so a growing stack shows false values and false gaps.
        animationDuration: 0,
        textStyle: { color: "var(--muted-foreground)", fontFamily, fontSize: 12 },
        tooltip: {
          backgroundColor: "var(--popover)",
          borderColor: "var(--border)",
          borderWidth: 1,
          textStyle: { color: "var(--popover-foreground)", fontSize: 12 },
          extraCssText: "border-radius: 8px; box-shadow: 0 4px 12px rgb(0 0 0 / 0.12);",
        },
        legend: { show: needsLegend(options), textStyle: { color: "var(--muted-foreground)" }, icon: "circle", itemWidth: 8, itemHeight: 8 },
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
              console.error(`MojaUI chart #${this.el.id}: window.loadEcharts failed.`, error);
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
          this.chart?.dispose();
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
            `MojaUI chart #${this.el.id}: window.echarts is not defined. Run "npm install echarts" and set window.echarts in your app.js (see the Chart docs).`,
          );
        },

        start() {
          this.resizer ??= new ResizeObserver(() => this.chart?.resize());
          this.resizer.observe(this.el);
          // A theme change repaints with the other token values.
          this.themer ??= new MutationObserver(() => this.draw(true));
          this.themer.observe(document.documentElement, {
            attributes: true,
            attributeFilter: ["class", "data-theme"],
          });
          this.draw(true);
        },

        draw(recreate = false) {
          // A patch removes the state, and may bring the same options again.
          this.el.dataset.state = "ready";
          if (!recreate && this.drawn === this.el.dataset.options) return;
          this.drawn = this.el.dataset.options;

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
          if (!this.chart) {
            this.chart = window.echarts.init(this.el, null, {
              renderer: this.el.dataset.renderer || "svg",
            });
            // Observing again reports the size once more. The box may have been
            // hidden just now and be back before the observer looks, unchanged.
            this.resizer.unobserve(this.el);
            this.resizer.observe(this.el);
          }

          const styles = getComputedStyle(this.el);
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
          applyKinds(options, this.el.closest("[lang]")?.lang);
          options = merge(defaults, options);
          options = resolveVars(options, styles);
          // Some series types (a pie) bring their own first-draw animation, which
          // wins over the chart's. The first draw is immediate for them too.
          if (options.series) {
            options.series = []
              .concat(options.series)
              .map((series) => ({ animationDuration: options.animationDuration, ...series }));
          }
          options.animation = options.animation ?? !this.reduced.matches;

          try {
            this.chart.setOption(options, { notMerge: true });
          } catch (error) {
            // Most often a chart type or component the host has not registered.
            console.error(`MojaUI chart #${this.el.id}: ECharts could not draw the options.`, error);
          }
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
