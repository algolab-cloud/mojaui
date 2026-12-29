defmodule MojaUI.Components.Table do
  @moduledoc """
  A table of rows and columns, in the parts of shadcn/ui new-york v4.

  Markup only, no JavaScript. `table/1` wraps the `<table>` in a
  `relative w-full overflow-x-auto` container, so a wide table scrolls inside
  the page and not the page itself. This is the plain table; the data table
  (sorting, filtering, selection) is a separate component.

      <.table>
        <.table_caption>A list of recent invoices</.table_caption>
        <.table_header>
          <.table_row>
            <.table_head>Invoice</.table_head>
            <.table_head class="text-end">Amount</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row>
            <.table_cell class="font-medium">INV001</.table_cell>
            <.table_cell class="text-end tabular-nums">250.00</.table_cell>
          </.table_row>
        </.table_body>
      </.table>

  Numbers line up when you add the `tabular-nums` class to their cells (and
  `text-end` to align them to the end of the column). A selected row has
  `data-state="selected"`, which gives it the `bg-muted` fill; the row carries no
  `aria-selected`, because a table row is not selectable by itself. Name the
  selection with a checkbox in the row.

  ## Looks

  `size` is the height of the rows (`sm`, `default`, `lg`), `striped` shades every second
  one, and `lines` draws them between the `cells` too, or not at all (`none`). `sticky`
  keeps the heading in view while the rows scroll under it; give the container a
  height, and name the surface when it is not the page's:

      <.table size="sm" striped sticky container_class="max-h-96">…</.table>
      <.table sticky class="[--table-surface:var(--card)]" container_class="max-h-96">…</.table>

  `enter` on a `table_row` lets that row come in when it is added. Set it only on a row that
  arrives while the person is looking, such as one that `stream_insert/3` puts in,
  and not on the rows the page starts with.

  ## Keyboard

  Pattern: none

  No keys of its own. Cells are not focusable; links and controls inside them are. With
  `label` the container is a stop for Tab, and the arrow keys scroll it.
  """
  use MojaUI.Component

  @moja_ui_name "table"

  # On the `<table>`, for the parts inside: function components share no context.
  @heights %{
    "sm" => "[&_td]:py-1 [&_th]:h-8",
    "default" => nil,
    "lg" => "[&_td]:py-3.5 [&_th]:h-12"
  }

  @lines %{
    "rows" => nil,
    "cells" => "[&_:is(th,td):not(:last-child)]:border-e",
    "none" => "[&_:is(thead,tbody,tfoot)_tr]:border-0"
  }

  @striped "[&_tbody>tr:nth-child(even):not(:hover,[data-state=selected])]:bg-muted/50"

  # The line under the heading is a shadow: a border does not travel with a sticky cell.
  @sticky "[&_thead_th]:sticky [&_thead_th]:top-0 [&_thead_th]:z-10 " <>
            "[&_thead_th]:bg-[var(--table-surface,var(--background))] " <>
            "[&_thead_th]:shadow-[inset_0_-1px_0_var(--border)]"

  @doc "The `<table>`, inside a scrolling container."
  attr :label, :string,
    default: nil,
    doc:
      "Names the scrolling container and makes it focusable, so the arrow keys scroll a " <>
        "table that is wider than the screen. Give it when no cell holds a link or a control."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The height of the rows."

  attr :striped, :boolean, default: false, doc: "Shades every second row."

  attr :lines, :string,
    default: "rows",
    values: ~w(rows cells none),
    doc: "The lines between rows, between rows and columns, or none."

  attr :sticky, :boolean,
    default: false,
    doc: "The heading stays while the rows scroll. Needs a height in `container_class`."

  attr :container_class, :any,
    default: nil,
    doc: "Merged on the scrolling container, for instance `max-h-96` to scroll down in it too."

  attr :class, :any, default: nil, doc: "Merged after the base classes, on the `<table>`."
  attr :rest, :global, doc: "Spread on the `<table>`."
  slot :inner_block, required: true

  def table(assigns) do
    assigns =
      assign(assigns, :look, [
        fetch!(@heights, :size, assigns.size),
        fetch!(@lines, :lines, assigns.lines),
        assigns.striped && @striped,
        assigns.sticky && @sticky
      ])

    ~H"""
    <div
      data-slot="table-container"
      role={@label && "region"}
      aria-label={@label}
      tabindex={@label && "0"}
      class={cn(["relative w-full overflow-x-auto", @container_class])}
    >
      <table data-slot="table" class={cn(["w-full caption-bottom text-sm", @look, @class])} {@rest}>
        {render_slot(@inner_block)}
      </table>
    </div>
    """
  end

  defp fetch!(map, name, value) do
    case map do
      %{^value => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.table> has no #{name} #{inspect(value)}; use one of #{inspect(Map.keys(map))}"
    end
  end

  @doc "The `<thead>`. Its rows get a bottom border."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def table_header(assigns) do
    ~H"""
    <thead data-slot="table-header" class={cn(["[&_tr]:border-b", @class])} {@rest}>
      {render_slot(@inner_block)}
    </thead>
    """
  end

  @doc "The `<tbody>`. The last row has no bottom border."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def table_body(assigns) do
    ~H"""
    <tbody data-slot="table-body" class={cn(["[&_tr:last-child]:border-0", @class])} {@rest}>
      {render_slot(@inner_block)}
    </tbody>
    """
  end

  @doc "The `<tfoot>`, for totals."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def table_footer(assigns) do
    ~H"""
    <tfoot
      data-slot="table-footer"
      class={cn(["border-t bg-muted/50 font-medium [&>tr]:last:border-b-0", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </tfoot>
    """
  end

  @doc """
  A row. It darkens on hover, and `data-state="selected"` gives it the `bg-muted`
  fill.
  """
  attr :enter, :boolean,
    default: false,
    doc: "The row comes in when it is added. For a row that arrives later, as from a stream."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the `<tr>`: `data-state`, `id`, `phx-*`."
  slot :inner_block, required: true

  def table_row(assigns) do
    ~H"""
    <tr
      data-slot="table-row"
      class={
        cn([
          "border-b transition-colors hover:bg-muted/50 has-aria-expanded:bg-muted/50 data-[state=selected]:bg-muted",
          @enter && "animate-enter",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </tr>
    """
  end

  @doc "A column heading, `<th>`. Add `scope=\"col\"` through `rest` when it helps."
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(scope colspan rowspan abbr)
  slot :inner_block, required: true

  def table_head(assigns) do
    ~H"""
    <th
      data-slot="table-head"
      class={
        cn([
          "h-10 px-2 text-start align-middle font-medium whitespace-nowrap text-foreground " <>
            "[&:has([role=checkbox])]:pe-0 [&>[role=checkbox]]:translate-y-[2px]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </th>
    """
  end

  @doc "A cell, `<td>`."
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(colspan rowspan headers)
  slot :inner_block, required: true

  def table_cell(assigns) do
    ~H"""
    <td
      data-slot="table-cell"
      class={
        cn([
          "p-2 align-middle whitespace-nowrap " <>
            "[&:has([role=checkbox])]:pe-0 [&>[role=checkbox]]:translate-y-[2px]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </td>
    """
  end

  @doc "The table's caption. It sits below the table (`caption-bottom`)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def table_caption(assigns) do
    ~H"""
    <caption
      data-slot="table-caption"
      class={cn(["mt-4 text-sm text-muted-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </caption>
    """
  end
end
