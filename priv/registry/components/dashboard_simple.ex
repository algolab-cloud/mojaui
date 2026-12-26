defmodule MojaUI.Components.DashboardSimple do
  @moduledoc """
  A dashboard: figures, a chart over time, a table with a search and a short list, beside a sidebar.

  A block. The frame is `sidebar_simple`, with its attributes; inside are
  `stat`, `time_chart`, `toolbar`, `data_table` and `data_list`, open, with no
  box round each. It holds no data: the host gives every number and row and
  answers the events. `loading` draws placeholders in all four.

      <.dashboard_simple id="home" items={@items} current="home" stats={@stats}
        chart={@chart} rows={@rows} recent={@recent} filter={@filter} on_filter="filter">
        <:col :let={r} label="Order">{r.number}</:col>
        <:col :let={r} label="Total" align="end">{r.total}</:col>
      </.dashboard_simple>

  A stat is a map of `stat`'s attributes. The chart is a map with `title`,
  `x_label`, `series` and `data`, as `time_chart` takes them. A recent entry is
  a map with `title` and optionally `value`, `sub` and `navigate`, `patch` or
  `href`. A part that is not given (`stats={[]}`, no `chart`, no `:col`, no
  `recent`) is left out; an empty one says so.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Ctrl + B`, `⌘ + B` | Collapses or expands the sidebar; on a phone, opens or closes the sheet |
  | `Tab` | Moves through the trigger, the breadcrumb, the sidebar's links and the account button |
  | `Enter`, `Space` | On the account button, opens its menu |
  | `Escape` | Closes the account menu, or the sheet on a phone |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.DataList
  import MojaUI.Components.DataTable
  import MojaUI.Components.Empty
  import MojaUI.Components.SidebarSimple, only: [sidebar_simple: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]
  import MojaUI.Components.Stat
  import MojaUI.Components.TimeChart
  import MojaUI.Components.Toolbar

  @moja_ui_name "dashboard_simple"

  # What goes on to `sidebar_simple` as it is.
  @passed ~w(id current brand brand_note brand_icon user breadcrumb open on_open_change target cookie shortcut label sidebar_class class rest account_menu actions items)a

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, and an optional `count`."

  attr :title, :string,
    default: nil,
    doc: "The page's heading, for screen readers. Defaults to \"Dashboard\"."

  attr :loading, :boolean, default: false, doc: "Placeholders in every part."
  attr :stats, :list, default: [], doc: "The figures: maps of `stat`'s attributes."

  attr :chart, :map,
    default: nil,
    doc: "`%{title, x_label, series, data}`, and optionally `note` and `every`."

  attr :table_title, :string, default: nil, doc: "Names the table. Defaults to \"Records\"."
  attr :rows, :any, default: [], doc: "As on `data_table`."
  attr :query, :any, default: nil, doc: "As on `data_table`."
  attr :total, :integer, default: nil, doc: "As on `data_table`."
  attr :on_sort, :any, default: nil, doc: "As on `data_table`."
  attr :on_page, :any, default: nil, doc: "As on `data_table`."
  attr :on_select, :any, default: nil, doc: "As on `data_table`."
  attr :error, :any, default: nil, doc: "As on `data_table`."
  attr :on_retry, :any, default: nil, doc: "As on `data_table`."

  attr :filter, :any,
    default: nil,
    doc: "A form for the toolbar, with the search field `q`. Without it there is no toolbar."

  attr :on_filter, :any, default: nil, doc: "The toolbar's `phx-change`."
  attr :on_clear_search, :any, default: nil, doc: "Sent by the search field's clear button."

  attr :search_label, :string,
    default: nil,
    doc: "The search field's name. Defaults to \"Search\"."

  attr :recent, :list, default: nil, doc: "The short list."
  attr :recent_title, :string, default: nil, doc: "Defaults to \"Recent\"."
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
  slot :inner_block, doc: "More of the page, under the four parts."

  slot :col, doc: "A column of the table, as on `data_table`. `:let` gives the row." do
    attr :label, :string, required: true
    attr :sort_key, :string
    attr :field, :any
    attr :align, :string, values: ~w(start center end)
    attr :mobile, :string, values: ~w(title hidden)
    attr :class, :any
  end

  slot :filters, doc: "More controls in the toolbar, after the search field."
  slot :table_actions, doc: "Buttons at the end of the toolbar."

  def dashboard_simple(assigns) do
    assigns =
      assigns
      |> assign(:passed, Map.take(assigns, @passed))
      |> assign(:heading, assigns.title || dgettext("moja_ui", "Dashboard"))
      |> assign(:records, assigns.table_title || dgettext("moja_ui", "Records"))

    ~H"""
    <.sidebar_simple {@passed}>
      <div
        id={"#{@id}-dashboard"}
        class="@container flex min-w-0 flex-col gap-8"
        aria-busy={@loading && "true"}
      >
        <h1 class="sr-only">{@heading}</h1>

        <div
          :if={@loading && @stats != []}
          data-slot="stats-skeleton"
          class="grid gap-6 @lg:grid-cols-2 @3xl:grid-cols-4"
        >
          <div :for={_stat <- @stats} class="space-y-2">
            <.skeleton class="h-4 w-24" />
            <.skeleton class="h-8 w-32" />
          </div>
        </div>
        <.stat_band :if={!@loading && @stats != []} id={"#{@id}-stats"}>
          <.stat :for={stat <- @stats} {stat} />
        </.stat_band>

        <.skeleton :if={@loading && @chart} data-part="chart-skeleton" class="h-52 w-full" />
        <.time_chart
          :if={!@loading && @chart && @chart.data != []}
          id={"#{@id}-chart"}
          title={@chart.title}
          title_tag="h2"
          x_label={@chart.x_label}
          series={@chart.series}
          data={@chart.data}
          note={@chart[:note]}
          every={@chart[:every] || 1}
        />
        <section :if={!@loading && @chart && @chart.data == []} class="space-y-3">
          <h2 class="text-sm font-medium">{@chart.title}</h2>
          <.empty class="border py-8 md:py-8">
            <.empty_description>{dgettext("moja_ui", "No data")}</.empty_description>
          </.empty>
        </section>

        <div class={["grid min-w-0 gap-8", @recent && "@4xl:grid-cols-[minmax(0,1fr)_16rem]"]}>
          <section :if={@col != []} class="min-w-0 space-y-3" aria-labelledby={"#{@id}-records"}>
            <h2 id={"#{@id}-records"} class="text-sm font-medium">{@records}</h2>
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
                class="w-full sm:w-64"
              />
              {render_slot(@filters)}
              <:actions :if={@table_actions != []}>{render_slot(@table_actions)}</:actions>
            </.toolbar>
            <.data_table
              id={"#{@id}-rows"}
              label={@records}
              rows={@rows}
              query={@query}
              total={@total}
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
                :for={col <- @col}
                label={col.label}
                sort_key={col[:sort_key]}
                field={col[:field]}
                align={col[:align]}
                mobile={col[:mobile]}
                class={col[:class]}
              >
                {render_slot(col, row)}
              </:col>
              <:empty title={dgettext("moja_ui", "No records yet")} />
            </.data_table>
          </section>

          <section :if={@recent} class="min-w-0 space-y-1" aria-labelledby={"#{@id}-recent-title"}>
            <h2 id={"#{@id}-recent-title"} class="text-sm font-medium">
              {@recent_title || dgettext("moja_ui", "Recent")}
            </h2>
            <div :if={@loading} data-slot="recent-skeleton" class="space-y-4 py-3">
              <.skeleton :for={_n <- 1..3} class="h-8 w-full" />
            </div>
            <p :if={!@loading && @recent == []} class="py-3 text-sm text-muted-foreground">
              {dgettext("moja_ui", "Nothing yet")}
            </p>
            <.data_list :if={!@loading && @recent != []} id={"#{@id}-recent"} framed={false}>
              <.data_list_item
                :for={entry <- @recent}
                class="px-0"
                title={entry.title}
                value={entry[:value]}
                sub={entry[:sub]}
                navigate={entry[:navigate]}
                patch={entry[:patch]}
                href={entry[:href]}
              />
            </.data_list>
          </section>
        </div>
        {render_slot(@inner_block)}
      </div>
    </.sidebar_simple>
    """
  end
end
