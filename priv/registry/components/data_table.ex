defmodule MojaUI.Components.DataTable do
  @moduledoc """
  A table that sorts, selects and pages its rows, and becomes cards on a narrow screen.

  Class A: markup only, no JavaScript. The server owns the sort, the page and the
  selection in one `MojaUI.TableQuery`, and the headers, checkboxes and pager send
  events that it answers:

      <.data_table id="invoices" label="Invoices" rows={@invoices} query={@query}
        on_sort="sort" on_page="page" on_select="select">
        <:col :let={i} label="Invoice" sort_key="number">{i.number}</:col>
        <:col :let={i} label="Amount" sort_key="amount" align="end">{i.amount}</:col>
        <:bulk :let={ids}>
          <.button size="sm" phx-click="archive" phx-value-count={length(ids)}>Archive</.button>
        </:bulk>
        <:empty title="No invoices yet" />
      </.data_table>

      def handle_event("sort", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.sort(&1, params))}

      def handle_event("page", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.paginate(&1, params))}

      def handle_event("select", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.select(&1, params))}

  ## Rows

  `rows` is a list, not a stream. Give every row and the table sorts and pages
  them. For a long list give one page, already sorted, with `total`: see
  `MojaUI.TableQuery.page_info/2`.

  ## Sort and page in the URL

  With `patch`, a function from a query to a path, the headers and the pager are
  links in place of buttons, and `on_sort` and `on_page` are not used:

      patch={&("/invoices?" <> URI.encode_query(MojaUI.TableQuery.to_params(&1)))}

  ## Selection

  `on_select` adds a checkbox to every row and one to the header for the rows of
  the page. The selection holds across pages. While something is selected, a bar
  with the count, the `:bulk` actions and "Clear selection" stays at the bottom
  of the table. A selected row has `data-state="selected"`, and the checkbox says
  so to a screen reader; the row has no `aria-selected`, which belongs to a grid.

  The bar goes away with the selection, and the focus with it. An action that
  clears the selection moves the focus, for example to the box in the header:

      phx-click={JS.push("archive") |> JS.focus(to: "#invoices-select-all")}

  ## The four states

  The table shows its rows, `loading`, `error` or, with no rows, `:empty`, drawn
  with `list_state`. The pager and the bar hide in the last three.

  ## Narrow screens

  Below 640 px each row is a card: the first column is its title (or the column
  with `mobile="title"`), every other one is a line with its label, and
  `mobile="hidden"` leaves a column out. The sort buttons and the "select all"
  box stay above the cards.

  ## Keyboard

  Pattern: Table

  | Key | Action |
  |---|---|
  | `Tab` | Moves between the sort buttons, the checkboxes, the controls in the cells and the pager |
  | `Enter`, `Space` | On a sort button, sorts by the column, then changes the direction |
  | `Space` | On a checkbox, selects the row or every row of the page |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.ListState

  import MojaUI.Components.Pagination,
    only: [pagination: 1, pagination_content: 1, pagination_item: 1]

  import MojaUI.Components.Table

  alias MojaUI.TableQuery

  @moja_ui_name "data_table"

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The accessible name of the table."
  attr :rows, :list, required: true, doc: "Every row, or one page of them with `total`."

  attr :query, TableQuery,
    required: true,
    doc: "The sort, the page and the selection, from `MojaUI.TableQuery.new/1`."

  attr :total, :integer,
    default: nil,
    doc: "How many rows there are, when `rows` is only one page, already sorted."

  attr :row_key, :any,
    default: nil,
    doc: "A function from a row to its unique key. Defaults to the row's `id`."

  attr :row_click, :any,
    default: nil,
    doc:
      "A function from a row to a `%JS{}`, run by a click on its cells. It is for the pointer " <>
        "only: give the keyboard a link in one of the cells."

  attr :patch, :any,
    default: nil,
    doc: "A function from a query to a path. The headers and the pager become links to it."

  attr :on_sort, :any, default: nil, doc: "Event name or `%JS{}`. Sends `key`."
  attr :on_page, :any, default: nil, doc: "Event name or `%JS{}`. Sends `page`."

  attr :on_select, :any,
    default: nil,
    doc: "Event name or `%JS{}`. Sends `id`, `ids` or `none`. Adds the checkboxes."

  attr :loading, :boolean, default: false, doc: "Shows placeholder rows."

  attr :error, :any,
    default: nil,
    doc: "A message shown in place of the rows, or `true` for the translated default."

  attr :on_retry, :any,
    default: nil,
    doc: "Event name or `%JS{}` of the \"Try again\" button of `error`."

  attr :target, :any, default: nil, doc: "`phx-target` for every event of the table."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :col, required: true, doc: "A column. `:let` gives the row." do
    attr :label, :string, required: true, doc: "The heading, and the name of the line in a card."
    attr :sort_key, :string, doc: "Makes the column sortable, by this key."

    attr :field, :any,
      doc: "What the rows are sorted by: a key or a function. Defaults to the key of `sort_key`."

    attr :align, :string, values: ~w(start center end), doc: "`end` also lines up the digits."
    attr :mobile, :string, values: ~w(title hidden), doc: "Its place in a card below 640 px."
    attr :class, :any, doc: "Merged on the cells of the column."
  end

  slot :action, doc: "The controls of a row, in a last column. `:let` gives the row."
  slot :bulk, doc: "The actions on the selected rows. `:let` gives their keys."

  slot :empty, doc: "What to show with no rows. Its content is the action under the text." do
    attr :title, :string
    attr :description, :string
    attr :icon, :string
  end

  def data_table(assigns) do
    %{query: query, rows: rows} = assigns
    row_key = assigns.row_key || (&default_key/1)

    {entries, info} =
      if assigns.total,
        do: {rows, TableQuery.page_info(query, assigns.total)},
        else: TableQuery.page(query, rows, sort_value(assigns.col, query.sort_by))

    state =
      cond do
        assigns.loading -> :loading
        assigns.error -> :error
        entries == [] -> :empty
        true -> :rows
      end

    entries = for row <- entries, do: {to_string(row_key.(row)), row}
    keys = Enum.map(entries, &elem(&1, 0))
    selectable = assigns.on_select != nil

    assigns =
      assigns
      |> assign(:query, %{query | page: info.page})
      |> assign(:info, info)
      |> assign(:state, state)
      |> assign(:entries, entries)
      |> assign(:keys, keys)
      |> assign(:on_page_count, Enum.count(keys, &TableQuery.selected?(query, &1)))
      |> assign(:selectable, selectable)
      |> assign(:selected, TableQuery.selected(query))
      |> assign(:cols, with_roles(assigns.col))
      # what the header still shows above the cards
      |> assign(:card_tools, selectable or Enum.any?(assigns.col, & &1[:sort_key]))
      |> assign(
        :colspan,
        length(assigns.col) + if(selectable, do: 1, else: 0) +
          if(assigns.action != [], do: 1, else: 0)
      )

    # The roles are written out because the card layout changes `display`, and a
    # browser then drops the roles a table has by itself.
    ~H"""
    <div
      id={@id}
      data-slot="data-table"
      class={cn(["flex w-full min-w-0 flex-col gap-4", @class])}
      {@rest}
    >
      <p :if={@selectable} id={"#{@id}-status"} role="status" class="sr-only">
        {if @selected != [], do: selected_text(@selected)}
      </p>
      <div class={[
        "overflow-hidden rounded-md border",
        @state == :rows && "max-sm:overflow-visible max-sm:rounded-none max-sm:border-0"
      ]}>
        <.table
          id={"#{@id}-table"}
          role="table"
          aria-label={@label}
          aria-busy={@loading && "true"}
          class="max-sm:block"
        >
          <.table_header
            role="rowgroup"
            class={
              cn([
                "max-sm:block max-sm:[&_tr]:border-0",
                (@state != :rows or not @card_tools) && "max-sm:hidden"
              ])
            }
          >
            <.table_row
              role="row"
              class="hover:bg-transparent max-sm:flex max-sm:flex-wrap max-sm:items-center max-sm:gap-2 max-sm:border-0 max-sm:pb-3"
            >
              <.table_head
                :if={@selectable}
                role="columnheader"
                scope="col"
                class="w-10 ps-4 max-sm:flex max-sm:h-8 max-sm:w-full max-sm:items-center max-sm:gap-3"
              >
                <span class="flex items-center">
                  <.checkbox
                    id={"#{@id}-select-all"}
                    checked={@keys != [] and @on_page_count == length(@keys)}
                    indeterminate={@on_page_count > 0 and @on_page_count < length(@keys)}
                    disabled={@state != :rows}
                    hidden_input={false}
                    aria-label={dgettext("moja_ui", "Select all on this page")}
                    phx-click={@on_select}
                    phx-target={@target}
                    phx-value-ids={Phoenix.json_library().encode!(@keys)}
                  />
                </span>
                <span aria-hidden="true" class="font-normal sm:hidden">
                  {dgettext("moja_ui", "Select all on this page")}
                </span>
              </.table_head>
              <.table_head
                :for={col <- @cols}
                role="columnheader"
                scope="col"
                aria-sort={col[:sort_key] && aria_sort(@query, col.sort_key)}
                class={
                  cn([
                    "sm:first:ps-4 sm:last:pe-4",
                    align(col[:align]),
                    if(col[:sort_key], do: "max-sm:h-auto max-sm:p-0", else: "max-sm:hidden")
                  ])
                }
              >
                <.sort_button
                  :if={col[:sort_key]}
                  id={"#{@id}-sort-#{col.sort_key}"}
                  query={@query}
                  key={col.sort_key}
                  align={col[:align]}
                  patch={@patch}
                  on_sort={@on_sort}
                  target={@target}
                >
                  {col.label}
                </.sort_button>
                <span :if={!col[:sort_key]}>{col.label}</span>
              </.table_head>
              <.table_head
                :if={@action != []}
                role="columnheader"
                scope="col"
                class="w-0 pe-4 max-sm:hidden"
              >
                <span class="sr-only">{dgettext("moja_ui", "Actions")}</span>
              </.table_head>
            </.table_row>
          </.table_header>

          <.table_body
            role="rowgroup"
            class={cn(["max-sm:block", @state == :rows && "max-sm:space-y-3"])}
          >
            <.table_row
              :if={@state != :rows}
              role="row"
              class="hover:bg-transparent max-sm:block"
            >
              <.table_cell
                role="cell"
                colspan={@colspan}
                class="p-0 whitespace-normal max-sm:block"
              >
                <.list_skeleton :if={@state == :loading} rows={skeleton_rows(@query)} />
                <.list_error
                  :if={@state == :error}
                  message={if is_binary(@error), do: @error}
                  on_retry={@on_retry}
                  target={@target}
                />
                <.empty_state :if={@state == :empty} empty={@empty} />
              </.table_cell>
            </.table_row>
            <.table_row
              :for={{key, row} <- @entries}
              :if={@state == :rows}
              :key={key}
              id={row_id(@id, key)}
              role="row"
              data-state={@selectable && TableQuery.selected?(@query, key) && "selected"}
              class="max-sm:flex max-sm:flex-wrap max-sm:items-center max-sm:gap-x-3 max-sm:gap-y-2 max-sm:rounded-xl max-sm:border max-sm:p-4 max-sm:[[data-slot=table-body]_&:last-child]:border"
            >
              <.table_cell
                :if={@selectable}
                role="cell"
                class="w-10 sm:ps-4 max-sm:order-1 max-sm:w-auto max-sm:p-0"
              >
                <span class="flex items-center">
                  <.checkbox
                    id={"#{row_id(@id, key)}-select"}
                    checked={TableQuery.selected?(@query, key)}
                    hidden_input={false}
                    aria-label={dgettext("moja_ui", "Select row")}
                    aria-labelledby={"#{row_id(@id, key)}-select #{row_id(@id, key)}-title"}
                    phx-click={@on_select}
                    phx-target={@target}
                    phx-value-id={key}
                  />
                </span>
              </.table_cell>
              <.table_cell
                :for={col <- @cols}
                id={col.role == :title && "#{row_id(@id, key)}-title"}
                role="cell"
                phx-click={@row_click && @row_click.(row)}
                class={
                  cn([
                    "sm:first:ps-4 sm:last:pe-4",
                    align(col[:align]),
                    col[:align] == "end" && "tabular-nums",
                    @row_click && "cursor-pointer",
                    "max-sm:p-0 max-sm:text-start max-sm:whitespace-normal",
                    card_cell(col.role),
                    col[:class]
                  ])
                }
              >
                <%= if col.role == :field do %>
                  <span class="text-muted-foreground sm:hidden">{col.label}</span>
                  <div class="min-w-0 max-sm:text-end">{render_slot(col, row)}</div>
                <% else %>
                  {render_slot(col, row)}
                <% end %>
              </.table_cell>
              <.table_cell
                :if={@action != []}
                role="cell"
                class="w-0 text-end sm:pe-4 max-sm:order-3 max-sm:w-auto max-sm:p-0"
              >
                {render_slot(@action, row)}
              </.table_cell>
            </.table_row>
          </.table_body>
        </.table>
      </div>

      <div
        :if={@state == :rows and @selectable and @selected != []}
        id={"#{@id}-bulk"}
        role="region"
        aria-label={dgettext("moja_ui", "Actions on the selected rows")}
        data-slot="data-table-bulk"
        class="sticky bottom-4 z-10 flex flex-wrap items-center gap-2 rounded-md border bg-background p-2 ps-4 text-sm shadow-md"
      >
        <span class="me-auto font-medium tabular-nums">{selected_text(@selected)}</span>
        {render_slot(@bulk, @selected)}
        <.button
          id={"#{@id}-clear"}
          variant="ghost"
          size="icon-sm"
          label={dgettext("moja_ui", "Clear selection")}
          phx-click={clear(@on_select, "#{@id}-select-all")}
          phx-target={@target}
          phx-value-none="true"
        >
          <.icon name="x" />
        </.button>
      </div>

      <div
        :if={@state == :rows and @query.page_size != nil}
        data-slot="data-table-pager"
        class="flex flex-wrap items-center justify-between gap-x-4 gap-y-2"
      >
        <p id={"#{@id}-range"} role="status" class="text-sm text-muted-foreground tabular-nums">
          {dgettext("moja_ui", "Showing %{first}–%{last} of %{total}",
            first: @info.first,
            last: @info.last,
            total: @info.total
          )}
        </p>
        <.pagination class="mx-0 w-auto">
          <.pagination_content class="gap-2">
            <.pagination_item>
              <.page_button
                id={"#{@id}-previous"}
                page={@info.page - 1}
                disabled={@info.page <= 1}
                query={@query}
                patch={@patch}
                on_page={@on_page}
                target={@target}
              >
                {dgettext("moja_ui", "Previous")}
              </.page_button>
            </.pagination_item>
            <.pagination_item class="px-1 text-sm tabular-nums max-sm:hidden">
              {dgettext("moja_ui", "Page %{page} of %{count}",
                page: @info.page,
                count: @info.page_count
              )}
            </.pagination_item>
            <.pagination_item>
              <.page_button
                id={"#{@id}-next"}
                page={@info.page + 1}
                disabled={@info.page >= @info.page_count}
                query={@query}
                patch={@patch}
                on_page={@on_page}
                target={@target}
              >
                {dgettext("moja_ui", "Next")}
              </.page_button>
            </.pagination_item>
          </.pagination_content>
        </.pagination>
      </div>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :query, :any, required: true
  attr :key, :string, required: true
  attr :align, :string, default: nil
  attr :patch, :any, required: true
  attr :on_sort, :any, required: true
  attr :target, :any, required: true
  slot :inner_block, required: true

  defp sort_button(assigns) do
    assigns =
      assign(
        assigns,
        :event,
        if(assigns.patch,
          do: %{patch: assigns.patch.(TableQuery.sort(assigns.query, assigns.key))},
          else: %{
            "phx-click": assigns.on_sort,
            "phx-target": assigns.target,
            "phx-value-key": assigns.key
          }
        )
      )

    ~H"""
    <.button
      id={@id}
      variant="ghost"
      size="sm"
      class={[
        "max-sm:border",
        if(@align == "end", do: "sm:-me-2.5", else: @align != "center" && "sm:-ms-2.5")
      ]}
      {@event}
    >
      {render_slot(@inner_block)}
      <.icon
        name={sort_icon(@query, @key)}
        class={@query.sort_by != @key && "text-muted-foreground"}
      />
    </.button>
    """
  end

  attr :id, :string, required: true
  attr :page, :integer, required: true
  attr :disabled, :boolean, required: true
  attr :query, :any, required: true
  attr :patch, :any, required: true
  attr :on_page, :any, required: true
  attr :target, :any, required: true
  slot :inner_block, required: true

  # The `tabindex` keeps the focus on a link that loses its `href` on the last page.
  defp page_button(%{patch: patch} = assigns) when patch != nil do
    ~H"""
    <.button
      id={@id}
      variant="outline"
      size="sm"
      disabled={@disabled}
      tabindex={@disabled && "0"}
      patch={@patch.(TableQuery.paginate(@query, @page))}
    >
      {render_slot(@inner_block)}
    </.button>
    """
  end

  # `aria-disabled` in place of `disabled`: a button that becomes `disabled` on
  # the last page would drop the keyboard's focus.
  defp page_button(assigns) do
    ~H"""
    <.button
      id={@id}
      variant="outline"
      size="sm"
      aria-disabled={@disabled && "true"}
      phx-click={!@disabled && @on_page}
      phx-target={@target}
      phx-value-page={@page}
    >
      {render_slot(@inner_block)}
    </.button>
    """
  end

  attr :empty, :list, required: true

  defp empty_state(assigns) do
    assigns = assign(assigns, :slot, List.first(assigns.empty) || %{inner_block: nil})

    ~H"""
    <.list_empty
      icon={@slot[:icon] || "inbox"}
      title={@slot[:title]}
      description={@slot[:description]}
    >
      <:action :if={@slot.inner_block}>{render_slot(@slot)}</:action>
    </.list_empty>
    """
  end

  defp selected_text(selected) do
    count = length(selected)
    dngettext("moja_ui", "1 row selected", "%{count} rows selected", count, count: count)
  end

  # The bar goes away with the selection, so focus moves to the box in the header.
  defp clear(%JS{} = js, box), do: JS.focus(js, to: "##{box}")
  defp clear(event, box), do: event |> JS.push() |> JS.focus(to: "##{box}")

  defp default_key(%{id: id}), do: id
  defp default_key(%{"id" => id}), do: id

  defp default_key(row) do
    raise ArgumentError,
          "<.data_table> needs a `row_key` function, because this row has no `id`: #{inspect(row)}"
  end

  # A key may hold characters that an id, or a list of ids, cannot.
  defp row_id(id, key) do
    if key =~ ~r/\A[\w-]+\z/, do: "#{id}-row-#{key}", else: "#{id}-row-#{:erlang.phash2(key)}"
  end

  defp sort_value(cols, key) do
    case Enum.find(cols, &(key != nil and &1[:sort_key] == key)) do
      %{field: field} when is_function(field, 1) -> field
      %{field: field} when field != nil -> &Map.get(&1, field)
      _ -> nil
    end
  end

  defp with_roles(cols) do
    title =
      Enum.find_index(cols, &(&1[:mobile] == "title")) ||
        Enum.find_index(cols, &(&1[:mobile] != "hidden"))

    for {col, index} <- Enum.with_index(cols) do
      role =
        cond do
          index == title -> :title
          col[:mobile] == "hidden" -> :hidden
          true -> :field
        end

      Map.put(col, :role, role)
    end
  end

  defp card_cell(:title), do: "max-sm:order-2 max-sm:flex-1 max-sm:font-medium"
  defp card_cell(:hidden), do: "max-sm:hidden"

  defp card_cell(:field),
    do: "max-sm:order-4 max-sm:flex max-sm:basis-full max-sm:justify-between max-sm:gap-4"

  defp align("end"), do: "text-end"
  defp align("center"), do: "text-center"
  defp align(_start), do: nil

  defp aria_sort(%{sort_by: key, sort_dir: "desc"}, key), do: "descending"
  defp aria_sort(%{sort_by: key}, key), do: "ascending"
  defp aria_sort(_query, _key), do: "none"

  defp sort_icon(%{sort_by: key, sort_dir: "desc"}, key), do: "arrow-down"
  defp sort_icon(%{sort_by: key}, key), do: "arrow-up"
  defp sort_icon(_query, _key), do: "arrow-up-down"

  defp skeleton_rows(query), do: min(query.page_size || 5, 10)
end
