defmodule MojaUIDocsWeb.ChartsLive do
  @moduledoc """
  The chart gallery, `/charts/:type`: every example of the `chart` component
  whose name starts with that type, live, each with its code to copy or to read
  in a sheet. `looks` has the options that every type shares. A new `priv/registry/examples/chart/bar_….ex` shows up by itself.
  """
  use Phoenix.LiveView
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Separator, only: [separator: 1]
  import MojaUI.Components.Sheet
  import MojaUIDocsWeb.DocComponents, only: [code_switch: 1]
  import MojaUIDocsWeb.PageComponents
  import MojaUIDocsWeb.PageIcons

  alias MojaUIDocs.{Examples, GoEdition}
  alias MojaUIDocsWeb.Layouts

  @types %{
    "area" => ["area_"],
    "bar" => ["bar_"],
    "composed" => ["composed_"],
    "heatmap" => ["heatmap_"],
    "line" => ["line_"],
    "looks" => ~w(playground select reveal background legend loading group),
    "pie" => ["pie_", "donut"],
    "radar" => ["radar_"],
    "radial" => ["radial_"],
    "sankey" => ["sankey_"],
    "tooltip" => ["tooltip_"]
  }
  # The one with a choice comes first, then the plainest one.
  @first ~w(interactive basic vertical bar playground select)
  @wide ~w(area_interactive bar_interactive line_interactive heatmap_year playground select)

  @impl true
  def mount(_params, _session, socket), do: {:ok, assign(socket, shown: nil, open: false)}

  @impl true
  def handle_params(%{"type" => type}, _uri, socket) do
    if not is_map_key(@types, type) do
      raise MojaUIDocs.NotFoundError, "no charts #{inspect(type)}"
    end

    {_, title, _} = List.keyfind(types(), type, 0)

    {:noreply,
     assign(socket,
       type: type,
       type_title: title,
       charts: charts(type),
       open: false,
       page_title: title
     )}
  end

  @impl true
  def handle_event("code", %{"name" => name}, socket) do
    case Enum.find(socket.assigns.charts, &(&1.name == name)) do
      nil -> {:noreply, socket}
      chart -> {:noreply, assign(socket, shown: chart, open: true)}
    end
  end

  def handle_event("code-open", %{"open" => open}, socket),
    do: {:noreply, assign(socket, open: open == true)}

  @doc "The examples of one type, in the order of the page."
  def charts(type) do
    prefixes = Map.fetch!(@types, type)

    go = GoEdition.examples("chart")

    "chart"
    |> Examples.for_component()
    |> Enum.filter(&String.starts_with?(&1.name, prefixes))
    |> Enum.map(
      &Map.merge(&1, %{source: Examples.host_source("chart", &1.source), go: go[&1.name] || ""})
    )
    |> Enum.sort_by(fn %{name: name} ->
      {Enum.find_index(@first, &String.ends_with?("_" <> name, "_" <> &1)) || length(@first),
       name}
    end)
  end

  defp types do
    [
      {"area", dgettext("pages", "Area charts"), "/charts/area"},
      {"bar", dgettext("pages", "Bar charts"), "/charts/bar"},
      {"line", dgettext("pages", "Line charts"), "/charts/line"},
      {"composed", dgettext("pages", "Mixed charts"), "/charts/composed"},
      {"pie", dgettext("pages", "Pie charts"), "/charts/pie"},
      {"radar", dgettext("pages", "Radar charts"), "/charts/radar"},
      {"radial", dgettext("pages", "Radial charts"), "/charts/radial"},
      {"heatmap", dgettext("pages", "Heatmaps"), "/charts/heatmap"},
      {"sankey", dgettext("pages", "Flow charts"), "/charts/sankey"},
      {"looks", dgettext("pages", "Looks"), "/charts/looks"},
      {"tooltip", dgettext("pages", "Tooltips"), "/charts/tooltip"}
    ]
  end

  defp type_icon("area"), do: "chart-area"
  defp type_icon("bar"), do: "chart-column"
  defp type_icon("line"), do: "chart-line"
  defp type_icon("composed"), do: "trending-up"
  defp type_icon("pie"), do: "chart-pie"
  defp type_icon("radar"), do: "radar"
  defp type_icon("radial"), do: "loader"
  defp type_icon("heatmap"), do: "calendar-days"
  defp type_icon("sankey"), do: "blocks"
  defp type_icon("looks"), do: "palette"
  defp type_icon("tooltip"), do: "mouse-pointer-2"

  @impl true
  def render(assigns) do
    assigns = assign(assigns, types: types(), wide: @wide)

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <.hero id="charts-hero" title={dgettext("pages", "Charts in your own colours")}>
        <:note><.announcement /></:note>
        <p>
          {dgettext(
            "pages",
            "Drawn by Apache ECharts in the colours of your theme, light and dark. Each brings its numbers as a table for screen readers."
          )}
        </p>
        <:actions>
          <.button href="#charts">{dgettext("pages", "Browse the charts")}</.button>
          <.button variant="secondary" navigate="/components/chart">
            {dgettext("pages", "How to use them")}
          </.button>
        </:actions>
      </.hero>

      <div id="charts" class="mx-auto max-w-360 scroll-mt-20 px-4 pb-20 sm:px-6">
        <.page_nav
          id="charts-nav"
          label={dgettext("pages", "Kinds of charts")}
          current={@type}
          items={@types}
        />
        <div
          id={"charts-" <> @type}
          class="mt-4 grid items-start gap-x-8 gap-y-12 md:grid-cols-2 xl:grid-cols-3"
        >
          <section
            :for={chart <- @charts}
            id={"card-" <> chart.name}
            class={["min-w-0", chart.name in @wide && "col-span-full"]}
          >
            <div class="flex h-10 items-center gap-1 ps-3 pe-1">
              <h2 class="flex min-w-0 flex-1 items-center gap-2 text-sm font-normal text-muted-foreground">
                <.page_icon name={type_icon(@type)} class="size-3.5" />
                <span class="truncate">{@type_title}</span>
                <span class="sr-only">{chart.module.title()}</span>
              </h2>
              <span
                :for={{edition, text} <- [{"liveview", chart.source}, {"go", chart.go}]}
                data-edition={edition}
              >
                <.copy_button
                  id={"copy-#{edition}-#{chart.name}"}
                  text={text}
                  label={dgettext("pages", "Copy the code: %{title}", title: chart.module.title())}
                />
              </span>
              <.separator orientation="vertical" class="mx-1.5 h-4!" />
              <.button
                id={"code-" <> chart.name}
                variant="outline"
                size="sm"
                class="h-7 px-2.5 text-xs"
                phx-click="code"
                phx-value-name={chart.name}
                aria-label={dgettext("pages", "View code: %{title}", title: chart.module.title())}
              >
                {dgettext("pages", "View code")}
              </.button>
            </div>
            <div class="*:max-w-none! *:p-0!">
              <.live_component module={chart.module} id={"chart-" <> chart.name} />
            </div>
          </section>
        </div>
      </div>

      <div :if={@type == "tooltip"} id="show-tips" phx-hook=".ShowTips" hidden></div>

      <.sheet id="chart-code" open={@open} on_open_change="code-open">
        <.sheet_content for="chart-code" class="w-full gap-0 sm:max-w-2xl">
          <.sheet_header>
            <.sheet_title for="chart-code">{@shown && @shown.module.title()}</.sheet_title>
            <.sheet_description for="chart-code">
              {dgettext("pages", "The whole example. Change the numbers and it is yours.")}
            </.sheet_description>
          </.sheet_header>
          <div class="min-h-0 flex-1 overflow-auto px-4 pb-4">
            <.code_switch id="chart-code-switch" class="mb-3" />
            <div :if={@shown} data-edition="liveview">
              <.file_code
                id={"chart-source-" <> @shown.name}
                code={@shown.source}
                title={@shown.name <> ".ex"}
              />
            </div>
            <div :if={@shown} data-edition="go">
              <.file_code
                id={"chart-go-" <> @shown.name}
                code={@shown.go}
                title={@shown.name <> ".templ"}
                lang="templ"
              />
            </div>
          </div>
        </.sheet_content>
      </.sheet>
    </Layouts.app>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ShowTips">
      // This page is about tooltips, so each chart opens one by itself. A
      // pointer moves it, as anywhere.
      export default {
        mounted() {
          // The library may still be on its way: until then no chart is ready.
          this.timer = setInterval(() => {
            if (document.querySelector("#charts [data-slot=chart] [data-state=loading]")) return;
            clearInterval(this.timer);
            for (const el of document.querySelectorAll("#charts [data-slot=chart] [data-state=ready]")) {
              window.echarts
                ?.getInstanceByDom(el)
                ?.dispatchAction({type: "showTip", seriesIndex: 0, dataIndex: 3});
            }
          }, 100);
        },
        destroyed() {
          clearInterval(this.timer);
        },
      };
    </script>
    """
  end
end
