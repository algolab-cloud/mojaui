defmodule MojaUI.Components.DashboardFull do
  @moduledoc """
  A whole dashboard: figures with their change, a chart with a choice of time, and a table to work in.

  A block. The sidebar folds to icons and the page lies on it as a sheet of
  paper. The table sorts, filters, pages, hides columns, takes a selection, and
  a row opens in a `sheet` with your form. It holds no data and changes none:
  the host gives every number and row and answers the events.

      <.dashboard_full id="home" items={@items} current="home" stats={@stats}
        chart={@chart} ranges={@ranges} range={@range} on_range="range"
        rows={@rows} query={@query} on_sort="sort" on_page="page"
        filter={@filter} on_filter="filter" hidden={@hidden} on_column="column"
        on_row="open" detail={@row} detail_open={@row_open} on_detail_open_change="detail">
        <:col :let={r} key="number" label="Order">{r.number}</:col>
        <:col :let={r} key="total" label="Total" align="end">{r.total}</:col>
        <:row_menu :let={r}>…items of a `dropdown_menu`…</:row_menu>
        <:detail_body :let={r}>…a form for the row…</:detail_body>
      </.dashboard_full>

  A stat is a map of `stat`'s attributes. The chart is
  `%{title, x_label, series: [%{name: …}], data: [%{label: …, values: […]}]}`, and
  the browser needs ECharts, as for `chart`. A part that is not given is left
  out; an empty one says so.

  ## The columns

  A `:col` with a `key` can be hidden. `on_column` sends the key as `value` and
  whether it shows as `checked`; the host keeps the list `hidden`. A column
  without a `key` always shows.

  ## The row

  `on_row` sends the row's id as `id`. Keep `detail` when the sheet closes, and
  set only `detail_open`, so its content stays while it slides away.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Ctrl + B`, `⌘ + B` | Collapses or expands the sidebar; on a phone, opens or closes the sheet |
  | `Tab` | Moves through the sidebar, the chart's choices, the filters, the table and its pages |
  | `Enter`, `Space` | On a row's name, opens the row; on a menu's button, opens the menu |
  | `Escape` | Closes the open menu or the row's sheet |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Chart, only: [chart: 1]
  import MojaUI.Components.DataTable
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Segmented, only: [range_buttons: 1, segmented_tabs: 1]
  import MojaUI.Components.Sheet
  import MojaUI.Components.Sidebar, only: [sidebar_group: 1]
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, sidebar_nav: 1, layout: 2]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]
  import MojaUI.Components.Stat
  import MojaUI.Components.Toolbar

  @moja_ui_name "dashboard_full"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, and an optional `count`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."
  attr :secondary, :list, default: [], doc: "The same, at the bottom of the sidebar."

  attr :title, :string,
    default: nil,
    doc: "The page's heading, for screen readers. Defaults to \"Dashboard\"."

  attr :loading, :boolean, default: false, doc: "Placeholders in every part."
  attr :stats, :list, default: [], doc: "The figures: maps of `stat`'s attributes."

  attr :chart, :map,
    default: nil,
    doc: "`%{title, x_label, series, data}`, and optionally `note`."

  attr :ranges, :list, default: [], doc: "The chart's choices of time: `%{value: …, label: …}`."
  attr :range, :any, default: nil, doc: "The chosen one's `value`."
  attr :on_range, :any, default: nil, doc: "Sends the chosen one as `value`."

  attr :table_title, :string, default: nil, doc: "Names the table. Defaults to \"Records\"."
  attr :rows, :any, default: [], doc: "As on `data_table`."
  attr :query, :any, default: nil, doc: "As on `data_table`."
  attr :total, :integer, default: nil, doc: "As on `data_table`."
  attr :on_sort, :any, default: nil, doc: "As on `data_table`."
  attr :on_page, :any, default: nil, doc: "As on `data_table`."
  attr :on_select, :any, default: nil, doc: "As on `data_table`."
  attr :error, :any, default: nil, doc: "As on `data_table`."
  attr :on_retry, :any, default: nil, doc: "As on `data_table`."

  attr :views, :list,
    default: [],
    doc: "Quick filters over the table: `%{value: …, label: …}`, with an optional `count`."

  attr :view, :any, default: nil, doc: "The chosen one's `value`."
  attr :on_view, :any, default: nil, doc: "Sends the chosen one as `value`."

  attr :filter, :any,
    default: nil,
    doc: "A form with the search field `q`. Without it there is no search."

  attr :on_filter, :any, default: nil, doc: "The search's `phx-change`."
  attr :on_clear_search, :any, default: nil, doc: "Sent by the search field's clear button."

  attr :search_label, :string,
    default: nil,
    doc: "The search field's name. Defaults to \"Search\"."

  attr :hidden, :list, default: [], doc: "The `key`s of the columns that do not show."

  attr :on_column, :any,
    default: nil,
    doc: "Shows the \"Columns\" menu. Sends the key as `value`, and `checked`."

  attr :on_row, :any, default: nil, doc: "Sent with the row's `id` when a row is pressed."
  attr :detail, :any, default: nil, doc: "The row in the sheet."
  attr :detail_open, :boolean, default: false, doc: "Whether the sheet is open."

  attr :on_detail_open_change, :any,
    default: nil,
    doc: "As `on_open_change` of `sheet`; sends `open`."

  attr :detail_title, :string, default: nil, doc: "The sheet's title. Defaults to \"Details\"."
  attr :detail_note, :string, default: nil, doc: "A line under the sheet's title."

  attr :brand, :string, default: nil, doc: "The name at the top of the sidebar."
  attr :brand_note, :string, default: nil, doc: "A small line under `brand`."
  attr :brand_icon, :string, default: "layout-dashboard", doc: "The icon beside `brand`."

  attr :user, :map,
    default: nil,
    doc: "Who is signed in: `%{name: …, email: …}`. Shows the account button."

  attr :breadcrumb, :list,
    default: nil,
    doc:
      "The path in the header: `%{label: …}` maps with `navigate`, `patch` or `href`. " <>
        "The last one is the current page. Defaults to the current item."

  attr :open, :boolean, default: true, doc: "Expanded or collapsed, as on `sidebar`."
  attr :on_open_change, :any, default: nil, doc: "As on `sidebar`."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :cookie, :any, default: "sidebar_state", doc: "As on `sidebar`; `false` keeps none."
  attr :shortcut, :any, default: "b", doc: "As on `sidebar`; `false` for none."
  attr :label, :string, default: nil, doc: "The navigation's name. Defaults to \"Main menu\"."
  attr :sidebar_class, :any, default: nil, doc: "Merged onto the sidebar's container."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :account_menu, doc: "`dropdown_menu_item`s of the account button."
  slot :actions, doc: "Buttons at the end of the header."
  slot :inner_block, doc: "More of the page, under the table."

  slot :col, doc: "A column of the table, as on `data_table`. `:let` gives the row." do
    attr :key, :string, doc: "Lets the column be hidden, under this name."
    attr :label, :string, required: true
    attr :sort_key, :string
    attr :field, :any
    attr :align, :string, values: ~w(start center end)
    attr :mobile, :string, values: ~w(title hidden)
    attr :class, :any
  end

  slot :table_actions, doc: "Buttons after the \"Columns\" menu."
  slot :bulk, doc: "The actions on the selected rows, as on `data_table`."
  slot :row_menu, doc: "`dropdown_menu_item`s of a row's menu. `:let` gives the row."
  slot :detail_body, doc: "What the sheet holds, such as a form. `:let` gives the row."
  slot :detail_footer, doc: "The sheet's buttons. `:let` gives the row."

  def dashboard_full(assigns) do
    assigns =
      assign(assigns,
        frame: layout(assigns, assigns.items ++ assigns.secondary),
        heading: assigns.title || dgettext("moja_ui", "Dashboard"),
        records: assigns.table_title || dgettext("moja_ui", "Records"),
        shown: Enum.reject(assigns.col, &(&1[:key] && &1[:key] in assigns.hidden)),
        choices: Enum.filter(assigns.col, & &1[:key]),
        views: for(v <- assigns.views, do: %{value: v.value, label: view_label(v)})
      )

    ~H"""
    <.sidebar_layout {@frame} collapsible="icon" variant="inset">
      <:nav :let={sb}>
        <.sidebar_nav id={@id} items={@items} current={@current} sb={sb} tooltips />
        <.sidebar_group :if={@secondary != []} class="mt-auto">
          <.sidebar_nav id={@id} items={@secondary} current={@current} sb={sb} tooltips grouped />
        </.sidebar_group>
      </:nav>

      <div
        id={"#{@id}-dashboard"}
        class="@container flex min-w-0 flex-col gap-8"
        aria-busy={@loading && "true"}
      >
        <h1 class="sr-only">{@heading}</h1>
        <p :if={@loading} role="status" class="sr-only">{dgettext("moja_ui", "Loading")}</p>

        <div
          :if={@loading && @stats != []}
          data-slot="stats-skeleton"
          class="grid gap-6 @lg:grid-cols-2 @3xl:grid-cols-4"
        >
          <div :for={_stat <- @stats} class="space-y-2">
            <.skeleton class="h-4 w-24" />
            <.skeleton class="h-8 w-32" />
            <.skeleton class="h-4 w-20" />
          </div>
        </div>
        <.stat_band :if={!@loading && @stats != []} id={"#{@id}-stats"}>
          <.stat :for={stat <- @stats} {stat} />
        </.stat_band>

        <section :if={@chart} class="min-w-0 space-y-4" aria-labelledby={"#{@id}-chart-title"}>
          <div class="flex flex-wrap items-center justify-between gap-3">
            <div class="grid gap-0.5">
              <h2 id={"#{@id}-chart-title"} class="text-sm font-medium">{@chart.title}</h2>
              <p :if={@chart[:note]} class="text-sm text-muted-foreground">{@chart.note}</p>
            </div>
            <.range_buttons
              :if={@ranges != []}
              id={"#{@id}-ranges"}
              items={@ranges}
              value={@range}
              label={dgettext("moja_ui", "Period")}
              on_change={@on_range}
              target={@target}
            />
          </div>
          <.skeleton :if={@loading} data-part="chart-skeleton" class="h-64 w-full" />
          <.chart
            :if={!@loading && @chart.data != []}
            id={"#{@id}-chart"}
            class="h-64"
            label={@chart.title}
            headers={[@chart.x_label | Enum.map(@chart.series, & &1.name)]}
            rows={Enum.map(@chart.data, &[&1.label | &1.values])}
            options={options(@chart)}
          />
          <.empty :if={!@loading && @chart.data == []} class="h-64 border py-8 md:py-8">
            <.empty_description>{dgettext("moja_ui", "No data")}</.empty_description>
          </.empty>
        </section>

        <section :if={@col != []} class="min-w-0 space-y-4" aria-labelledby={"#{@id}-records"}>
          <div class="flex flex-wrap items-center gap-2">
            <h2 id={"#{@id}-records"} class={["text-sm font-medium", @views != [] && "sr-only"]}>
              {@records}
            </h2>
            <div :if={@views != []} class="min-w-0 max-w-full overflow-x-auto">
              <.segmented_tabs
                id={"#{@id}-views"}
                items={@views}
                value={@view}
                label={@records}
                on_change={@on_view}
                target={@target}
                class="w-max"
              />
            </div>
            <div class="ms-auto flex items-center gap-2">
              <.dropdown_menu
                :if={@on_column && @choices != []}
                id={"#{@id}-columns"}
                remount_on={Enum.map(@choices, & &1.label)}
              >
                <.dropdown_menu_trigger>
                  <.button id={"#{@id}-columns-button"} variant="outline" size="sm">
                    <.icon name="columns-3" />{dgettext("moja_ui", "Columns")}
                    <.icon name="chevron-down" />
                  </.button>
                </.dropdown_menu_trigger>
                <.dropdown_menu_content align="end">
                  <.dropdown_menu_checkbox_item
                    :for={col <- @choices}
                    value={col.key}
                    checked={col.key not in @hidden}
                    on_change={@on_column}
                    target={@target}
                  >
                    {col.label}
                  </.dropdown_menu_checkbox_item>
                </.dropdown_menu_content>
              </.dropdown_menu>
              {render_slot(@table_actions)}
            </div>
          </div>
          <.toolbar
            :if={@filter}
            for={@filter}
            id={"#{@id}-toolbar"}
            phx-change={@on_filter}
            phx-target={@target}
          >
            <.toolbar_search
              name={@filter[:q].name}
              value={@filter[:q].value || ""}
              label={@search_label || dgettext("moja_ui", "Search")}
              placeholder={@search_label || dgettext("moja_ui", "Search")}
              on_clear={@on_clear_search}
              target={@target}
              phx-debounce="300"
              class="w-full sm:w-72"
            />
          </.toolbar>
          <.data_table
            id={"#{@id}-rows"}
            label={@records}
            rows={@rows}
            query={@query}
            total={@total}
            row_click={@on_row && (&JS.push(@on_row, open(&1, @target)))}
            on_sort={@on_sort}
            on_page={@on_page}
            on_select={@on_select}
            loading={@loading}
            error={@error}
            on_retry={@on_retry}
            target={@target}
          >
            <:col
              :let={row}
              :for={col <- @shown}
              label={col.label}
              sort_key={col[:sort_key]}
              field={col[:field]}
              align={col[:align]}
              mobile={col[:mobile]}
              class={col[:class]}
            >
              {render_slot(col, row)}
            </:col>
            <:bulk :let={keys} :for={bulk <- @bulk}>{render_slot(bulk, keys)}</:bulk>
            <:action :let={row} :for={menu <- @row_menu}>
              <.dropdown_menu id={"#{@id}-row-#{row.id}-menu"} remount_on={row}>
                <.dropdown_menu_trigger label={dgettext("moja_ui", "Row actions")} />
                <.dropdown_menu_content align="end">
                  {render_slot(menu, row)}
                </.dropdown_menu_content>
              </.dropdown_menu>
            </:action>
            <:empty title={empty_title(@filter, @view, @views)} />
          </.data_table>
        </section>
        {render_slot(@inner_block)}
      </div>
      <:beside>
        <.sheet
          :if={@detail_body != []}
          id={"#{@id}-detail"}
          open={@detail_open}
          on_open_change={@on_detail_open_change}
          target={@target}
        >
          <.sheet_content for={"#{@id}-detail"} class="gap-0">
            <.sheet_header>
              <.sheet_title for={"#{@id}-detail"}>
                {@detail_title || dgettext("moja_ui", "Details")}
              </.sheet_title>
              <.sheet_description :if={@detail_note} for={"#{@id}-detail"}>
                {@detail_note}
              </.sheet_description>
            </.sheet_header>
            <div :if={@detail} class="min-h-0 flex-1 overflow-y-auto px-4 py-2">
              {render_slot(@detail_body, @detail)}
            </div>
            <.sheet_footer :if={@detail && @detail_footer != []}>
              {render_slot(@detail_footer, @detail)}
            </.sheet_footer>
          </.sheet_content>
        </.sheet>
      </:beside>
    </.sidebar_layout>
    """
  end

  defp open(row, nil), do: [value: %{id: row.id}]
  defp open(row, target), do: [value: %{id: row.id}, target: target]

  defp view_label(view) do
    assigns = %{label: view.label, count: view[:count]}

    ~H"""
    {@label}<span
      :if={@count}
      class="ms-1.5 rounded-xs bg-muted-foreground/15 px-1 text-xs tabular-nums"
    >{@count}</span>
    """
  end

  # A search or a view that finds nothing is not an empty table.
  defp empty_title(filter, view, views) do
    searched? = filter && filter[:q].value not in [nil, ""]
    narrowed? = views != [] && view != hd(views).value

    if searched? || narrowed?,
      do: dgettext("moja_ui", "Nothing fits these filters"),
      else: dgettext("moja_ui", "No records yet")
  end

  defp options(chart) do
    %{
      tooltip: %{trigger: "axis"},
      legend: %{show: length(chart.series) > 1, bottom: 0},
      grid: %{left: 8, right: 16, top: 12, bottom: if(length(chart.series) > 1, do: 32, else: 0)},
      xAxis: %{
        type: "category",
        data: Enum.map(chart.data, & &1.label),
        boundaryGap: false,
        axisLine: %{show: false},
        axisLabel: %{hideOverlap: true}
      },
      yAxis: %{type: "value", splitNumber: 3},
      series:
        for {series, i} <- Enum.with_index(chart.series) do
          color = "var(--#{series[:color] || "chart-#{rem(i, 5) + 1}"})"

          %{
            name: series.name,
            type: "line",
            smooth: true,
            symbol: "none",
            color: color,
            data: Enum.map(chart.data, &Enum.at(&1.values, i)),
            areaStyle: %{
              opacity: 0.4,
              color: %{
                type: "linear",
                x: 0,
                y: 0,
                x2: 0,
                y2: 1,
                colorStops: [
                  %{offset: 0, color: color},
                  %{offset: 1, color: "var(--background)"}
                ]
              }
            }
          }
        end
    }
  end
end
