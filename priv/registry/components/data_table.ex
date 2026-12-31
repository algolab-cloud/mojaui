defmodule MojaUI.Components.DataTable do
  @moduledoc """
  A table that sorts, selects and pages its rows, and becomes cards on a narrow screen.

  The server owns the sort, the page and the selection in one
  `MojaUI.TableQuery`, and the headers, checkboxes and pager send events that it
  answers. That needs no JavaScript; typing in a cell, dragging a row or a column, the
  "Table view" button and loading on scroll bring one hook of the table's own:

      <.data_table id="invoices" label="Invoices" rows={@invoices} query={@query}
        on_sort="sort" on_page="page" on_select="select">
        <:col :let={i} label="Invoice" sort_key="number">{i.number}</:col>
        <:col :let={i} label="Amount" sort_key="amount" align="end">{i.amount}</:col>
        <:bulk><.button size="sm" phx-click="archive">Archive</.button></:bulk>
        <:empty title="No invoices yet" />
      </.data_table>

      def handle_event("sort", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.sort(&1, params))}

      def handle_event("page", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.paginate(&1, params))}

      def handle_event("select", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.select(&1, params))}

      # `keep` first, always: see "Selection"
      def handle_event("archive", _params, socket) do
        %{query: query, invoices: invoices} = socket.assigns
        query = MojaUI.TableQuery.keep(query, Enum.map(invoices, & &1.id))
        archive(MojaUI.TableQuery.selected(query))
        …
      end

  ## Rows

  Give every row in a list and the table sorts and pages them. For a long list
  give one page, already sorted, with `total`: see `MojaUI.TableQuery.page_info/2`.
  Without `query` the table is a plain one: the rows as they are, with no sorting,
  selection or pager.

  Extra attributes on a row, such as an open row or a status, come from
  `row_attrs`, a function from a row to a map: `&%{"data-open": &1.open}`. A
  `class` in it is merged. `row_id` gives a row's DOM id and defaults to one made
  from its key.

  ## Opening a row

  With `row_link`, a function from a row to a path, the title cell holds a link to
  it. With `row_click`, a function from a row to a `%JS{}`, it holds a button.
  Both are real controls: `Tab` reaches them and `Enter` runs them, in the card
  layout too. A click on any other cell of the row does the same, once. A row for
  which the function gives `nil` does not open. Pass one of the two, not both.

  Keep the title column to text: a control inside it would sit inside the link.
  Put the controls of a row in `:action`, where a click never opens the row. In
  any other column a control without a `phx-click` of its own opens the row too,
  and so does selecting text with the pointer.

  ## Rows from a stream

  `rows` may be a LiveView stream (`phx-update="stream"`), for a list that is
  inserted and removed one row at a time. A stream cannot be read by the table,
  so what needs the rows does not work with it, and these raise `ArgumentError`:

    * `on_select`, for the selection, and `row_id`, because a row's id is the
      stream's.
    * `query` without `total`, because the table would have to sort and page the
      rows. With `total` the host sorts, pages and resets the stream, and
      the headers and the pager only send events.

  The empty state still shows: its row is hidden by CSS while any row is there.
  `loading` and `error` hide the stream's rows. A stream row is rendered when it
  is inserted, so `row_attrs`, `row_click` and `row_link` do not see a later change
  of your assigns: insert the row again with `stream_insert/3`.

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

  The selection can hold a row that is gone, deleted or filtered out. With every
  row in `rows`, the bar leaves those out, but `selected/1` in your event handler
  does not: without `MojaUI.TableQuery.keep/2` the bar says 1 row and the action
  takes 2. With `total` the table sees one page only, so the bar counts them too.
  There, call `keep/2` each time the rows load, with the selected keys that the
  list still holds: see "Rows that are gone" in `MojaUI.TableQuery`.

  The bar goes away with the selection, and the focus with it. An action that
  clears the selection moves the focus, for example to the box in the header:

      phx-click={JS.push("archive") |> JS.focus(to: "#invoices-select-all")}

  ## A detail under a row

  `:detail` adds a button to every row that opens a line under it, for what the
  columns have no room for. The server keeps what is open in the same query:

      <.data_table … on_expand="expand">
        <:detail :let={order}>{order.note}</:detail>
      </.data_table>

      def handle_event("expand", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.expand(&1, params))}

  Only an open detail is rendered. A row of a stream cannot have one.

  ## Groups

  `group_by` puts the rows under a row for each group, with the number of its rows,
  and `subtotal` on a column gives that row a cell, from the rows of the group:

      <.data_table … group_by={:region} on_group="group">
        <:group :let={g}>{region_name(g.key)}</:group>
        <:col :let={s} label="Income" subtotal={&sum_of_income/1}>{s.income}</:col>
      </.data_table>

      def handle_event("group", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.toggle_group(&1, params))}

  With `on_group` a group closes and keeps its row, its count and its sums. The groups
  stand in the order in which they first appear in `rows`; a sort orders the rows
  inside each. A page counts rows, open or not, and a group that goes on has its row on
  the next page again. The box of a group chooses all its rows, also those on another
  page. With `group_sticky` and `scroll_class` its row stays under the heading.

  With `total` the table sees one page, so it can neither count nor add up a group:
  give `group_count`, and a `subtotal` that takes the group's key as a second argument.

  ## Rows under rows

  `children` names the rows under a row, to any depth, in the same columns. `rows` are
  then the top ones, and a page counts those:

      <.data_table … rows={@tasks} children={:tasks} on_branch="branch">

      def handle_event("branch", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.toggle_branch(&1, params))}

  The button in the first heading opens or closes every branch. A sort orders each
  level by itself. A filter looks at the top rows only.

  With `on_select` a row with rows under it chooses them all, and is mixed when only
  some are chosen. The selection holds the rows at the ends, and never a row that only
  stands for others: read a chosen parent from its children.

  ## Pinned rows

  `row_pinned`, a function from a row to `"top"` or `"bottom"`, keeps rows above or
  below the others on every page; with `scroll_class` they stay in view. For a person's
  own choice put a button in `:action` and answer it with `MojaUI.TableQuery.pin/2`.
  The pager counts the others, and says how many are pinned.

  ## What a person chooses to see

  `on_view` adds a "Table view" button at the end of the toolbar: which columns show and
  in what order, the height of the rows, lines and stripes. A column needs a `key` (or a
  `sort_key`), and `always` keeps one that must not go:

      def handle_event("view", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.view(&1, params))}

  What was chosen comes before the attributes of the table. It is in
  `MojaUI.TableQuery.to_params/1`, so a link holds it: answer with `push_patch/2` to
  put it in the address.

  With `resizable` the edge of a heading drags, and takes the arrow keys. `Enter` or a
  double click fits the column to its content. The widths hold over a patch, and with
  `on_view` the server keeps them. The last column takes the space that is left.

  ## Filters

  `on_filter` adds a row of fields under the headings, for each column with a `filter`:
  `"text"`, or a list of options. The table filters the rows it was given; with `total`
  read `query.filters` in your database query. `:filters` is a place above the table
  for filters of another kind.

      def handle_event("filter", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.filter(&1, params))}

  In a bulk action cut the selection to what the person saw, with
  `MojaUI.TableQuery.matching/3` before `MojaUI.TableQuery.keep/2`.

  ## Typing in a cell

  A column with `editable` and a `key` turns its cells into fields: `"text"`,
  `"number"`, `"select"` with `options`, or `"switch"`. A cell shows its content until it
  is pressed. The server checks each value and keeps it as a draft, or refuses it with a
  message; the refused text stays in its field.

      <.data_table … on_edit="edit" on_save="save" on_discard="discard">
        <:col :let={g} label="In stock" key="stock" editable="number">{g.stock}</:col>
      </.data_table>

  `MojaUI.TableQuery.edit/3` answers `on_edit`, and shows how to save. The row given to
  the columns has its drafts in it, so a badge beside the field follows. The rows are
  sorted by what is stored, so a row does not jump while it is typed in. While
  something is not saved the row has a line at its start, and with `on_save` a bar offers
  "Save" and "Discard". "Save" waits until no value is refused.

  To store each value at once, leave out `on_save` and store it in the function you give
  to `edit/3`. A row of a stream cannot be edited: the table draws it only once.

  ## More rows on scroll

  `more="ready"` puts a "Load more" button after the last row, which presses itself when
  it comes into view, in a box with `scroll_class` and in the page. Without JavaScript it
  is still a button. Set `more` to `"loading"` while you wait, `"end"` when there are no
  more and `"error"` when it failed; a screen reader hears each of the three.

      def handle_event("more", _params, socket) do
        rows = next_rows(socket.assigns.last)
        {:noreply, socket |> assign(more: if(rows == [], do: "end", else: "ready")) |> stream(:log, rows)}
      end

  ## Long lists

  `on_window` is for ten thousand rows and more, in a box with `scroll_class`: the page has
  only the rows near the view, and the table asks for others while a person scrolls. The
  query holds which ones, and an empty space above and below them keeps the scrollbar true:

      TableQuery.new(window: 40)

      <.data_table … query={@query} on_window="window" scroll_class="h-96">

      def handle_event("window", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.window(&1, params))}

  With every row in `rows` the table sorts, filters and cuts them. For a list in a
  database give the rows of the window and `total`, with the `offset` and the `page_size`
  of `MojaUI.TableQuery.page_info/2`, as for a page.

  Grey bars stand where rows are not there yet, and nothing moves when they come. A row
  that has the focus and is scrolled away gives it to the box, and takes it back when it
  returns. A screen reader hears the number of each row and of them all.

  Give each row one line, so that they have one height; the table measures it. The
  widths of the columns are those of the first rows: give a `width` to one whose longest
  text comes later. The box in the header chooses the whole list, so answer `on_select`
  with `MojaUI.TableQuery.select/3`. Groups, `children` and `:detail` do not go with a
  window, and a browser draws no more than about 400,000 rows this way.

  ## A file of the rows

  `on_export` adds an "Export" button to the toolbar: Excel or CSV, of all the rows or, while
  some are chosen, of those. `MojaUI.TableExport` makes the file and the browser saves it:

      <.data_table id="orders" … query={@query} on_export="export">

      def handle_event("export", params, socket) do
        %{orders: orders, query: query} = socket.assigns
        columns = [%{key: "number", label: "Order"}, %{key: "total", label: "Total"}]
        rows = MojaUI.TableExport.rows(orders, query, params, columns)
        {:noreply, MojaUI.TableExport.push(socket, params, rows, columns, name: "orders")}
      end

  You name the columns once more, because a cell on the page is a drawing, a badge or
  "12,500 TZS", and the file holds the value: a number that can be added up. The file has the
  rows of every page. With `export_formats` the button offers one kind only.

  ## Another order

  `on_order` adds a grip to every row. A person drags it, or presses `Space` and uses the
  arrow keys, and letting go sends the event once:

      def handle_event("order", params, socket),
        do: {:noreply, update(socket, :tasks, &MojaUI.TableQuery.reorder(&1, params))}

  Give the rows in that order. The row stays where the person left it until the server
  answers, and slides back if the answer still has the old order, so a move is refused by
  doing nothing. `MojaUI.TableQuery.reorder/3` says what is sent.

  A row moves among the rows beside it: under the same parent with `children`, in the same
  group with `group_by`, on the same page. While a column is sorted the rows have no order
  of their own, and the grips are gone; `TableQuery.new(unsort: true)` lets a third press on
  a heading take the sort off.

  `columns_movable` adds a grip to every heading. It sends `on_view`, as the "Table view"
  button does, so both have one order and one answer. A `pinned` column stays first.

  ## Looks

  `variant="frame"` sets the rows on a raised panel in a muted tray, with the
  `:toolbar` above and the pager below. `size="sm"` makes the rows lower, `striped`
  shades every second one, and `lines` draws them between the `cells` too, or
  not at all (`none`).

  With `scroll_class="max-h-96"` the rows scroll under a heading that stays. A
  column with `pinned` stays in view while the others scroll sideways. `foot` on a
  column is its cell in a last row, for a total; work it out from every row
  and not only from the page.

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
  | `Tab` | Moves between the sort buttons, the checkboxes, the detail buttons, the link or button of the title cell, the controls in the cells and the pager. In a cell that is being typed in, keeps the value and opens the next one |
  | `Enter` | On the link or button of the title cell, opens the row |
  | `Enter`, `Space` | On a sort button, sorts by the column, then changes the direction |
  | `Enter`, `Space` | On a detail button, opens or closes the line under the row |
  | `Space` | On a checkbox, selects the row or every row of the page |
  | `Enter`, `Space` | On the button of a group or of a row with rows under it, opens or closes them |
  | `Enter`, `F2` | On a cell that can be changed, opens it for typing |
  | `Enter` | While typing in a cell, keeps the value and closes it |
  | `Escape` | While typing in a cell, gives the change up; in "Table view" and "Export", closes it |
  | `ArrowLeft`, `ArrowRight` | On the edge of a heading, make the column narrower or wider; with `Shift` in larger steps |
  | `Home` | On the edge of a heading, makes the column as narrow as it goes |
  | `Space`, `Enter` | On a grip, picks the row or the column up; again, puts it down |
  | `ArrowUp`, `ArrowDown` | Moves the held row up or down |
  | `ArrowLeft`, `ArrowRight` | Moves the held column sideways |
  | `Home`, `End` | Moves what is held to the first or the last place |
  | `Escape`, `Tab` | Puts what is held back where it was |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.ListState
  import MojaUI.Components.NativeSelect, only: [native_select: 1]

  import MojaUI.Components.Pagination,
    only: [pagination: 1, pagination_content: 1, pagination_item: 1]

  import MojaUI.Components.Switch, only: [switch: 1]
  import MojaUI.Components.Table

  alias MojaUI.TableQuery

  @moja_ui_name "data_table"

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The accessible name of the table."

  attr :rows, :any,
    required: true,
    doc: "A list of every row, or of one page of them with `total`; or a stream."

  attr :query, :any,
    default: nil,
    doc:
      "The sort, the page and the selection, from `MojaUI.TableQuery.new/1`. " <>
        "Without it the table is plain."

  attr :total, :integer,
    default: nil,
    doc:
      "How many rows there are, when `rows` is only one page, already sorted. " <>
        "The selection then needs `MojaUI.TableQuery.keep/2`."

  attr :row_key, :any,
    default: nil,
    doc: "A function from a row to its unique key. Defaults to the row's `id`."

  attr :row_id, :any,
    default: nil,
    doc: "A function from a row to its DOM id. Defaults to an id made from its key."

  attr :row_attrs, :any,
    default: nil,
    doc: "A function from a row to a map of attributes for its `<tr>`. A `class` is merged."

  attr :row_click, :any,
    default: nil,
    doc:
      "A function from a row to a `%JS{}`. The title cell holds a button that runs it, " <>
        "and a click on the other cells runs it too. `nil` for a row that does not open."

  attr :row_link, :any,
    default: nil,
    doc:
      "A function from a row to a path. The title cell holds a link that navigates to it, " <>
        "and a click on the other cells goes there too. `nil` for a row that does not open."

  attr :patch, :any,
    default: nil,
    doc: "A function from a query to a path. The headers and the pager become links to it."

  attr :on_sort, :any, default: nil, doc: "Event name or `%JS{}`. Sends `key`."
  attr :on_page, :any, default: nil, doc: "Event name or `%JS{}`. Sends `page`."

  attr :on_select, :any,
    default: nil,
    doc: "Event name or `%JS{}`. Sends `id`, `ids` or `none`. Adds the checkboxes."

  attr :on_expand, :any,
    default: nil,
    doc: "Event name or `%JS{}` of the button that opens the `:detail` of a row. Sends `id`."

  attr :group_by, :any,
    default: nil,
    doc:
      "A key or a function from a row to its group. The rows stand under a row for each group, " <>
        "in the order in which the groups first appear in `rows`."

  attr :on_group, :any,
    default: nil,
    doc:
      "Event name or `%JS{}` of the button that opens and closes a group. Sends `group` or `all`."

  attr :group_count, :any,
    default: nil,
    doc:
      "A function from a group's key to its number of rows, for a table with `total`. " <>
        "Otherwise the table counts them."

  attr :group_sticky, :boolean,
    default: false,
    doc: "With `scroll_class`, the row of a group stays in view while its rows scroll."

  attr :children, :any,
    default: nil,
    doc: "A key or a function from a row to the rows under it. `rows` are then the top ones."

  attr :on_branch, :any,
    default: nil,
    doc:
      "Event name or `%JS{}` of the button that opens and closes the rows under a row. " <>
        "Sends `id` or `all`. Without it they always show."

  attr :guides, :boolean, default: true, doc: "Draws a line down each open branch of `children`."

  attr :row_pinned, :any,
    default: nil,
    doc:
      "A function from a row to `\"top\"`, `\"bottom\"` or `nil`. A pinned row is on every page, " <>
        "above or below the others. Defaults to the pins of `query`."

  attr :on_view, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`. Adds a \"Table view\" button: which columns show, their order, the " <>
        "height of the rows, stripes and lines. Answer it with `MojaUI.TableQuery.view/2`."

  attr :on_export, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`. Adds an \"Export\" button. Sends `table`, `format` (`\"xlsx\"` or " <>
        "`\"csv\"`) and `rows` (`\"all\"` or `\"selected\"`). Answer it with `MojaUI.TableExport`."

  attr :export_formats, :list,
    default: ["xlsx", "csv"],
    doc: "The kinds of file that \"Export\" offers, in their order."

  attr :on_filter, :any,
    default: nil,
    doc: "Event name or `%JS{}` for the row of fields under the headings. Sends `filter`."

  attr :on_edit, :any,
    default: nil,
    doc:
      "Event name or `%JS{}` for the `editable` columns. Sends `id`, `column`, `value` and `was`."

  attr :on_save, :any,
    default: nil,
    doc: "Event name or `%JS{}` of \"Save\" in the bar that shows while a value is not saved."

  attr :on_discard, :any, default: nil, doc: "Event name or `%JS{}` of \"Discard\" in that bar."

  attr :resizable, :boolean,
    default: false,
    doc:
      "The width of a column changes by dragging the edge of its heading, or with the arrow keys. " <>
        "With `on_view` the server gets the widths too."

  attr :on_window, :any,
    default: nil,
    doc:
      "Event name or `%JS{}` for a long list: only the rows near the view are in the page. Sends " <>
        "`first` and `count`. Needs `scroll_class` and a `query` with a `:window`."

  attr :on_order, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`. Adds a grip to every row, to put it in another place. Sends `item`, " <>
        "`index`, `parent`, `before` and `after`. Answer it with `MojaUI.TableQuery.reorder/3`."

  attr :columns_movable, :boolean,
    default: false,
    doc: "Adds a grip to every heading, to put the column in another place. Needs `on_view`."

  attr :more, :string,
    default: nil,
    values: [nil, "ready", "loading", "end", "error"],
    doc:
      "The row after the last one: `ready` asks for more when it comes into view, " <>
        "`loading`, `end` when there are no more, `error` with a button to try again."

  attr :on_more, :any, default: nil, doc: "Event name or `%JS{}` that brings more rows."

  attr :variant, :string,
    default: "default",
    values: ~w(default frame),
    doc: "`frame`: the rows on a raised panel in a muted tray."

  attr :size, :string, default: "default", values: ~w(default sm), doc: "`sm`: lower rows."
  attr :striped, :boolean, default: false, doc: "Shades every second row."

  attr :lines, :string,
    default: "rows",
    values: ~w(rows cells none),
    doc: "The lines between rows, between rows and columns, or none."

  attr :scroll_class, :any,
    default: nil,
    doc: "A height, such as `max-h-96`: the rows scroll in it under a heading that stays."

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
    attr :foot, :any, doc: "The column's cell in a last row, such as a total."

    attr :pinned, :boolean,
      doc: "Stays at the start while the others scroll sideways. For one column."

    attr :key, :string,
      doc: "Names the column for `on_view`, `on_filter` and `on_edit`. Defaults to `sort_key`."

    attr :always, :boolean, doc: "The \"Table view\" button cannot hide the column."

    attr :subtotal, :any,
      doc:
        "A function from the rows of a group to the column's cell in the row of the group. " <>
          "With two arguments it gets the group's key too."

    attr :filter, :any,
      doc: "`\"text\"`, or a list of options as `native_select` takes: a field under the heading."

    attr :editable, :any,
      doc:
        "`\"text\"`, `\"number\"`, `\"select\"` or `\"switch\"`; or a function from a row to one " <>
          "of them or `nil`. Needs `on_edit` and a `key`."

    attr :options, :list, doc: "The choices of an `editable` select."
    attr :width, :integer, doc: "The width to start with, in px, from 640 px up."
    attr :class, :any, doc: "Merged on the cells of the column."
  end

  slot :group,
    doc:
      "The heading of a group. `:let` gives `%{key:, count:, rows:}`. Defaults to the key as text."

  slot :filters, doc: "A place between the toolbar and the table for filters of your own."

  slot :toolbar, doc: "What stands above the table: a title, a search, a button."
  slot :detail, doc: "The line that opens under a row. `:let` gives the row. Needs `on_expand`."

  slot :action, doc: "The controls of a row, in a last column. `:let` gives the row."
  slot :bulk, doc: "The actions on the selected rows. `:let` gives their keys."

  slot :empty, doc: "What to show with no rows. Its content is the action under the text." do
    attr :title, :string
    attr :description, :string
    attr :icon, :string
  end

  def data_table(assigns) do
    stream? = match?(%Phoenix.LiveView.LiveStream{}, assigns.rows)
    check!(assigns, stream?)
    same_rows = same_rows?(assigns)

    %{query: query, rows: rows} = assigns
    row_key = assigns.row_key || (&default_key/1)
    all_cols = with_keys(assigns.col)
    cols = arrange(all_cols, query)
    assigns = assign(assigns, col: cols, all_cols: view_columns(all_cols, query))
    assigns = look(assigns, query)

    # Every row, as filtered here; or the page that was given.
    all? = not stream? and query != nil and assigns.total == nil
    rows = if all?, do: TableQuery.matching(query, rows, fields(all_cols)), else: rows

    {pinned, rows} =
      if stream?, do: {%{}, rows}, else: split_pinned(rows, assigns.row_pinned, query, row_key)

    value = query && sort_value(all_cols, query.sort_by)

    {entries, info} =
      cond do
        stream? or query == nil ->
          {rows, query && TableQuery.page_info(query, assigns.total || 0)}

        assigns.total ->
          {rows, TableQuery.page_info(query, assigns.total)}

        assigns.group_by ->
          sorted = TableQuery.order(query, rows, value)
          order = rows |> Enum.map(group_reader(assigns.group_by)) |> Enum.uniq()
          by_group = Enum.group_by(sorted, group_reader(assigns.group_by))
          TableQuery.page(%{query | sort_by: nil}, Enum.flat_map(order, &by_group[&1]))

        true ->
          TableQuery.page(query, rows, value)
      end

    state =
      cond do
        assigns.loading -> :loading
        assigns.error -> :error
        stream? -> :rows
        entries == [] and pinned == %{} -> :empty
        true -> :rows
      end

    children = children_reader(assigns.children, if(all?, do: query), value)
    build = %{id: assigns.id, row_id: assigns.row_id, row_key: row_key, children: children}

    stream_rows = if stream?, do: entries, else: []
    entries = if stream?, do: [], else: for(row <- entries, do: entry(build, row))

    pinned =
      for {place, rows} <- pinned, into: %{} do
        rows = if all?, do: TableQuery.order(query, rows, value), else: rows
        {place, for(row <- rows, do: %{entry(build, row) | pinned: place})}
      end

    # Only the rows the table was given count: a key of a row that is gone or
    # filtered out is not selected. A page of a database list cannot tell.
    query =
      cond do
        query == nil ->
          nil

        assigns.total || stream? ->
          %{query | page: info.page}

        true ->
          given = given(assigns, build, query, rows)
          fixed = for {_place, list} <- pinned, one <- list, key <- one.leaves, do: key
          TableQuery.keep(%{query | page: info.page}, given ++ fixed)
      end

    windowed = assigns.on_window != nil
    ordered = assigns.on_order != nil
    pinned_count = pinned |> Map.values() |> Enum.map(&length/1) |> Enum.sum()
    shown = Map.get(pinned, "top", []) ++ entries ++ Map.get(pinned, "bottom", [])
    keys = Enum.flat_map(shown, & &1.leaves)
    selectable = assigns.on_select != nil
    expandable = assigns.detail != []
    grouped = assigns.group_by != nil and not stream?
    unsaved = if query, do: unsaved(query), else: MapSet.new()
    parents = if assigns.children, do: Enum.flat_map(entries, &parents/1), else: []

    assigns =
      assigns
      |> assign(:query, query)
      |> assign(:info, info)
      |> assign(:state, state)
      |> assign(:stream, stream?)
      |> assign(:stream_rows, stream_rows)
      |> assign(:keys, keys)
      |> assign(:chosen, chosen(windowed, query, keys, info, pinned_count))
      |> assign(:windowed, windowed)
      |> assign(:ordered, ordered)
      |> assign(:lead, Enum.count([ordered, selectable, expandable], & &1))
      |> assign(:fixed, assigns.resizable or windowed)
      |> assign(:selectable, selectable)
      |> assign(:expandable, expandable)
      |> assign(:footed, Enum.any?(assigns.col, & &1[:foot]))
      |> assign(:selected, if(query, do: TableQuery.selected(query), else: []))
      |> assign(
        :paged,
        query != nil and query.window == nil and query.page_size != nil and info.total > 0
      )
      |> assign(:cols, with_roles(assigns.col, query != nil))
      |> assign(:unsaved, MapSet.size(unsaved))
      |> assign(:pinned_count, pinned_count)
      |> assign(:refused, if(query, do: map_size(query.refused), else: 0))
      |> assign(:open_all, open_all(assigns, query, entries, parents))
      |> assign(:hook, hook(assigns))
      # what the header still shows above the cards
      |> assign(
        :card_tools,
        selectable or assigns.on_filter != nil or
          (assigns.on_branch != nil and parents != []) or
          (assigns.on_group != nil and grouped) or
          (query != nil and Enum.any?(assigns.col, & &1[:sort_key]))
      )
      |> assign(
        :colspan,
        length(assigns.col) + Enum.count([ordered, selectable, expandable], & &1) +
          if(assigns.action != [], do: 1, else: 0)
      )
      |> then(&assign(&1, :ctx, context(&1)))
      |> put_row_ctx(same_rows)

    entries =
      for entry <- entries, one <- flatten(entry, query, assigns.on_branch), do: mark(one, query)

    {pinned, entries} = number(windowed, pinned, entries, info, assigns.on_filter)

    # `nil` is the plain table: one body for every row.
    sections =
      if grouped or pinned != %{},
        do: sections(assigns, if(all?, do: rows), entries, pinned, query, build)

    assigns =
      assigns
      |> assign(:entries, entries)
      |> assign(:sections, sections)
      |> assign(:list, list_attrs(assigns, query, info, length(entries)))

    # The roles are written out because the card layout changes `display`, and a
    # browser then drops the roles a table has by itself.
    ~H"""
    <div
      id={@id}
      data-slot="data-table"
      data-variant={@variant}
      class={
        cn([
          "flex w-full min-w-0 flex-col gap-4",
          @variant == "frame" && "sm:gap-1 sm:rounded-xl sm:border sm:bg-muted/50 sm:p-1",
          @class
        ])
      }
      {@hook}
      {@rest}
    >
      <p :if={@selectable} id={"#{@id}-status"} role="status" class="sr-only">
        {if @selected != [], do: selected_text(@selected)}
      </p>
      <p :if={@hook != []} id={"#{@id}-live"} role="status" phx-update="ignore" class="sr-only"></p>
      <p
        :if={@on_export}
        id={"#{@id}-export-status"}
        role="status"
        phx-update="ignore"
        data-text={dgettext("moja_ui", "{name} is saved. Rows: {rows}.")}
        class="sr-only"
      >
      </p>
      <p :if={@more} id={"#{@id}-more-status"} role="status" class="sr-only">
        {more_text(@more)}
      </p>
      <.move_parts :if={@ordered or @columns_movable} id={"#{@id}-move"} />
      <form
        :if={@on_filter}
        id={"#{@id}-filter"}
        phx-change={@on_filter}
        phx-submit={@on_filter}
        phx-target={@target}
        class="hidden"
      >
      </form>
      <div
        :if={(@toolbar != [] or @on_view) || @on_export}
        data-slot="data-table-toolbar"
        class={["flex flex-wrap items-center gap-2 max-sm:relative", bar(@variant)]}
      >
        {render_slot(@toolbar)}
        <.export_menu
          :if={@on_export}
          id={"#{@id}-export"}
          table={@id}
          formats={@export_formats}
          total={@info && !@stream && @info.total + @pinned_count}
          selected={length(@selected)}
          on_export={@on_export}
          target={@target}
          class="ms-auto"
        />
        <.view_menu
          :if={@on_view}
          id={"#{@id}-view"}
          columns={@all_cols}
          size={@size}
          striped={@striped}
          lines={@lines}
          on_view={@on_view}
          target={@target}
          class={!@on_export && "ms-auto"}
        />
      </div>
      <div :if={@filters != []} data-slot="data-table-filters" class={bar(@variant)}>
        {render_slot(@filters)}
      </div>
      <div
        id={@windowed && "#{@id}-box"}
        style={@windowed && "--row-h:#{if @size == "sm", do: 32, else: 40}px"}
        phx-mounted={@windowed && JS.ignore_attributes("style")}
        class={
          [
            "overflow-hidden border",
            if(@variant == "frame", do: "rounded-lg bg-card shadow-xs", else: "rounded-md"),
            @state == :rows && "max-sm:overflow-visible max-sm:rounded-none max-sm:border-0",
            # the cards of a phone are the panels there
            (@state == :rows and @variant == "frame") && "max-sm:bg-transparent max-sm:shadow-none"
          ]
        }
      >
        <.table
          id={"#{@id}-table"}
          role="table"
          aria-label={@label}
          aria-rowcount={@windowed && @info.total + @pinned_count + head_rows(@on_filter)}
          label={@windowed && @label}
          aria-busy={@loading && "true"}
          class={
            cn([
              "max-sm:block",
              @fixed && "sm:data-fixed:w-(--table-w) sm:data-fixed:table-fixed"
            ])
          }
          container_class={
            @scroll_class &&
              [
                @scroll_class,
                "overflow-y-auto",
                # a window needs its box on a phone too; what is above the rows stays there
                if(@windowed,
                  do: "[overflow-anchor:none] focus-visible:-outline-offset-2",
                  else: "max-sm:max-h-none"
                )
              ]
          }
        >
          <.table_header
            role="rowgroup"
            class={
              cn([
                "max-sm:block max-sm:[&_tr]:border-0",
                ((@state != :rows and not (@state == :empty and @on_filter != nil)) or
                   not @card_tools) && "max-sm:hidden"
              ])
            }
          >
            <.table_row
              role="row"
              aria-rowindex={@windowed && "1"}
              class="hover:bg-transparent max-sm:flex max-sm:flex-wrap max-sm:items-center max-sm:gap-2 max-sm:border-0 max-sm:pb-3"
            >
              <.table_head
                :if={@ordered}
                role="columnheader"
                scope="col"
                data-col={@fixed && "_move"}
                class={cn([head(@ctx), "w-10 pe-0 max-sm:hidden"])}
              >
                <span class="sr-only">{dgettext("moja_ui", "Move")}</span>
              </.table_head>
              <.table_head
                :if={@selectable}
                role="columnheader"
                scope="col"
                data-col={@fixed && "_select"}
                class={
                  cn([
                    head(@ctx),
                    "w-10 ps-4 max-sm:flex max-sm:h-8 max-sm:w-full max-sm:items-center max-sm:gap-3"
                  ])
                }
              >
                <span class="flex items-center">
                  <.checkbox
                    id={"#{@id}-select-all"}
                    checked={@chosen == :all}
                    indeterminate={@chosen == :some}
                    disabled={@state != :rows}
                    hidden_input={false}
                    aria-label={select_all_text(@windowed)}
                    phx-click={@on_select}
                    phx-target={@target}
                    phx-value-ids={!@windowed && Phoenix.json_library().encode!(@keys)}
                    phx-value-all={@windowed && "true"}
                  />
                </span>
                <span aria-hidden="true" class="font-normal sm:hidden">
                  {select_all_text(@windowed)}
                </span>
              </.table_head>
              <.table_head
                :if={@expandable}
                role="columnheader"
                scope="col"
                data-col={@fixed && "_detail"}
                class={cn([head(@ctx), "w-10 max-sm:hidden"])}
              >
                <span class="sr-only">{dgettext("moja_ui", "Details")}</span>
              </.table_head>
              <.table_head
                :for={col <- @cols}
                id={(@on_edit || @on_filter) && "#{@id}-col-#{col.dom}"}
                role="columnheader"
                scope="col"
                data-col={@fixed && col.key}
                data-move-key={
                  @columns_movable && !col[:pinned] && TableQuery.columns_text([{col.key, true}])
                }
                style={width_style(@query, col)}
                aria-sort={col.sortable && aria_sort(@query, col.sort_key)}
                class={
                  cn([
                    "sm:first:ps-4 sm:last:pe-4",
                    head(@ctx),
                    col[:pinned] && ["sm:sticky sm:start-0 sm:z-20", surface(@variant)],
                    align(col[:align]),
                    width_style(@query, col) && "sm:w-(--w)",
                    @resizable && !@ctx.sticky && !col[:pinned] && "sm:relative",
                    if(col.sortable or (col.role == :title and @open_all != nil),
                      do: "max-sm:h-auto max-sm:p-0",
                      else: "max-sm:hidden"
                    )
                  ])
                }
              >
                <.button
                  :if={col.role == :title and @open_all != nil}
                  id={"#{@id}-open-all"}
                  variant="ghost"
                  size="icon-sm"
                  class={[
                    "align-middle",
                    @on_branch && "-ms-1 me-1 size-6 max-sm:size-8",
                    !@on_branch && "-ms-2.5 me-1"
                  ]}
                  label={
                    if @open_all,
                      do: dgettext("moja_ui", "Open all"),
                      else: dgettext("moja_ui", "Close all")
                  }
                  phx-click={@on_branch || @on_group}
                  phx-target={@target}
                  phx-value-all={if @open_all, do: "open", else: "closed"}
                >
                  <.icon name="chevrons-up-down" />
                </.button>
                <.grip
                  :if={@columns_movable and !col[:pinned] and col[:align] in ~w(end center)}
                  id={"#{@id}-grip-#{col.dom}"}
                  kind="column"
                  help={"#{@id}-move-help"}
                  aria-label={dgettext("moja_ui", "Move %{label}", label: col.label)}
                  class={["align-middle max-sm:hidden", col.sortable && "sm:me-1"]}
                />
                <.sort_button
                  :if={col.sortable}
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
                <span
                  :if={!col.sortable}
                  class={[
                    @open_all != nil && col.role == :title && "max-sm:hidden",
                    @columns_movable && "align-middle"
                  ]}
                >{col.label}</span>
                <.grip
                  :if={@columns_movable and !col[:pinned] and col[:align] not in ~w(end center)}
                  id={"#{@id}-grip-#{col.dom}"}
                  kind="column"
                  help={"#{@id}-move-help"}
                  aria-label={dgettext("moja_ui", "Move %{label}", label: col.label)}
                  class="align-middle max-sm:hidden"
                />
                <span
                  :if={@resizable and not col.last}
                  id={"#{@id}-width-#{col.dom}"}
                  role="separator"
                  tabindex="0"
                  aria-orientation="vertical"
                  aria-label={dgettext("moja_ui", "Width of %{column}", column: col.label)}
                  aria-valuemin="40"
                  aria-valuemax="2000"
                  aria-valuenow={width(@query, col) || 40}
                  data-resize={col.key}
                  class="absolute inset-y-0 end-0 z-1 w-2 cursor-col-resize touch-none select-none before:absolute before:inset-y-2 before:end-0 before:w-px before:bg-border hover:before:w-0.5 hover:before:bg-ring data-dragging:before:w-0.5 data-dragging:before:bg-ring max-sm:hidden"
                ></span>
              </.table_head>
              <.table_head
                :if={@action != []}
                role="columnheader"
                scope="col"
                data-col={@fixed && "_action"}
                class={cn([head(@ctx), "w-0 pe-4 max-sm:hidden"])}
              >
                <span class="sr-only">{dgettext("moja_ui", "Actions")}</span>
              </.table_head>
            </.table_row>
            <.filter_row
              :if={@on_filter}
              id={@id}
              ctx={@ctx}
              cols={@cols}
              lead={@lead}
            />
          </.table_header>

          <.table_body
            :if={@state in [:loading, :error, :empty]}
            role="rowgroup"
            class="max-sm:block"
          >
            <.table_row role="row" class="hover:bg-transparent max-sm:block">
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
          </.table_body>
          <.space
            :if={@windowed and @state == :rows and @sections == nil}
            place="before"
            rows={@info.offset}
            colspan={@colspan}
          />
          <%!-- The stream's own body stays in the page, hidden, while a state shows. --%>
          <.table_body
            :if={@stream or (@state == :rows and @sections == nil)}
            id={(@stream && "#{@id}-body") || (@list != %{} && "#{@id}-rows")}
            role="rowgroup"
            phx-update={@stream && "stream"}
            class={
              cn([
                "max-sm:block max-sm:space-y-3",
                @striped &&
                  "sm:[&>tr:nth-child(even_of_:not([data-detail],[data-empty])):not(:hover,[data-state=selected])]:bg-muted/50",
                # the hidden empty row comes last, so the row before it is the last one seen
                @stream && "sm:[&>tr:has(+[data-empty]:last-child)]:border-0",
                @windowed && @info.last < @info.total && "sm:[&_tr:last-child]:border-b",
                @state != :rows && "hidden"
              ])
            }
            {@list}
          >
            <.table_row
              :if={@stream}
              id={"#{@id}-empty"}
              role="row"
              data-empty
              class="hidden hover:bg-transparent only:table-row max-sm:rounded-md max-sm:only:block max-sm:[[data-slot=table-body]_&:last-child]:border"
            >
              <.table_cell
                role="cell"
                colspan={@colspan}
                class="p-0 whitespace-normal max-sm:block"
              >
                <.empty_state empty={@empty} />
              </.table_cell>
            </.table_row>
            <.data_row :for={entry <- @entries} :key={entry.id} ctx={@row_ctx} entry={entry} />
            <.data_row
              :for={{id, row} <- @stream_rows}
              ctx={@ctx}
              id={id}
              entry={stream_entry(id, row)}
            />
          </.table_body>
          <.space
            :if={@windowed and @state == :rows and @sections == nil}
            place="after"
            rows={@info.total - @info.offset - length(@entries)}
            colspan={@colspan}
          />
          <.section
            :for={section <- (@state == :rows && @sections) || []}
            :key={section.id}
            section={section}
            ctx={@ctx}
            list={@list}
            above={@windowed && @info.offset}
            below={@windowed && @info.total - @info.offset - length(@entries)}
          />
          <.table_body
            :if={@more && @state == :rows}
            role="rowgroup"
            class="border-t max-sm:mt-3 max-sm:block max-sm:border-0"
          >
            <.table_row role="row" class="hover:bg-transparent max-sm:block">
              <.table_cell
                role="cell"
                colspan={@colspan}
                class="h-12 text-center text-muted-foreground max-sm:flex max-sm:items-center max-sm:justify-center"
              >
                <span :if={@more == "loading"} class="inline-flex items-center gap-2">
                  <.icon name="loader-circle" class="animate-spin motion-reduce:animate-none" />
                  {more_text(@more)}
                </span>
                <span :if={@more == "end"}>{more_text(@more)}</span>
                <span :if={@more == "error"} class="me-2">{more_text(@more)}</span>
                <.button
                  :if={@more in ~w(ready error)}
                  id={"#{@id}-more"}
                  variant="ghost"
                  size="sm"
                  data-more={@more}
                  phx-click={@on_more}
                  phx-target={@target}
                >
                  {if @more == "ready",
                    do: dgettext("moja_ui", "Load more"),
                    else: dgettext("moja_ui", "Try again")}
                </.button>
              </.table_cell>
            </.table_row>
          </.table_body>
          <.table_footer
            :if={@state == :rows and @footed}
            role="rowgroup"
            class="max-sm:mt-3 max-sm:block max-sm:rounded-xl max-sm:border"
          >
            <.table_row
              role="row"
              class="hover:bg-transparent max-sm:flex max-sm:flex-col max-sm:gap-2 max-sm:p-4"
            >
              <.table_cell
                :for={_ <- 1..@lead//1}
                role="cell"
                class={[cell(@ctx), "max-sm:hidden"]}
              >
                {""}
              </.table_cell>
              <.table_cell
                :for={col <- @cols}
                role="cell"
                class={
                  cn([
                    "sm:first:ps-4 sm:last:pe-4",
                    cell(@ctx),
                    col[:pinned] && ["sm:sticky sm:start-0 sm:z-10", surface(@variant)],
                    align(col[:align]),
                    col[:align] == "end" && "tabular-nums",
                    "max-sm:flex max-sm:justify-between max-sm:gap-4 max-sm:p-0 max-sm:text-start",
                    !col[:foot] && "max-sm:hidden"
                  ])
                }
              >
                <span
                  :if={col[:foot] && col.role != :title}
                  class="font-normal text-muted-foreground sm:hidden"
                >
                  {col.label}
                </span>
                <span :if={col[:foot]}>{col[:foot]}</span>
              </.table_cell>
              <.table_cell :if={@action != []} role="cell" class={[cell(@ctx), "max-sm:hidden"]}>
                {""}
              </.table_cell>
            </.table_row>
          </.table_footer>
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
        :if={@on_save != nil and @unsaved > 0}
        id={"#{@id}-unsaved"}
        role="region"
        aria-label={dgettext("moja_ui", "Changes that are not saved")}
        data-slot="data-table-unsaved"
        class={
          cn([
            "sticky bottom-4 z-10 flex flex-wrap items-center gap-2 rounded-md border bg-background p-2 ps-4 text-sm shadow-md",
            @selected != [] && "bottom-20"
          ])
        }
      >
        <p role="status" class="me-auto tabular-nums max-sm:basis-full max-sm:py-1">
          <span class="font-medium">{unsaved_text(@unsaved)}</span>
          <span :if={@refused > 0} class="text-destructive">{refused_text(@refused)}</span>
        </p>
        <.button
          :if={@on_discard}
          id={"#{@id}-discard"}
          variant="outline"
          size="sm"
          class="max-sm:flex-1"
          phx-click={@on_discard}
          phx-target={@target}
        >
          {dgettext("moja_ui", "Discard")}
        </.button>
        <.button
          id={"#{@id}-save"}
          size="sm"
          class="max-sm:flex-1"
          aria-disabled={@refused > 0 && "true"}
          phx-click={@refused == 0 && @on_save}
          phx-target={@target}
        >
          {dgettext("moja_ui", "Save")}
        </.button>
      </div>

      <p
        :if={@windowed and @state == :rows}
        id={"#{@id}-seen"}
        phx-update="ignore"
        data-text={
          dgettext("moja_ui", "Showing %{first}–%{last} of %{total}",
            first: "{first}",
            last: "{last}",
            total: "{total}"
          )
        }
        class={["text-sm text-muted-foreground tabular-nums", bar(@variant)]}
      >
        {dgettext("moja_ui", "Showing %{first}–%{last} of %{total}",
          first: @info.first,
          last: @info.last,
          total: @info.total
        )}
      </p>

      <div
        :if={@state == :rows and @paged}
        data-slot="data-table-pager"
        class={["flex flex-wrap items-center justify-between gap-x-4 gap-y-2", bar(@variant)]}
      >
        <p id={"#{@id}-range"} role="status" class="text-sm text-muted-foreground tabular-nums">
          {dgettext("moja_ui", "Showing %{first}–%{last} of %{total}",
            first: @info.first,
            last: @info.last,
            total: @info.total
          )}
          <span :if={@pinned_count > 0}>
            · {dngettext("moja_ui", "1 pinned", "%{count} pinned", @pinned_count,
              count: @pinned_count
            )}
          </span>
        </p>
        <.pagination
          label={dgettext("moja_ui", "Pages of %{label}", label: @label)}
          class="mx-0 w-auto"
        >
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
    <script :type={Phoenix.LiveView.ColocatedHook} name=".DataTable">
      // What the server cannot do in time: open a cell for typing, drag the edge of a
      // column, a row or a whole column, close the "Table view" panel, and ask for the rows
      // that come into view. The server owns every value and every order; nothing here
      // outlives an answer of it.
      const STEP = 10;
      const MIN = 40;
      const MAX = 2000;
      const clamp = (n) => Math.round(Math.min(Math.max(n, MIN), MAX));
      const between = (n, lo, hi) => Math.max(lo, Math.min(n, hi));
      const SLOP = 5; // how far a pointer goes before it is a drag
      const EDGE = 48; // how near an edge scrolls
      const MOST = 300; // rows asked for at once
      const STYLES = ["translate", "transition", "opacity", "outline", "outline-offset", "background-color"];

      export default {
        mounted() {
          this.sent = new Map();
          this.widths = new Map();
          this.acks = new Set();
          this.readWidths();
          const on = (type, handler, target = this.el) => {
            target.addEventListener(type, handler);
            this.off.push(() => target.removeEventListener(type, handler));
          };
          this.off = [];
          on("click", (e) => {
            // Safari gives a pressed button no focus. The view needs it: Escape closes the
            // view only from inside, and a column that moved is said from its button.
            const view = this.menus().find((menu) => menu.contains(e.target));
            if (view && !view.contains(document.activeElement)) {
              const pressed = e.target.closest("button, input, summary");
              (pressed || view.querySelector("summary")).focus({ preventScroll: true });
            }
            if (view && e.target.closest("[data-export]")) this.shut(view);
            const button = e.target.closest("[data-edit-open]");
            if (button && this.mine(button)) this.open(button.closest("[data-edit-cell]"));
          });
          on("dblclick", (e) => {
            const handle = e.target.closest("[data-resize]");
            if (handle && this.mine(handle)) this.fit(handle);
          });
          on("keydown", (e) => this.onKeydown(e));
          on("focusout", (e) => {
            const cell = this.cellOf(e.target);
            // A window that loses the focus gives it back: the text stays open.
            if (!cell || !document.hasFocus()) return;
            this.commit(cell);
            delete cell.dataset.editing;
          });
          on("change", (e) => {
            if (e.target.tagName !== "SELECT") return;
            const cell = this.cellOf(e.target);
            if (cell) this.commit(cell);
          });
          on("pointerdown", (e) => this.onPointerdown(e));
          on("pointermove", (e) => this.onPointermove(e));
          on("pointerup", (e) => this.endDrag(e, true));
          on("pointercancel", (e) => this.endDrag(e, false));
          on("pointerdown", (e) => {
            for (const menu of this.menus()) if (!menu.contains(e.target)) menu.open = false;
          }, document);

          on("pointerdown", (e) => this.press(e));
          on("pointermove", (e) => this.follow(e), window);
          on("pointerup", (e) => this.release(e), window);
          on("pointercancel", (e) => {
            this.pressed = null;
            if (this.held() && e.pointerId === this.move.pointer) this.cancel();
          }, window);
          on("focusout", () => this.letGo());
          on("keyup", (e) => {
            // Firefox clicks a button when Space comes up.
            if (e.key === " " && this.grip(e)) e.preventDefault();
          });
          on("click", (e) => {
            // Assistive technology may send a plain click in place of a key.
            const grip = e.detail === 0 && this.grip(e);
            if (grip) this.toggleMove(grip);
          });
          on("contextmenu", (e) => (this.pressed || this.held()) && e.preventDefault());
          this.escape = (e) => this.onEscape(e);
          window.addEventListener("keydown", this.escape, { capture: true });
          this.off.push(() => window.removeEventListener("keydown", this.escape, { capture: true }));

          this.observer = new IntersectionObserver((seen) => {
            if (seen.some((one) => one.isIntersecting)) this.askMore();
          });
          this.watch();
          this.paint();
          this.openWindow();
          this.handleEvent("moja:table-export", (file) => this.save(file));
        },

        beforeUpdate() {
          const active = document.activeElement;
          this.inBar = !!active?.closest?.(`[id="${this.el.id}-unsaved"]`);
          this.moved = active?.dataset?.place && this.el.contains(active) ? active : null;
          this.place = this.moved?.dataset.place;
          this.typing = this.cellOf(active)?.id;
          const row = this.body() && active?.closest?.("tr[data-key]");
          if (row && this.mine(row) && active.id) this.kept = active.id;
          this.before = this.move && this.places();
        },

        updated() {
          // First of all: a read of the page would let what is held be seen in its old place.
          if (this.move?.waiting) this.answered(this.before);
          else if (this.move) this.regain();
          this.readWidths();
          this.paint();
          this.watch();
          this.moveWindow();
          // A button that changed its place lost the focus on the way.
          if (this.moved?.isConnected && document.activeElement === document.body) {
            this.moved.focus();
          }
          const active = document.activeElement;
          const nowhere = !active || active === document.body;
          // A refused value that is right now: its field is gone, so the focus goes to the button.
          const typed = this.typing && document.getElementById(this.typing);
          if (typed && typed.dataset.invalid === undefined && typed.dataset.editing === undefined) {
            this.input(typed).value = typed.dataset.text;
            if (nowhere || active === this.input(typed)) this.button(typed).focus();
          }
          // A value that Enter sent and the server refused opens again, to be corrected.
          if (this.entered) {
            const cell = document.getElementById(this.entered);
            if (cell?.dataset.invalid !== undefined) {
              if (nowhere || active === this.button(cell)) this.input(cell).focus();
              this.entered = null;
            } else if (!cell || !this.sent.has(cell.id)) {
              this.entered = null;
            }
          }
          for (const [id, one] of this.sent) {
            if (document.getElementById(id)?.dataset.text !== one.from) this.sent.delete(id);
          }
          // The bar is gone with "Save" or "Discard", and the focus with it.
          if (this.inBar && nowhere) {
            this.el.querySelector("[data-edit-open], [data-edit-switch]")?.focus();
          }
          if (this.moved?.isConnected && this.moved.dataset.place !== this.place) {
            this.say(this.moved.dataset.place);
          }
        },

        disconnected() {
          this.away = true;
          this.pressed = null;
          this.asking = false;
          this.tabs = 0;
          if (this.move) this.cancel();
        },

        // The server starts again at the first rows, but the person is where they were.
        reconnected() {
          this.away = false;
          this.asked = null;
          this.look();
        },

        destroyed() {
          this.off.forEach((off) => off());
          this.observer.disconnect();
          this.sized?.disconnect();
          this.acks.forEach((ack) => ack.disconnect());
          cancelAnimationFrame(this.raf);
          cancelAnimationFrame(this.looking);
          clearTimeout(this.slower);
        },

        // A table may stand in the detail of a row of another one.
        mine(node) {
          return node.closest("[data-slot=data-table]") === this.el;
        },

        say(text) {
          const live = document.getElementById(`${this.el.id}-live`);
          if (live) live.textContent = text;
        },

        // The event with the component's own ops, so a `%JS{}` works as well as a name.
        send(encoded, payload, from = this.el) {
          if (!encoded) return;
          const ops = JSON.parse(encoded).map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
              : [op, args],
          );
          this.liveSocket.execJS(from, JSON.stringify(ops));
        },

        // Runs `done` when the answer to what was just sent is on the page: LiveView then
        // takes its mark off `el`. Without a push there is no mark and nothing to wait for.
        whenAnswered(done, el = this.el) {
          const mark = "data-phx-ref-src";
          if (!el.hasAttribute(mark)) return requestAnimationFrame(done);
          const ack = new MutationObserver(() => {
            if (el.hasAttribute(mark)) return;
            ack.disconnect();
            this.acks.delete(ack);
            done();
          });
          this.acks.add(ack);
          ack.observe(el, { attributeFilter: [mark] });
        },

        // The "Export" and "Table view" buttons, each with what it opens.
        menus() {
          return ["export", "view"]
            .map((name) => document.getElementById(`${this.el.id}-${name}`))
            .filter(Boolean);
        },

        shut(menu) {
          menu.open = false;
          menu.querySelector("summary").focus();
        },

        // The file comes as text and is given to the browser, which saves it.
        save({ table, name, type, rows, data }) {
          if (table !== this.el.id) return;
          const bytes = Uint8Array.from(atob(data), (letter) => letter.charCodeAt(0));
          const link = document.createElement("a");
          link.href = URL.createObjectURL(new Blob([bytes], { type }));
          link.download = name;
          link.click();
          setTimeout(() => URL.revokeObjectURL(link.href), 60_000);
          const status = document.getElementById(`${this.el.id}-export-status`);
          if (status) status.textContent = status.dataset.text.replace("{name}", name).replace("{rows}", rows);
        },

        onKeydown(e) {
          const view = this.menus().find((menu) => menu.open && menu.contains(e.target));
          if (e.key === "Escape" && view) {
            e.preventDefault();
            this.shut(view);
            return;
          }
          if (this.moveKey(e) || this.tab(e)) return;
          if (e.target.matches("[data-resize]") && this.mine(e.target)) return this.resizeKey(e);
          if (e.target.matches("[data-edit-open]") && this.mine(e.target)) {
            if (e.key !== "Enter" && e.key !== "F2") return;
            e.preventDefault();
            this.open(e.target.closest("[data-edit-cell]"));
            return;
          }
          const cell = this.cellOf(e.target);
          if (cell) this.editKey(e, cell);
        },

        // ---- cells

        cellOf(node) {
          if (!node?.matches?.("[data-edit-input]") || !this.mine(node)) return null;
          return node.closest("[data-edit-cell]");
        },

        input(cell) {
          return cell.querySelector("[data-edit-input]");
        },

        button(cell) {
          return cell.querySelector("[data-edit-open]");
        },

        open(cell) {
          cell.dataset.editing = "";
          const input = this.input(cell);
          input.focus();
          input.select?.();
        },

        // Back to the button, which is visible again before it can take the focus.
        close(cell) {
          delete cell.dataset.editing;
          if (cell.dataset.invalid === undefined) this.button(cell).focus();
        },

        editKey(e, cell) {
          if (e.isComposing) return;
          if (e.key === "Escape") {
            e.preventDefault();
            e.stopPropagation();
            this.input(cell).value = cell.dataset.text;
            this.close(cell);
          } else if (e.key === "Enter") {
            e.preventDefault();
            this.entered = cell.id;
            this.commit(cell);
            this.close(cell);
          } else if (e.key === "Tab" && !e.altKey && !e.ctrlKey && !e.metaKey) {
            const next = this.next(cell, e.shiftKey ? -1 : 1);
            this.commit(cell);
            if (!next) return this.close(cell); // the browser goes on from the button
            e.preventDefault();
            if (next.matches("[data-edit-switch]")) next.focus();
            else this.open(next);
          }
        },

        next(cell, step) {
          const cells = [...this.el.querySelectorAll("[data-edit-cell], [data-edit-switch]")].filter(
            (one) => this.mine(one) && one.getClientRects().length > 0,
          );
          return cells[cells.indexOf(cell) + step];
        },

        commit(cell) {
          const value = this.input(cell).value;
          const from = cell.dataset.text;
          const last = this.sent.get(cell.id);
          if (value === (last && last.from === from ? last.value : from)) return;
          this.sent.set(cell.id, { value, from });
          const { id, column, was } = cell.dataset;
          this.send(this.el.dataset.edit, { id, column, value, was });
        },

        // ---- the width of the columns

        headings() {
          return [...this.el.querySelectorAll("th[data-col]")].filter((th) => this.mine(th));
        },

        readWidths() {
          const text = this.el.dataset.widths || "{}";
          if (text === this.serverWidths) return;
          this.serverWidths = text;
          const widths = Object.entries(JSON.parse(text));
          // The person's own widths hold until the server tells of others.
          if (widths.length === 0) this.widths.clear();
          for (const [key, width] of widths) this.widths.set(key, width);
        },

        // From here on every column has a width of its own; the last takes what is left.
        measure() {
          for (const th of this.headings()) {
            if (!this.widths.has(th.dataset.col)) this.widths.set(th.dataset.col, th.offsetWidth);
          }
        },

        paint() {
          if (this.el.dataset.widths === undefined) return;
          const headings = this.headings();
          const table = headings[0]?.closest("table");
          if (!table) return;
          const known = headings.length > 0 && headings.every((th) => this.widths.has(th.dataset.col));
          if (known) {
            const sum = headings.reduce((n, th) => n + this.widths.get(th.dataset.col), 0);
            if (table.dataset.fixed === undefined) table.dataset.fixed = "";
            const wide = `max(100%, ${sum}px)`;
            if (table.style.getPropertyValue("--table-w") !== wide) table.style.setProperty("--table-w", wide);
          } else {
            delete table.dataset.fixed;
            for (const th of headings) {
              if (!this.widths.has(th.dataset.col)) th.style.removeProperty("--w");
            }
          }
          const free = headings.filter((th) => th.dataset.col !== "_action").at(-1);
          for (const th of headings) {
            const width = this.widths.get(th.dataset.col);
            const handle = th.querySelector("[data-resize]");
            handle?.setAttribute("aria-valuenow", String(Math.round(width || th.offsetWidth)));
            if (known) {
              th.classList.add("sm:w-(--w)");
              const now = th === free ? "auto" : `${width}px`;
              // A write makes the browser work out every row again, also of the same value.
              if (th.style.getPropertyValue("--w") !== now) th.style.setProperty("--w", now);
            }
          }
        },

        resize(handle, width) {
          this.widths.set(handle.dataset.resize, clamp(width));
          this.paint();
        },

        sendWidths() {
          const widths = {};
          for (const [key, width] of this.widths) if (key[0] !== "_") widths[key] = width;
          this.send(this.el.dataset.view, { widths });
        },

        rtl() {
          return getComputedStyle(this.el).direction === "rtl" ? -1 : 1;
        },

        resizeKey(e) {
          const way = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
          if (e.key === "Escape" && this.drag) {
            e.preventDefault();
            return this.endDrag(null, false);
          }
          if (e.key === "Enter") {
            e.preventDefault();
            return this.fit(e.target);
          }
          if (!way && e.key !== "Home") return;
          e.preventDefault();
          this.measure();
          const step = way * this.rtl() * STEP * (e.shiftKey ? 5 : 1);
          this.resize(e.target, way ? this.widths.get(e.target.dataset.resize) + step : MIN);
          this.sendWidths();
        },

        // As wide as the widest content on the page.
        fit(handle) {
          this.measure();
          const th = handle.closest("th");
          const index = th.cellIndex;
          let width = MIN;
          const range = document.createRange();
          for (const row of th.closest("table").rows) {
            const cell = row.cells[index];
            if (!cell || cell.colSpan > 1 || !this.mine(cell)) continue;
            const pad = getComputedStyle(cell);
            range.selectNodeContents(cell);
            const inner = Math.max(range.getBoundingClientRect().width, 0);
            const extra = parseFloat(pad.paddingLeft) + parseFloat(pad.paddingRight);
            // the handle itself lies at the edge of its heading
            const text = cell === th ? this.contentWidth(th) : inner;
            width = Math.max(width, text + extra + 2);
          }
          this.resize(handle, width);
          this.sendWidths();
        },

        contentWidth(th) {
          return [...th.children]
            .filter((one) => !one.matches("[data-resize]"))
            .reduce((n, one) => n + one.getBoundingClientRect().width, 0);
        },

        onPointerdown(e) {
          const handle = e.target.closest?.("[data-resize]");
          if (!handle || !this.mine(handle) || e.button !== 0) return;
          e.preventDefault();
          handle.focus({ preventScroll: true });
          handle.setPointerCapture(e.pointerId);
          const before = new Map(this.widths);
          this.measure();
          const from = this.widths.get(handle.dataset.resize);
          this.drag = { handle, before, from, x: e.clientX, pointer: e.pointerId, moved: false };
          handle.dataset.dragging = "";
        },

        onPointermove(e) {
          const drag = this.drag;
          if (!drag || e.pointerId !== drag.pointer) return;
          const by = (e.clientX - drag.x) * this.rtl();
          if (by === 0 && !drag.moved) return;
          drag.moved = true;
          drag.handle.dataset.dragging = ""; // a patch may have taken it
          this.resize(drag.handle, drag.from + by);
        },

        endDrag(e, keep) {
          const drag = this.drag;
          if (!drag || (e && e.pointerId !== drag.pointer)) return;
          this.drag = null;
          delete drag.handle.dataset.dragging;
          if (keep && drag.moved) return this.sendWidths();
          this.widths = drag.before;
          this.paint();
        },

        // ---- more rows

        watch() {
          this.observer.disconnect();
          const more = this.el.querySelector("[data-more=ready]");
          if (more && this.mine(more)) this.observer.observe(more);
        },

        askMore() {
          const more = this.el.querySelector("[data-more=ready]");
          if (more && !more.classList.contains("phx-click-loading")) more.click();
        },

        // ---- a window on a long list
        //
        // The page has the rows near the view, between two empty spaces that are as high as
        // the rows that are not there. All of them have one height, `--row-h`, so the place
        // of a row is a sum, and other rows come without anything moving.

        body() {
          if (!this.el.dataset.window) return null;
          const body = document.getElementById(`${this.el.id}-rows`);
          return body && this.mine(body) ? body : null;
        },

        box() {
          return this.el.querySelector("[data-slot=table-container]");
        },

        rowHeight() {
          return parseFloat(getComputedStyle(this.box().parentElement).getPropertyValue("--row-h"));
        },

        openWindow() {
          if (!this.el.dataset.window) return;
          const box = this.box();
          const onScroll = () => {
            if (this.looking) return;
            this.looking = requestAnimationFrame(() => {
              this.looking = null;
              this.look();
            });
          };
          box.addEventListener("scroll", onScroll, { passive: true });
          this.off.push(() => box.removeEventListener("scroll", onScroll));
          const onFocus = (e) => {
            // The person went on to something else than the box that keeps the place.
            if (e.target !== box) this.kept = null;
          };
          document.addEventListener("focusin", onFocus);
          this.off.push(() => document.removeEventListener("focusin", onFocus));
          let width;
          this.sized = new ResizeObserver(() => {
            if (box.clientWidth !== width) this.holdWidths(width !== undefined);
            width = box.clientWidth;
            this.measureRows();
            this.look();
          });
          this.sized.observe(box);
          const body = this.body();
          this.moves = body?.dataset.moves;
          if (Number(body?.dataset.at)) this.scrollToRow(Number(body.dataset.at));
        },

        // The widths of the first rows hold, or each new row would push the columns about.
        holdWidths(again) {
          if (!this.body() || !matchMedia("(min-width: 40rem)").matches) return;
          if (again && this.el.dataset.resizable === undefined) {
            this.widths.clear();
            this.serverWidths = null;
            this.readWidths();
            this.paint();
          }
          this.measure();
          // The last one takes what is left; rounded up, it would make the box scroll sideways.
          const headings = this.headings();
          const free = headings.filter((th) => th.dataset.col !== "_action").at(-1)?.dataset.col;
          if (again !== undefined) this.widths.set(free, Math.max(MIN, this.widths.get(free) - headings.length));
          this.paint();
        },

        // The height of a row as it is drawn. The row at the top stays where it is.
        measureRows() {
          const rows = this.body()?.querySelectorAll(":scope > tr[data-key]");
          if (!rows || rows.length < 2 || this.move) return;
          const top = rows[0].getBoundingClientRect().top;
          const height = (rows[rows.length - 1].getBoundingClientRect().top - top) / (rows.length - 1);
          if (!height || Math.abs(height - this.rowHeight()) < 0.05) return;
          this.box().parentElement.style.setProperty("--row-h", `${height}px`);
          this.box().scrollTop += rows[0].getBoundingClientRect().top - top;
        },

        // What can be seen: from the heading that stays to the end of the box.
        seen() {
          const box = this.box().getBoundingClientRect();
          const head = this.box().querySelector("thead");
          const stays = getComputedStyle(head.querySelector("th")).position === "sticky";
          const start = this.el.querySelector("[data-space=before]").getBoundingClientRect().top;
          return { start, top: box.top + (stays ? head.offsetHeight : 0), bottom: box.bottom };
        },

        scrollToRow(row) {
          const { start, top } = this.seen();
          this.box().scrollTop += start + row * this.rowHeight() - top;
        },

        moveWindow() {
          const body = this.body();
          if (!body) return;
          if (this.headings().some((th) => !this.widths.has(th.dataset.col))) this.holdWidths(true);
          this.measureRows();
          if (this.moves !== body.dataset.moves) {
            this.moves = body.dataset.moves;
            this.asked = null;
            if (!this.away) this.scrollToRow(Number(body.dataset.at));
          }
          const active = document.activeElement;
          const kept = this.kept && document.getElementById(this.kept);
          if (kept && (active === this.box() || active === document.body)) {
            kept.focus({ preventScroll: true });
          } else if (this.kept && active === document.body) {
            const { kept: id } = this;
            this.box().focus({ preventScroll: true });
            this.kept = id;
          }
          if (document.activeElement !== this.box()) this.kept = null;
          this.tabOn();
          this.look();
        },

        // What Tab stops at in the rows that are in the page.
        stops() {
          return [...this.body().querySelectorAll("a[href], button, input, select, textarea, [tabindex]")].filter(
            (el) => el.tabIndex >= 0 && !el.disabled && el.checkVisibility(),
          );
        },

        // Tab held down is faster than the server. At the last row in the page it waits for
        // the next ones, or it would leave a table that goes on.
        tab(e) {
          const waits = this.tabs && e.target === this.box();
          if (e.key !== "Tab" || e.ctrlKey || e.metaKey || this.away) return false;
          if (!waits && !this.body()?.contains(e.target)) return false;
          const by = e.shiftKey ? -1 : 1;
          if (!this.tabs) {
            const stops = this.stops();
            const { base, count, total } = this.body().dataset;
            const more = by > 0 ? Number(base) + Number(count) < Number(total) : Number(base) > 0;
            if (!more || stops[stops.indexOf(e.target) + by]) return false;
            this.intoView(e.target);
            this.look();
            if (!this.asking) return false;
          }
          e.preventDefault();
          this.tabs = (this.tabs || 0) + by;
          return true;
        },

        // The steps that waited, as far as there are rows for them now.
        tabOn() {
          if (!this.tabs) return;
          const stops = this.stops();
          const active = document.activeElement;
          const at = stops.indexOf(active);
          // An older answer took its row away. The steps wait with the focus, in the box.
          if (at < 0 && this.kept && active === this.box()) return;
          if (at < 0) return void (this.tabs = 0);
          const to = between(at + this.tabs, 0, stops.length - 1);
          this.tabs -= to - at;
          stops[to].focus();
          this.intoView(stops[to]);
        },

        // Safari scrolls to what has the focus a little later, and the rows are asked for now.
        intoView(el) {
          el.scrollIntoView({ block: "nearest", inline: "nearest", behavior: "instant" });
        },

        look() {
          const body = this.body();
          if (!body) return;
          const total = Number(body.dataset.total);
          const from = Number(body.dataset.base);
          const to = from + Number(body.dataset.count);
          const height = this.rowHeight();
          const { start, top, bottom } = this.seen();
          const first = between(Math.floor((top - start) / height + 0.5), 0, Math.max(total - 1, 0));
          const last = between(Math.floor((bottom - start) / height + 0.5), Math.min(first + 1, total), total);
          const text = document.getElementById(`${this.el.id}-seen`);
          const said = { first: total && first + 1, last, total };
          text.textContent = text.dataset.text.replace(/\{(\w+)\}/g, (_, part) => said[part]);
          if (this.asking || this.away) return;
          const shown = last - first;
          const spare = Math.max(5, shown);
          const up = first < this.last;
          const passing = this.passing(first, shown, from, to);
          this.last = first;
          // Many screens ahead and few behind. It asks early, so that ten rows come at a time:
          // a long answer would hold up the page while a person scrolls.
          const above = (up ? 2.5 : 0.5) * spare;
          if (from <= Math.max(0, first - above) && to >= Math.min(total, last + 3 * spare - above)) return;
          if (passing) return;
          // Most of the rows lie ahead, where the person is going.
          const back = up ? 2.8 : 1;
          const count = Math.min(MOST, Math.ceil((shown * 5) / 10) * 10);
          const want = Math.max(0, Math.floor((first - back * shown) / 10) * 10);
          // A server that gives fewer rows than it said is not asked for ever.
          const asked = `${want} ${count} ${total}`;
          if (asked === this.asked) return;
          this.asked = asked;
          this.keepTyped(want, want + count, from);
          this.asking = true;
          // Not from the table: LiveView would hold back and copy all of it until the answer.
          this.send(this.el.dataset.window, { first: want, count }, text);
          this.whenAnswered(() => {
            this.asking = false;
            this.look();
            if (!this.asking) this.tabs = 0;
          }, text);
        },

        // Rows that fly past are not worth a request: each would be gone when it came. The grey
        // bars pass, and the rows are asked for as soon as the scrolling is slower.
        passing(first, shown, from, to) {
          clearTimeout(this.slower);
          const now = performance.now();
          const speed = Math.abs(first - (this.last ?? first)) / Math.max(1, now - (this.lookedAt ?? 0));
          const fast = speed * 100 > 2 * shown;
          const passing = fast && this.fast && (first >= to || first + shown <= from);
          this.lookedAt = now;
          this.fast = fast;
          if (passing) this.slower = setTimeout(() => this.look(), 80);
          return passing;
        },

        // Text in a row that goes away is given to the server first.
        keepTyped(first, end, from) {
          const cell = this.cellOf(document.activeElement);
          const row = cell?.closest("tr[data-key]");
          if (!row) return;
          const at = from + [...row.parentElement.children].indexOf(row);
          if (at >= first && at < end) return;
          this.commit(cell);
          this.kept = this.button(cell).id;
          delete cell.dataset.editing;
        },

        // ---- another order, of the rows and of the columns
        //
        // Nothing leaves its place in the page: what is held is drawn at its new place, the
        // others make room, and a copy is in the hand. So a patch may come at any time, and a
        // held row may even be scrolled out of the window and come back.

        grip(e) {
          const grip = e.target.closest?.("[data-move]");
          return grip && this.mine(grip) && !grip.disabled ? grip : null;
        },

        held() {
          return !!this.move && !this.move.waiting;
        },

        press(e) {
          const grip = this.grip(e);
          if (!grip || this.move || e.button !== 0 || !e.isPrimary) return;
          this.pressed = { grip, id: e.pointerId, x: e.clientX, y: e.clientY };
        },

        follow(e) {
          const { pressed } = this;
          if (pressed?.id === e.pointerId && Math.hypot(e.clientX - pressed.x, e.clientY - pressed.y) > SLOP) {
            this.pressed = null;
            if (pressed.grip.isConnected) this.lift(pressed);
          }
          if (this.held() && this.move.pointer === e.pointerId) this.point = { x: e.clientX, y: e.clientY };
        },

        lift({ grip, id, x, y }) {
          this.begin(grip, id);
          // The grip may leave the page with its row; the table does not.
          this.el.setPointerCapture?.(id);
          getSelection()?.removeAllRanges();
          this.point = { x, y };
          this.ghost = this.copy();
          const box = this.ghost.getBoundingClientRect();
          this.move.grab = { x: x - box.x, y: y - box.y };
          this.paced = undefined;
          this.settleAt(this.move.to);
          this.frame();
        },

        release(e) {
          this.pressed = null;
          if (!this.held() || this.move.pointer !== e.pointerId) return;
          this.swallow();
          // A quick hand, or a slow machine: no frame has seen the last place yet.
          this.point = { x: e.clientX, y: e.clientY };
          this.carry();
          this.aim();
          this.drop();
        },

        // The click that follows belongs to the drag, not to what lies under it.
        swallow() {
          const stop = (e) => {
            e.preventDefault();
            e.stopPropagation();
          };
          window.addEventListener("click", stop, { capture: true });
          setTimeout(() => window.removeEventListener("click", stop, { capture: true }));
        },

        onEscape(e) {
          if (e.key !== "Escape" || !this.held()) return;
          // Only the move ends, not the dialog around it.
          e.preventDefault();
          e.stopImmediatePropagation();
          this.cancel();
        },

        toggleMove(grip) {
          if (!this.move) {
            grip.focus();
            this.begin(grip);
            this.settleAt(this.move.to);
            this.tell("lifted");
          } else if (this.held() && this.move.pointer === undefined) this.drop();
        },

        // The focus went to something else. The box has it while the held row is out of the window.
        letGo() {
          if (!this.held() || this.move.pointer !== undefined) return;
          setTimeout(() => {
            if (!this.held()) return;
            const active = document.activeElement;
            if (active?.id !== this.move.grip && active !== this.box() && !(this.move.whole && active === document.body))
              this.cancel();
          });
        },

        moveKey(e) {
          const grip = this.grip(e);
          const inBox = this.held() && this.move.pointer === undefined && e.target === this.box();
          if ((!grip && !inBox) || e.altKey || e.ctrlKey || e.metaKey) return false;
          if (e.key === " " || e.key === "Enter") {
            e.preventDefault();
            if (!e.repeat) this.toggleMove(grip);
            return true;
          }
          if (!this.held() || this.move.pointer !== undefined) return false;
          const { column, to, count } = this.move;
          const keys = column
            ? { ArrowRight: to + this.rtl(), ArrowLeft: to - this.rtl() }
            : { ArrowDown: to + 1, ArrowUp: to - 1 };
          const next = { ...keys, Home: 0, End: count - 1 }[e.key];
          if (next === undefined) return false;
          e.preventDefault();
          const place = between(next, 0, count - 1);
          if (place === to) return true;
          this.settleAt(place);
          this.tell("moved");
          this.reveal();
          return true;
        },

        begin(grip, pointer) {
          this.finish();
          const column = grip.dataset.move === "column";
          const el = grip.closest(column ? "th" : "tr");
          this.move = {
            column,
            pointer,
            grip: grip.id,
            key: column ? el.dataset.moveKey : el.dataset.key,
            parent: el.dataset.parent,
            list: el.parentElement,
            label: column ? this.columnName(el) : this.nameOf(document.getElementById(`${el.id}-title`)),
          };
          this.locate();
          this.move.to = this.move.from;
        },

        nameOf(title) {
          return (title?.querySelector("[data-edit-open]") || title)?.textContent.trim() || "";
        },

        columnName(th) {
          return [...th.children]
            .filter((one) => !one.matches("[data-move], [data-resize]"))
            .map((one) => one.textContent.trim())
            .join(" ");
        },

        // Where the server has what is held, and the ones it can change places with. The
        // places are those of the whole list, of which the page may have only a part.
        locate() {
          const { move } = this;
          const { column } = move;
          if (!move.list.isConnected) {
            const one = this.find();
            if (one) move.list = one.parentElement;
          }
          const items = [];
          if (column) {
            for (const el of move.list.querySelectorAll(":scope > [data-move-key]"))
              items.push({ el, key: el.dataset.moveKey, els: this.column(el) });
          } else {
            let level;
            for (const el of move.list.children) {
              const mine = el.dataset.key !== undefined && el.dataset.parent === move.parent;
              if (mine) items.push({ el, key: el.dataset.key, els: [el] });
              // what is under a row, or its open detail, goes with it
              else if (items.length && el.dataset.group === undefined) items.at(-1).els.push(el);
            }
            if (move.parent !== undefined) this.cut(items);
          }
          const own = items.findIndex((one) => one.key === move.key);
          const whole = !column && move.parent === undefined && move.list.dataset.base !== undefined;
          move.base = whole ? Number(move.list.dataset.base) : 0;
          move.whole = whole && !!this.body();
          move.count = whole ? Number(move.list.dataset.total) : items.length;
          if (own >= 0) move.from = move.base + own;
          move.items = items;
          move.one = items[own];
          move.height = move.whole ? this.rowHeight() : 0;
        },

        // The last row under a parent ends where the parent's own branch ends.
        cut(items) {
          const last = items.at(-1);
          const inside = new Set([last?.key]);
          const end = last?.els.findIndex((el, i) => {
            if (i === 0 || el.dataset.key === undefined) return false;
            if (!inside.has(el.dataset.parent)) return true;
            inside.add(el.dataset.key);
            return false;
          });
          if (end > 0) last.els.length = end;
        },

        find() {
          const { key, column } = this.move;
          const name = column ? "moveKey" : "key";
          const all = this.el.querySelectorAll(column ? "th[data-move-key]" : "tr[data-key]");
          return [...all].find((el) => el.dataset[name] === key && this.mine(el));
        },

        // The cells of a column, in every row that has it by itself.
        column(th) {
          const cells = [];
          for (const row of th.closest("table").rows) {
            let at = 0;
            for (const cell of row.cells) {
              if (at === th.cellIndex && cell.colSpan === 1) cells.push(cell);
              at += cell.colSpan;
            }
          }
          return cells;
        },

        // Where an item is without the room it makes: from the start of the page or the line.
        still(item) {
          const { column } = this.move;
          const parent = item.el.offsetParent.getBoundingClientRect();
          if (column) {
            const left = parent.left + item.el.offsetLeft;
            const size = item.el.offsetWidth;
            return { start: this.rtl() > 0 ? left : -(left + size), size };
          }
          const last = item.els.at(-1);
          return {
            start: parent.top + item.el.offsetTop,
            size: last.offsetTop + last.offsetHeight - item.el.offsetTop,
          };
        },

        // How far each item is drawn from its own place, when the held one goes to `to`.
        shifts() {
          const { items, from, to, base, one, height } = this.move;
          if (height) {
            return items.map((item, i) => {
              const at = base + i;
              if (at === from) return (to - from) * height;
              return at > from && at <= to ? -height : at < from && at >= to ? height : 0;
            });
          }
          const still = items.map((item) => this.still(item));
          const gap = items.length > 1 ? still[1].start - still[0].start - still[0].size : 0;
          const own = still[from - base]?.size + gap;
          let far = 0;
          const all = items.map((item, i) => {
            const at = base + i;
            if (at > from && at <= to) far += still[i].size + gap;
            else if (at < from && at >= to) far -= still[i].size + gap;
            else return 0;
            return at > from ? -own : own;
          });
          if (one) all[from - base] = far;
          return all;
        },

        // Draws everything for the place `to`. After a patch at once, or it would slide again.
        settleAt(to, atOnce = false) {
          const { move } = this;
          move.to = to;
          const { items, column, one, pointer, waiting } = move;
          const { duration, easing } = this.pace();
          const flip = column ? this.rtl() : 1;
          const shifts = this.shifts();
          const worn = new Set();
          items.forEach((item, i) => {
            for (const el of item.els) {
              worn.add(el);
              el.style.transition = atOnce ? "none" : `translate ${duration}ms ${easing}`;
              el.style.translate = column ? `${shifts[i] * flip}px 0` : `0 ${shifts[i]}px`;
            }
          });
          for (const el of this.worn || []) if (!worn.has(el)) this.strip(el);
          this.worn = worn;
          for (const el of one?.els || []) {
            if (pointer !== undefined) el.style.opacity = "0.4";
            else if (!waiting) {
              el.style.backgroundColor = "var(--muted)";
              if (el === one.el) {
                el.style.outline = "2px solid var(--ring)";
                el.style.outlineOffset = "-2px";
              }
            }
          }
          this.el.style.cursor = pointer !== undefined && !waiting ? "grabbing" : "";
        },

        strip(el) {
          for (const name of STYLES) el.style.removeProperty(name);
          if (!el.getAttribute("style")) el.removeAttribute("style");
        },

        unplace() {
          for (const el of this.worn || []) this.strip(el);
          this.worn = null;
          this.el.style.cursor = "";
          if (!this.el.getAttribute("style")) this.el.removeAttribute("style");
        },

        // After a patch: the same thing in the hand, between the same neighbours.
        regain() {
          const { move } = this;
          const next = this.beside().next;
          this.locate();
          if (!move.one && !move.whole) return this.gone();
          if (move.pointer === undefined && next !== undefined) {
            const at = move.items.findIndex((item) => item.key === next);
            if (at >= 0) move.to = move.base + at - (move.base + at > move.from ? 1 : 0);
          }
          this.settleAt(between(move.to, 0, move.count - 1), true);
          if (move.dropping) this.drop();
        },

        gone() {
          this.tell("gone");
          this.unplace();
          this.move = null;
          this.finish();
        },

        // The keys of what will stand before and after it.
        beside() {
          const { items, base, from, to } = this.move;
          const key = (at) => items[at - base]?.key;
          return {
            above: key(to <= from ? to - 1 : to),
            next: key(to < from ? to : to + 1),
          };
        },

        drop() {
          const { move } = this;
          if (move.to === move.from) return this.cancel("same");
          const { above, next } = this.beside();
          // The rows there have not come yet: it is put down when they do.
          move.dropping =
            move.whole &&
            ((above === undefined && move.to > 0) || (next === undefined && move.to < move.count - 1));
          if (move.dropping) return this.reveal();
          move.waiting = true;
          this.settleAt(move.to);
          for (const el of move.pointer === undefined ? move.one?.els || [] : [])
            for (const name of STYLES.slice(3)) el.style.removeProperty(name);
          this.land();
          if (move.column) {
            this.send(this.el.dataset.view, { columns: this.columnsText(above, next) });
          } else {
            this.send(this.el.dataset.order, {
              item: move.key,
              index: move.to,
              parent: move.parent ?? null,
              before: next ?? null,
              after: above ?? null,
            });
          }
          this.whenAnswered(() => this.move === move && this.answered(this.places()));
        },

        // Every column in its new order. One that is hidden stays beside its neighbour.
        columnsText(above, next) {
          const { key } = this.move;
          const all = this.el.dataset.columns.split(",").filter((one) => one !== key);
          const at = next !== undefined ? all.indexOf(next) : all.indexOf(above) + 1;
          all.splice(at, 0, key);
          return all.join(",");
        },

        // The page has the server's order now, whatever it is.
        answered(before) {
          const { move } = this;
          this.unplace();
          this.locate();
          if (!move.one && !move.whole) return this.gone();
          const taken = move.one ? move.from === move.to : true;
          this.tell(taken ? "dropped" : "refused");
          this.move = null;
          this.slide(before, move);
          if (move.pointer === undefined) this.regrip(move);
        },

        regrip(move) {
          const active = document.activeElement;
          if (active && active !== document.body && active !== this.box()) return;
          document.getElementById(move.grip)?.focus({ preventScroll: true });
        },

        cancel(why = "canceled") {
          const { move } = this;
          const before = this.places();
          this.tell(why);
          this.unplace();
          move.to = move.from;
          this.land();
          this.move = null;
          this.slide(before, move);
          if (move.pointer === undefined) this.regrip(move);
        },

        tell(what) {
          const live = document.getElementById(`${this.el.id}-move-status`);
          const { label, to, count } = this.move;
          const parts = { label, position: to + 1, count };
          if (live) live.textContent = JSON.parse(live.dataset.text)[what].replace(/\{(\w+)\}/g, (_, part) => parts[part]);
        },

        // Scrolls so far that the new place of what is held shows.
        reveal() {
          const { move } = this;
          const box = this.box();
          if (move.column) {
            if (!move.one) return;
            const { start, size } = this.still(move.one);
            const shift = this.shifts()[move.from - move.base];
            const view = box.getBoundingClientRect();
            const from = this.rtl() > 0 ? view.left : -view.right;
            const over = this.outside(start + shift, size, from, from + view.width);
            box.scrollBy({ left: over * this.rtl() });
            return;
          }
          let start, size;
          if (move.whole) {
            size = move.height;
            start = this.seen().start + move.to * size;
          } else {
            const still = this.still(move.one);
            [start, size] = [still.start + this.shifts()[move.from - move.base], still.size];
          }
          const view = box.getBoundingClientRect();
          const head = box.querySelector("thead");
          const stays = getComputedStyle(head.querySelector("th")).position === "sticky";
          const over = this.outside(start, size, view.top + (stays ? head.offsetHeight : 0), view.bottom);
          const was = box.scrollTop;
          if (box.scrollHeight > box.clientHeight) box.scrollTop += over;
          const left = start - (box.scrollTop - was);
          window.scrollBy({ top: this.outside(left, size, 0, innerHeight) });
        },

        outside(start, size, from, to) {
          if (start < from) return start - from;
          return start + size > to ? start + size - to : 0;
        },

        // ---- the copy in the hand

        layer() {
          return document.getElementById(`${this.el.id}-move-layer`);
        },

        // The length and the curve of the theme, as the browser works them out.
        pace() {
          const { transitionDuration, transitionTimingFunction } = getComputedStyle(this.layer());
          return { duration: parseFloat(transitionDuration) * 1000 || 0, easing: transitionTimingFunction };
        },

        // Nothing can reach it: no ids, no events, no names, not focusable.
        bare(el, deep = true) {
          const copy = el.cloneNode(deep);
          for (const node of [copy, ...copy.querySelectorAll("*")]) {
            for (const { name } of [...node.attributes])
              if (/^(id|name|for|form|autofocus|phx-|data-phx-|data-key|data-move|data-col|data-fixed|aria-|role$)/.test(name))
                node.removeAttribute(name);
          }
          return copy;
        },

        copy() {
          const { column, one } = this.move;
          const box = this.box();
          const view = box.getBoundingClientRect();
          const source = one.el.closest("table");
          const table = this.bare(source, false);
          const body = document.createElement("tbody");
          body.className = "max-sm:block";
          table.style.cssText = "";
          table.append(body);
          let at;
          if (column) {
            at = one.el.getBoundingClientRect();
            for (const cell of one.els) {
              const place = cell.getBoundingClientRect();
              if (cell !== one.el && (place.top < at.bottom - 1 || place.top > view.bottom)) continue;
              const row = this.bare(cell.parentElement, false);
              row.style.height = `${place.height}px`;
              row.append(this.fixedCell(cell));
              body.append(row);
            }
            table.style.width = `${at.width}px`;
          } else {
            at = { left: view.left, top: one.el.getBoundingClientRect().top, width: view.width };
            for (const el of one.els) {
              const row = this.bare(el, false);
              if (getComputedStyle(el).display === "table-row") {
                row.style.height = `${el.offsetHeight}px`;
                for (const cell of el.cells) row.append(this.fixedCell(cell));
              } else for (const cell of el.cells) row.append(this.bare(cell));
              row.classList.add("max-sm:bg-card");
              body.append(row);
            }
            table.style.width = `${source.offsetWidth}px`;
          }
          const ghost = document.createElement("div");
          ghost.className =
            "pointer-events-auto absolute top-0 cursor-grabbing overflow-hidden rounded-md border bg-card shadow-lg max-sm:rounded-xl max-sm:border-0";
          ghost.setAttribute("data-move-ghost", "");
          ghost.setAttribute("aria-hidden", "true");
          ghost.inert = true;
          ghost.style.cssText = `left:0;right:auto;width:${at.width}px;translate:${at.left}px ${at.top}px`;
          ghost.style.direction = getComputedStyle(this.el).direction;
          ghost.append(table);
          this.layer().append(ghost);
          this.layer().showPopover();
          if (!column) ghost.scrollLeft = box.scrollLeft;
          return ghost;
        },

        fixedCell(cell) {
          const copy = this.bare(cell);
          copy.style.cssText = `width:${cell.offsetWidth}px;min-width:${cell.offsetWidth}px;max-width:${cell.offsetWidth}px;box-sizing:border-box`;
          return copy;
        },

        carry() {
          const { grab } = this.move;
          this.ghost.style.translate = `${this.point.x - grab.x}px ${this.point.y - grab.y}px`;
        },

        // Two change places when the edge of the copy is half way over the other one.
        aim() {
          const { move } = this;
          const { column, items, base, from, count, whole, height } = move;
          const ghost = this.ghost.getBoundingClientRect();
          const start = column ? (this.rtl() > 0 ? ghost.left : -ghost.right) : ghost.top;
          const end = start + (column ? ghost.width : ghost.height);
          let to = from;
          if (whole) {
            to = Math.round((start - this.seen().start) / height);
          } else {
            items.forEach((item, i) => {
              const at = base + i;
              if (at === from) return;
              const still = this.still(item);
              const middle = still.start + still.size / 2;
              if (at > from && end > middle) to = Math.max(to, at);
              if (at < from && start < middle) to = Math.min(to, at);
            });
          }
          to = between(to, whole ? 0 : base, whole ? count - 1 : base + items.length - 1);
          if (to !== move.to) this.settleAt(to);
        },

        // Runs while something is in the hand: the copy follows, edges scroll, and the place
        // is looked up again, since the page may have moved by itself.
        frame() {
          cancelAnimationFrame(this.raf);
          if (!this.held()) return;
          this.carry();
          this.scrollEdges();
          this.aim();
          this.raf = requestAnimationFrame(() => this.frame());
        },

        scrollEdges() {
          const now = performance.now();
          // frames of 60 in a second, so that a slow and a fast screen scroll alike
          const frames = between((now - (this.paced ?? now)) / (1000 / 60), 0, 6);
          this.paced = now;
          const { x, y } = this.point;
          const { column } = this.move;
          for (let el = this.box(); el; el = el.parentElement) {
            const page = el === document.scrollingElement;
            const style = getComputedStyle(el);
            const moves = page || /auto|scroll/.test(column ? style.overflowX : style.overflowY);
            const long = column ? el.scrollWidth > el.clientWidth : el.scrollHeight > el.clientHeight;
            if (!moves || !long) continue;
            const view = page
              ? { left: 0, top: 0, right: innerWidth, bottom: innerHeight }
              : el.getBoundingClientRect();
            const [at, lo, hi] = column ? [x, view.left, view.right] : [y, view.top, view.bottom];
            const edge = Math.min(EDGE, (hi - lo) / 4);
            const near = at < lo + edge ? at - lo - edge : at > hi - edge ? at - hi + edge : 0;
            if (!near) continue;
            const by = Math.sign(near) * Math.ceil(between(Math.abs(near) / edge, 0, 1) * 14 * frames);
            el.scrollBy(column ? { left: by, behavior: "instant" } : { top: by, behavior: "instant" });
          }
        },

        // The copy goes to where the held one is drawn, and gives way to it.
        land() {
          const { ghost, move } = this;
          if (!ghost) return;
          if (!move.one) return this.finish();
          const { duration, easing } = this.pace();
          const { start, size } = this.still(move.one);
          const shift = this.shifts()[move.from - move.base] || 0;
          const box = ghost.getBoundingClientRect();
          const place = move.column
            ? { x: this.rtl() > 0 ? start + shift : -(start + shift + size), y: move.one.el.getBoundingClientRect().top }
            : { x: this.box().getBoundingClientRect().left, y: start + shift };
          // The next press is for what lies under it.
          ghost.style.pointerEvents = "none";
          if (!duration || Math.hypot(box.x - place.x, box.y - place.y) < 1) return this.finish();
          ghost.style.translate = `${place.x}px ${place.y}px`;
          this.glide = ghost.animate(
            [{ translate: `${box.x}px ${box.y}px` }, { translate: `${place.x}px ${place.y}px` }],
            { duration, easing },
          );
          this.glide.onfinish = () => this.finish();
        },

        finish() {
          // Without this the end of an old glide takes away what is in the hand by then.
          if (this.glide) this.glide.onfinish = null;
          this.glide?.cancel();
          this.glide = this.ghost = null;
          const layer = this.layer();
          layer?.replaceChildren();
          if (layer?.matches(":popover-open")) layer.hidePopover();
          if (this.move?.waiting) for (const el of this.move.one?.els || []) el.style.opacity = "";
        },

        // Every item as it is seen now, from the corner of the table's box of rows.
        places() {
          const table = this.move.list.closest("table")?.getBoundingClientRect();
          const all = new Map();
          if (!table) return all;
          for (const { el, key } of this.move.items) {
            const at = el.getBoundingClientRect();
            all.set(key, this.move.column ? at.left - table.left : at.top - table.top);
          }
          return all;
        },

        // Lets each item glide from where it was seen to where it is.
        slide(before, move) {
          const { duration, easing } = this.pace();
          const table = move.list.closest("table")?.getBoundingClientRect();
          if (!duration || !before || !table) return;
          for (const { el, key, els } of move.items) {
            const was = before.get(key);
            if (was === undefined) continue;
            const at = el.getBoundingClientRect();
            const by = was - (move.column ? at.left - table.left : at.top - table.top);
            if (Math.abs(by) < 1) continue;
            const from = move.column ? `${by}px 0px` : `0px ${by}px`;
            for (const one of els) one.animate([{ translate: from }, { translate: "0px 0px" }], { duration, easing });
          }
        },
      };
    </script>
    """
  end

  # One body of rows: a group, the pinned ones, or all the others with the room of the
  # rows of a long list that are not in the page.
  attr :section, :map, required: true
  attr :ctx, :map, required: true
  attr :list, :map, required: true
  attr :above, :any, required: true
  attr :below, :any, required: true

  defp section(%{section: section} = assigns) do
    assigns = assign(assigns, :middle, section.group == nil and section.pinned == nil)

    ~H"""
    <.space :if={@above && @middle} place="before" rows={@above} colspan={@ctx.colspan} />
    <.table_body
      id={@section.id}
      role="rowgroup"
      data-pinned={@section.pinned}
      class={
        cn([
          "max-sm:block max-sm:space-y-3",
          (!@section.last or (@middle and @below not in [false, 0])) &&
            "[&_tr:last-child]:border-b max-sm:mb-3",
          @section.group && @ctx.striped &&
            "sm:[&>tr:nth-child(odd_of_:not([data-detail])):not(:hover,[data-group],[data-state=selected])]:bg-muted/50",
          !@section.group && !@section.pinned && @ctx.striped &&
            "sm:[&>tr:nth-child(even_of_:not([data-detail])):not(:hover,[data-state=selected])]:bg-muted/50",
          @section.pinned && @ctx.sticky && pinned_place(@section.pinned, @ctx)
        ])
      }
      {if @middle, do: @list, else: %{}}
    >
      <.group_row :if={@section.group} ctx={@ctx} group={@section.group} />
      <.data_row :for={entry <- @section.entries} :key={entry.id} ctx={@ctx} entry={entry} />
    </.table_body>
    <.space :if={@below && @middle} place="after" rows={@below} colspan={@ctx.colspan} />
    """
  end

  # The room of the rows that are not in the page. Its grey bars are the placeholder: a
  # picture, one row high and repeated, so ten thousand of them cost nothing.
  attr :place, :string, required: true
  attr :rows, :integer, required: true
  attr :colspan, :integer, required: true

  defp space(assigns) do
    ~H"""
    <tbody aria-hidden="true" data-space={@place} class="max-sm:block">
      <tr class="max-sm:block">
        <td colspan={@colspan} class="p-0 max-sm:block">
          <div
            style={"height:calc(#{@rows} * var(--row-h))"}
            class={[
              "bg-repeat-y rtl:-scale-x-100",
              "[--bar:linear-gradient(transparent_calc(50%-6px),var(--muted)_0_calc(50%+6px),transparent_0)]",
              "[--line:linear-gradient(transparent_calc(100%-1px),var(--border)_0)]",
              "bg-[image:var(--line),var(--bar),var(--bar),var(--bar)]",
              "bg-[length:100%_var(--row-h),24%_var(--row-h),16%_var(--row-h),10%_var(--row-h)]",
              "bg-[position:0_0,1rem_0,48%_0,92%_0]"
            ]}
          >
          </div>
        </td>
      </tr>
    </tbody>
    """
  end

  attr :id, :string, required: true
  attr :kind, :string, required: true
  attr :help, :string, required: true
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global

  # The grip of a `sortable`, as it looks and feels there.
  defp grip(assigns) do
    ~H"""
    <button
      type="button"
      id={@id}
      data-move={@kind}
      aria-describedby={@help}
      disabled={@disabled}
      class={
        cn([
          "inline-flex size-6 shrink-0 cursor-grab touch-none items-center justify-center rounded-sm",
          "text-muted-foreground transition-colors select-none hover:text-foreground disabled:invisible",
          "pointer-coarse:size-9 [&_svg]:size-4",
          @class
        ])
      }
      {@rest}
    >
      <.icon name="grip-vertical" />
    </button>
    """
  end

  attr :id, :string, required: true

  # What a move says, and the layer for the copy in the hand.
  defp move_parts(assigns) do
    ~H"""
    <p id={"#{@id}-help"} hidden>
      {dgettext(
        "moja_ui",
        "Press Space to pick it up, the arrow keys to move it, Space to put it down and Escape to put it back."
      )}
    </p>
    <p
      id={"#{@id}-status"}
      role="status"
      aria-live="assertive"
      phx-update="ignore"
      data-text={Phoenix.json_library().encode!(move_texts())}
      class="sr-only"
    >
    </p>
    <div
      id={"#{@id}-layer"}
      popover="manual"
      phx-update="ignore"
      class="pointer-events-none fixed inset-0 m-0 size-full max-h-none max-w-none overflow-visible border-0 bg-transparent p-0 text-foreground duration-(--motion-base) ease-enter"
    >
    </div>
    """
  end

  defp move_texts do
    b = %{label: "{label}", position: "{position}", count: "{count}"}

    %{
      lifted: dgettext("moja_ui", "%{label} picked up. Position %{position} of %{count}.", b),
      moved: dgettext("moja_ui", "Position %{position} of %{count}.", b),
      dropped: dgettext("moja_ui", "%{label} moved to position %{position} of %{count}.", b),
      same: dgettext("moja_ui", "%{label} put down in the same place.", b),
      canceled: dgettext("moja_ui", "%{label} is back in its place.", b),
      refused: dgettext("moja_ui", "%{label} was not moved.", b),
      gone: dgettext("moja_ui", "%{label} is no longer here.", b)
    }
  end

  attr :ctx, :map, required: true
  attr :entry, :map, required: true
  attr :id, :string, default: nil, doc: "The id of a stream's row, which must be on the row."

  defp data_row(%{ctx: ctx, entry: %{row: row, key: key} = entry} = assigns) do
    row = draft_row(ctx, key, row)
    {class, extra} = row_extra(ctx, row)
    link = ctx.row_link && ctx.row_link.(row)
    click = ctx.row_click && ctx.row_click.(row)

    chosen =
      if ctx.selectable,
        do: Enum.count(entry.leaves, &TableQuery.selected?(ctx.query, &1)),
        else: 0

    selected = chosen > 0 and chosen == length(entry.leaves)
    open = ctx.detail != [] and TableQuery.expanded?(ctx.query, key)

    # `data-state` is the selection's where there is one, and else the caller's
    extra =
      if ctx.selectable,
        do: Map.put(extra, :"data-state", selected && "selected"),
        else: extra

    extra = if entry.depth > 0, do: depth_style(extra, entry.depth), else: extra
    extra = if unsaved?(ctx, key), do: Map.put(extra, :"data-unsaved", true), else: extra
    extra = if entry.number, do: Map.put(extra, :"aria-rowindex", entry.number), else: extra

    extra =
      if ctx.order or ctx.windowed,
        do: Map.merge(extra, %{"data-key": key, "data-parent": List.first(entry.under)}),
        else: extra

    assigns =
      assigns
      |> assign(:id, entry.id)
      |> assign(:row_key, key)
      |> assign(:row, row)
      |> assign(:selected, selected)
      |> assign(:mixed, chosen > 0 and not selected)
      |> assign(:choose, choose(entry))
      |> assign(:open, open)
      |> assign(:class, class)
      |> assign(:extra, extra)
      |> assign(:link, link)
      |> assign(:click, click)
      |> assign(:cell_click, if(link, do: JS.navigate(link), else: click))

    ~H"""
    <.table_row
      id={@id}
      role="row"
      class={
        cn([
          "max-sm:flex max-sm:flex-wrap max-sm:items-center max-sm:gap-x-3 max-sm:gap-y-2 max-sm:rounded-xl max-sm:border max-sm:p-4 max-sm:[[data-slot=table-body]_&:last-child]:border",
          @ctx.lines == "none" && "sm:border-0",
          @ctx.windowed && if(@ctx.size == "sm", do: "sm:h-8", else: "sm:h-10"),
          @entry.enter && "animate-enter",
          @entry.depth > 0 && "max-sm:ms-[calc(var(--density)*4*min(var(--depth),4))]",
          @extra[:"data-unsaved"] && unsaved_row(@ctx),
          @class
        ])
      }
      {@extra}
    >
      <.table_cell
        :if={@ctx.order}
        role="cell"
        class={
          cn([
            cell(@ctx),
            @entry.pinned && tint(@ctx),
            "w-10 pe-0 max-sm:order-1 max-sm:w-auto max-sm:p-0"
          ])
        }
      >
        <.grip
          id={"#{@id}-move"}
          kind="row"
          help={"#{@ctx.id}-move-help"}
          aria-label={dgettext("moja_ui", "Move")}
          aria-labelledby={"#{@id}-move #{@id}-title"}
          disabled={@ctx.query != nil and @ctx.query.sort_by != nil}
          class="-my-1 flex max-sm:-ms-2 max-sm:disabled:hidden"
        />
      </.table_cell>
      <.table_cell
        :if={@ctx.selectable}
        role="cell"
        class={
          cn([
            cell(@ctx),
            @entry.pinned && tint(@ctx),
            "w-10 sm:ps-4 max-sm:order-1 max-sm:w-auto max-sm:p-0"
          ])
        }
      >
        <span class="flex items-center">
          <.checkbox
            id={"#{@id}-select"}
            checked={@selected}
            indeterminate={@mixed}
            hidden_input={false}
            aria-label={dgettext("moja_ui", "Select row")}
            aria-labelledby={"#{@id}-select #{@id}-title"}
            phx-click={@ctx.on_select}
            phx-target={@ctx.target}
            {@choose}
          />
        </span>
      </.table_cell>
      <.table_cell
        :if={@ctx.detail != []}
        role="cell"
        class={
          cn([
            cell(@ctx),
            @entry.pinned && tint(@ctx),
            "w-10 max-sm:order-1 max-sm:w-auto max-sm:p-0"
          ])
        }
      >
        <.button
          id={"#{@id}-expand"}
          variant="ghost"
          size="icon-sm"
          class="-my-1 max-sm:-ms-2"
          label={dgettext("moja_ui", "Details")}
          aria-labelledby={"#{@id}-expand #{@id}-title"}
          aria-expanded={to_string(@open)}
          aria-controls={@open && "#{@id}-detail"}
          phx-click={@ctx.on_expand}
          phx-target={@ctx.target}
          phx-value-id={@row_key}
        >
          <.icon
            name={if @open, do: "chevron-down", else: "chevron-right"}
            class={!@open && "rtl:-scale-x-100"}
          />
        </.button>
      </.table_cell>
      <.table_cell
        :for={col <- @ctx.cols}
        id={col.role == :title && !@ctx.tree && !@entry.pinned && "#{@id}-title"}
        role="cell"
        phx-click={col.role != :title && !col[:editable] && @cell_click}
        phx-target={col.role != :title && !col[:editable] && @click && @ctx.target}
        class={
          cn([
            "sm:first:ps-4 sm:last:pe-4",
            cell(@ctx),
            # under the name of the group, which stands after its button
            @ctx.grouped && @ctx.on_group && !@entry.pinned && col.key == hd(@ctx.cols).key &&
              "sm:ps-8 sm:first:ps-10",
            col[:pinned] && pinned(@ctx),
            @entry.pinned && tint(@ctx),
            align(col[:align]),
            col[:align] == "end" && "tabular-nums",
            @cell_click && !col[:editable] && "cursor-pointer",
            ((@cell_click && !col[:editable]) || @ctx.tree) && col.role == :title &&
              if(col[:pinned], do: "max-sm:relative", else: "relative"),
            "max-sm:p-0 max-sm:text-start max-sm:whitespace-normal",
            @ctx.fixed && "sm:overflow-hidden sm:text-ellipsis",
            card_cell(col.role),
            col[:class]
          ])
        }
      >
        <%= cond do %>
          <% col.role == :field -> %>
            <span class={[
              "text-muted-foreground sm:hidden",
              col[:editable] && "max-w-1/2 shrink-0 self-center"
            ]}>
              {col.label}
            </span>
            <div class="min-w-0 max-sm:text-end">
              <.content
                ctx={@ctx}
                col={col}
                id={@id}
                row_key={@row_key}
                row={@row}
                saved={@entry.row}
              />
            </div>
          <% col.role == :title and (@ctx.tree or @entry.pinned != nil) -> %>
            <.branch_title ctx={@ctx} entry={@entry} pinned={col[:pinned]}>
              <.title
                ctx={@ctx}
                col={col}
                id={@id}
                row={@row}
                entry={@entry}
                link={@link}
                click={@click}
              />
            </.branch_title>
          <% true -> %>
            <.title
              :if={col.role == :title}
              ctx={@ctx}
              col={col}
              id={@id}
              row={@row}
              entry={@entry}
              link={@link}
              click={@click}
            /><.content
              :if={col.role != :title}
              ctx={@ctx}
              col={col}
              id={@id}
              row_key={@row_key}
              row={@row}
              saved={@entry.row}
            />
        <% end %>
      </.table_cell>
      <.table_cell
        :if={@ctx.action != []}
        role="cell"
        class={
          cn([
            cell(@ctx),
            @entry.pinned && tint(@ctx),
            "w-0 text-end sm:pe-4 max-sm:order-3 max-sm:w-auto max-sm:p-0"
          ])
        }
      >
        {render_slot(@ctx.action, @row)}
      </.table_cell>
    </.table_row>
    <.table_row
      :if={@open}
      id={"#{@id}-detail"}
      role="row"
      data-detail
      class="bg-muted/30 hover:bg-muted/30 max-sm:block max-sm:rounded-xl max-sm:border"
    >
      <.table_cell role="cell" colspan={@ctx.colspan} class="p-4 whitespace-normal max-sm:block">
        {render_slot(@ctx.detail, @row)}
      </.table_cell>
    </.table_row>
    """
  end

  # The content of the title cell: a link, a button, a field or the text.
  attr :ctx, :map, required: true
  attr :col, :map, required: true
  attr :id, :string, required: true
  attr :row, :any, required: true
  attr :entry, :map, required: true
  attr :link, :any, required: true
  attr :click, :any, required: true

  defp title(assigns) do
    ~H"""
    <%= cond do %>
      <% @col[:editable] -> %>
        <.content
          ctx={@ctx}
          col={@col}
          id={@id}
          row_key={@entry.key}
          row={@row}
          saved={@entry.row}
        />
      <% @link != nil -> %>
        <.link navigate={@link} class={control()}>
          {render_slot(@col, @row)}
        </.link>
      <% @click != nil -> %>
        <button
          type="button"
          phx-click={@click}
          phx-target={@ctx.target}
          class={control()}
        >
          {render_slot(@col, @row)}
        </button>
      <% true -> %>
        {render_slot(@col, @row)}
    <% end %>
    """
  end

  # The title cell of a tree, or of a pinned row: what stands before the name is not
  # part of it, so the name has an element of its own.
  attr :ctx, :map, required: true
  attr :entry, :map, required: true
  attr :pinned, :any, required: true
  slot :inner_block, required: true

  defp branch_title(assigns) do
    %{ctx: ctx, entry: entry} = assigns
    open = ctx.on_branch == nil or TableQuery.branch_open?(ctx.query, entry.key)

    assigns =
      assign(assigns,
        open: open,
        first: not ctx.order and not ctx.selectable and ctx.detail == []
      )

    ~H"""
    <span
      :for={at <- guides(@ctx, @entry)}
      aria-hidden="true"
      data-slot="data-table-guide"
      style={"--at:#{at}"}
      class={[
        "absolute inset-y-0 w-px bg-border max-sm:hidden",
        if(@first,
          do: "start-[calc(var(--density)*(var(--at)*5+7))]",
          else: "start-[calc(var(--density)*(var(--at)*5+5))]"
        )
      ]}
    ></span>
    <div class={[
      "flex min-w-0 items-center gap-1",
      @entry.depth > 0 && "sm:ps-[calc(var(--density)*var(--depth)*5)]"
    ]}>
      <span :if={@entry.pinned} class="sr-only">{dgettext("moja_ui", "Pinned")}</span>
      <span :if={@entry.depth > 0} class="sr-only">
        {dgettext("moja_ui", "Level %{level}", level: @entry.depth + 1)}
      </span>
      <button
        :if={@entry.kids != [] and @ctx.on_branch != nil}
        type="button"
        id={"#{@entry.id}-branch"}
        aria-label={dgettext("moja_ui", "Rows under")}
        aria-labelledby={"#{@entry.id}-branch #{@entry.id}-title"}
        aria-expanded={to_string(@open)}
        phx-click={@ctx.on_branch}
        phx-target={@ctx.target}
        phx-value-id={@entry.key}
        class={toggle_class()}
      >
        <.chevron open={@open} />
      </button>
      <span
        :if={@ctx.tree and @ctx.on_branch != nil and @entry.kids == []}
        aria-hidden="true"
        class="size-6 shrink-0 max-sm:hidden"
      ></span>
      <div id={"#{@entry.id}-title"} class="min-w-0 truncate max-sm:whitespace-normal">
        {render_slot(@inner_block)}
      </div>
      <svg
        :if={@entry.pinned}
        data-slot="data-table-pin"
        aria-hidden="true"
        viewBox="0 0 24 24"
        class="ms-1 size-3.5 shrink-0 text-muted-foreground"
        fill="none"
        stroke="currentColor"
        stroke-width="2"
        stroke-linecap="round"
        stroke-linejoin="round"
      >
        <path d="M12 17v5M9 10.8a2 2 0 0 1-1.1 1.7l-1.8 1A2 2 0 0 0 5 15.2V16a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-.8a2 2 0 0 0-1.1-1.7l-1.8-1a2 2 0 0 1-1.1-1.7V7a1 1 0 0 1 1-1 2 2 0 0 0 0-4H8a2 2 0 0 0 0 4 1 1 0 0 1 1 1z" />
      </svg>
    </div>
    """
  end

  defp guides(%{guides: true}, %{depth: depth}) when depth > 0, do: Enum.to_list(0..(depth - 1))
  defp guides(_ctx, _entry), do: []

  defp toggle_class,
    do:
      "relative z-1 inline-flex size-6 shrink-0 items-center justify-center rounded-sm text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground max-sm:size-8"

  attr :open, :boolean, required: true

  defp chevron(assigns) do
    ~H"""
    <.icon
      name="chevron-right"
      class={[
        "transition-transform duration-(--motion-base) ease-enter",
        if(@open, do: "rotate-90", else: "rtl:rotate-180")
      ]}
    />
    """
  end

  attr :ctx, :map, required: true
  attr :group, :map, required: true

  defp group_row(%{ctx: ctx, group: group} = assigns) do
    chosen =
      if ctx.selectable,
        do: Enum.count(group.leaves, &TableQuery.selected?(ctx.query, &1)),
        else: 0

    # the heading takes the columns before the first subtotal, and at least one
    lead = max(Enum.find_index(ctx.cols, & &1[:subtotal]) || length(ctx.cols), 1)

    assigns =
      assign(assigns,
        chosen: chosen,
        lead: lead + if(ctx.detail != [], do: 1, else: 0),
        rest: Enum.drop(ctx.cols, lead),
        fill: [
          cell(ctx),
          tint(ctx),
          (ctx.sticky and ctx.group_sticky) && ["sm:sticky sm:z-4", under_head(ctx)]
        ]
      )

    ~H"""
    <.table_row
      id={"#{@group.id}-head"}
      role="row"
      data-group
      class="hover:bg-transparent max-sm:flex max-sm:flex-wrap max-sm:items-center max-sm:gap-x-3 max-sm:gap-y-1 max-sm:border-0 max-sm:px-1 max-sm:pt-3 has-aria-expanded:bg-transparent"
    >
      <.table_cell :if={@ctx.order} role="cell" class={cn([@fill, "max-sm:hidden"])}>
        {""}
      </.table_cell>
      <.table_cell
        :if={@ctx.selectable}
        role="cell"
        class={cn([@fill, "w-10 sm:ps-4 max-sm:w-auto max-sm:p-0"])}
      >
        <span class="flex items-center">
          <.checkbox
            id={"#{@group.id}-select"}
            checked={@chosen > 0 and @chosen == length(@group.leaves)}
            indeterminate={@chosen > 0 and @chosen < length(@group.leaves)}
            hidden_input={false}
            aria-label={dgettext("moja_ui", "Select group")}
            aria-labelledby={"#{@group.id}-select #{@group.id}-title"}
            phx-click={@ctx.on_select}
            phx-target={@ctx.target}
            phx-value-ids={Phoenix.json_library().encode!(@group.leaves)}
          />
        </span>
      </.table_cell>
      <.table_head
        role="rowheader"
        scope="rowgroup"
        colspan={@lead}
        class={cn(["h-auto p-2 text-start sm:first:ps-4 max-sm:flex-1 max-sm:p-0", @fill])}
      >
        <span class="flex items-center gap-1">
          <button
            :if={@ctx.on_group}
            type="button"
            id={"#{@group.id}-toggle"}
            aria-label={dgettext("moja_ui", "Rows of")}
            aria-labelledby={"#{@group.id}-toggle #{@group.id}-title"}
            aria-expanded={to_string(@group.open)}
            phx-click={@ctx.on_group}
            phx-target={@ctx.target}
            phx-value-group={@group.key}
            class={["-ms-1", toggle_class()]}
          >
            <.chevron open={@group.open} />
          </button>
          <span id={"#{@group.id}-title"} class="min-w-0 truncate">
            {if @ctx.group == [],
              do: @group.key,
              else:
                render_slot(@ctx.group, %{key: @group.value, count: @group.count, rows: @group.rows})}
          </span>
          <span :if={@group.count} class="ms-1 font-normal text-muted-foreground tabular-nums">
            <span aria-hidden="true">{@group.count}</span>
            <span class="sr-only">
              {dngettext("moja_ui", "1 row", "%{count} rows", @group.count, count: @group.count)}
            </span>
          </span>
        </span>
      </.table_head>
      <.table_cell
        :for={col <- @rest}
        role="cell"
        class={
          cn([
            "font-medium sm:last:pe-4",
            @fill,
            align(col[:align]),
            col[:align] == "end" && "tabular-nums",
            "max-sm:flex max-sm:basis-full max-sm:justify-between max-sm:gap-4 max-sm:p-0 max-sm:text-start",
            !col[:subtotal] && "max-sm:hidden"
          ])
        }
      >
        <span :if={col[:subtotal]} class="font-normal text-muted-foreground sm:hidden">
          {col.label}
        </span>
        <span :if={col[:subtotal]}>{subtotal(col.subtotal, @group)}</span>
      </.table_cell>
      <.table_cell :if={@ctx.action != []} role="cell" class={cn([@fill, "max-sm:hidden"])}>
        {""}
      </.table_cell>
    </.table_row>
    """
  end

  defp subtotal(sum, group) when is_function(sum, 1), do: sum.(group.rows)
  defp subtotal(sum, group) when is_function(sum, 2), do: sum.(group.rows, group.value)

  # A cell: its content, or a button that turns into a field. Both stand in one place,
  # so opening moves nothing. The hook opens it (`data-editing`, which a patch keeps),
  # so no typed letter waits for the server.
  attr :ctx, :map, required: true
  attr :col, :map, required: true
  attr :id, :string, required: true
  attr :row_key, :any, required: true
  attr :row, :any, required: true
  attr :saved, :any, required: true

  defp content(%{ctx: ctx, col: col, saved: saved} = assigns) do
    case editor(col, saved) do
      nil ->
        ~H"{render_slot(@col, @row)}"

      kind ->
        was = col |> raw(saved) |> field_text()
        drafts = Map.get(ctx.query.drafts, assigns.row_key, %{})
        refused = ctx.query.refused[{assigns.row_key, col.key}]

        text =
          case {refused, drafts} do
            {{text, _message}, _} -> text
            {nil, drafts} when is_map_key(drafts, col.key) -> field_text(drafts[col.key])
            _ -> was
          end

        assigns
        |> assign(:kind, kind)
        |> assign(:was, was)
        |> assign(:text, text)
        |> assign(:message, refused && elem(refused, 1))
        |> assign(:unsaved, refused == nil and is_map_key(drafts, col.key))
        |> assign(:cell_id, "#{assigns.id}-#{col.dom}")
        |> assign(:names, "#{ctx.id}-col-#{col.dom} #{assigns.id}-title")
        |> edit_cell()
    end
  end

  defp edit_cell(%{kind: "switch"} = assigns) do
    ~H"""
    <span class="inline-flex items-center gap-2 align-middle">
      <.switch
        id={"#{@cell_id}-input"}
        size="sm"
        checked={@text == "true"}
        hidden_input={false}
        aria-labelledby={@names}
        aria-invalid={@message && "true"}
        aria-describedby={@message && "#{@cell_id}-message"}
        data-edit-switch
        phx-click={@ctx.on_edit}
        phx-target={@ctx.target}
        phx-value-id={@row_key}
        phx-value-column={@col.key}
        phx-value-was={@was}
      />
      <.unsaved_dot :if={@unsaved} />
    </span>
    <.message :if={@message} id={@cell_id} text={@message} />
    """
  end

  defp edit_cell(assigns) do
    ~H"""
    <div
      id={@cell_id}
      phx-mounted={JS.ignore_attributes("data-editing")}
      data-edit-cell
      data-id={@row_key}
      data-column={@col.key}
      data-text={@text}
      data-was={@was}
      data-invalid={@message && "true"}
      class={
        [
          "group/edit grid items-center *:[grid-area:1/1]",
          # the text stands under its heading, and the room of the field round it
          if(@col.role == :title, do: "-mx-2", else: "-me-2 sm:-ms-2")
        ]
      }
    >
      <button
        type="button"
        id={"#{@cell_id}-open"}
        data-edit-open
        aria-labelledby={"#{@names} #{@cell_id}-open"}
        class={[
          "flex min-h-8 min-w-0 items-center gap-1.5 rounded-sm border border-transparent px-2 text-start transition-colors hover:border-input hover:bg-background group-data-editing/edit:invisible group-data-invalid/edit:invisible",
          @col.role != :title && "max-sm:justify-end",
          @col[:align] == "end" && "justify-end"
        ]}
      >
        <.unsaved_dot :if={@unsaved} />
        <span class="min-w-0 truncate">{render_slot(@col, @row)}</span>
        <.icon
          :if={@kind == "select"}
          name="chevron-down"
          class="size-3.5 text-muted-foreground"
        />
      </button>
      <.native_select
        :if={@kind == "select"}
        id={"#{@cell_id}-input"}
        size="sm"
        options={@col[:options] || []}
        value={@text}
        tabindex={if @message, do: "0", else: "-1"}
        data-edit-input
        aria-labelledby={@names}
        aria-invalid={@message && "true"}
        aria-describedby={@message && "#{@cell_id}-message"}
        wrapper_class="invisible w-full group-data-editing/edit:visible group-data-invalid/edit:visible"
      />
      <.input
        :if={@kind != "select"}
        id={"#{@cell_id}-input"}
        value={@text}
        size="sm"
        autocomplete="off"
        inputmode={if @kind == "number", do: "decimal"}
        tabindex={if @message, do: "0", else: "-1"}
        data-edit-input
        aria-labelledby={@names}
        aria-invalid={@message && "true"}
        aria-describedby={@message && "#{@cell_id}-message"}
        class={[
          "invisible bg-background px-2 group-data-editing/edit:visible group-data-invalid/edit:visible",
          if(@kind == "number", do: "sm:min-w-20", else: "sm:min-w-36"),
          @col[:align] == "end" && "text-end"
        ]}
      />
    </div>
    <.message :if={@message} id={@cell_id} text={@message} />
    """
  end

  attr :id, :string, required: true
  attr :text, :string, required: true

  defp message(assigns) do
    ~H"""
    <p id={"#{@id}-message"} role="alert" class="mt-1 text-xs whitespace-normal text-destructive">
      {@text}
    </p>
    """
  end

  defp unsaved_dot(assigns) do
    ~H"""
    <span class="inline-flex shrink-0">
      <span aria-hidden="true" class="size-1.5 rounded-full bg-warning"></span>
      <span class="sr-only">{dgettext("moja_ui", "Not saved")}</span>
    </span>
    """
  end

  attr :ctx, :map, required: true
  attr :id, :string, required: true
  attr :cols, :list, required: true
  attr :lead, :integer, required: true

  defp filter_row(assigns) do
    ~H"""
    <.table_row
      role="row"
      data-slot="data-table-filter-row"
      aria-rowindex={@ctx.windowed && "2"}
      class="hover:bg-transparent max-sm:grid max-sm:grid-cols-2 max-sm:gap-2 max-sm:border-0 max-sm:pb-3"
    >
      <.table_cell
        :if={@lead > 0}
        role="cell"
        colspan={@lead}
        class={cn([filter_cell(@ctx), "max-sm:hidden"])}
      >
        {""}
      </.table_cell>
      <.table_cell
        :for={col <- @cols}
        role="cell"
        class={
          cn([
            "sm:first:ps-4 sm:last:pe-4",
            filter_cell(@ctx),
            col[:pinned] && ["sm:sticky sm:start-0 sm:z-20", surface(@ctx.variant)],
            "max-sm:p-0",
            !col[:filter] && "max-sm:hidden"
          ])
        }
      >
        <span
          :if={col[:filter]}
          aria-hidden="true"
          class="mb-1 block text-xs text-muted-foreground sm:hidden"
        >
          {col.label}
        </span>
        <.input
          :if={col[:filter] == "text"}
          id={"#{@id}-filter-#{col.dom}"}
          form={"#{@id}-filter"}
          name={"filter[#{col.key}][has]"}
          value={filter_value(@ctx.query, col.key)}
          size="sm"
          autocomplete="off"
          phx-debounce="200"
          placeholder={dgettext("moja_ui", "Filter…")}
          aria-label={dgettext("moja_ui", "Filter %{column}", column: col.label)}
          class="min-w-20 font-normal"
        />
        <.native_select
          :if={is_list(col[:filter])}
          id={"#{@id}-filter-#{col.dom}"}
          form={"#{@id}-filter"}
          name={"filter[#{col.key}][is]"}
          value={filter_value(@ctx.query, col.key)}
          options={col.filter}
          prompt={dgettext("moja_ui", "All")}
          size="sm"
          aria-label={dgettext("moja_ui", "Filter %{column}", column: col.label)}
          wrapper_class="w-full"
        />
      </.table_cell>
      <.table_cell
        :if={@ctx.action != []}
        role="cell"
        class={cn([filter_cell(@ctx), "max-sm:hidden"])}
      >
        {""}
      </.table_cell>
    </.table_row>
    """
  end

  defp filter_value(query, key) do
    case query.filters do
      %{^key => {_how, value}} -> value
      _ -> nil
    end
  end

  defp filter_cell(ctx) do
    [
      "h-12 py-1",
      ctx.sticky &&
        [
          "sm:sticky sm:z-10 sm:shadow-[inset_0_-1px_0_var(--border)]",
          if(ctx.size == "sm", do: "sm:top-8", else: "sm:top-10"),
          surface(ctx.variant)
        ]
    ]
  end

  attr :id, :string, required: true
  attr :columns, :list, required: true
  attr :size, :string, required: true
  attr :striped, :boolean, required: true
  attr :lines, :string, required: true
  attr :on_view, :any, required: true
  attr :target, :any, required: true
  attr :class, :any, required: true

  # A `<details>`, so it opens without the server. The hook closes it on Escape and on
  # a press outside.
  defp view_menu(assigns) do
    layout = for {col, shown?} <- assigns.columns, do: {col.key, shown?}

    assigns =
      assign(assigns,
        layout: layout,
        count: length(layout),
        send: %{"phx-click" => assigns.on_view, "phx-target" => assigns.target}
      )

    ~H"""
    <details
      id={@id}
      data-slot="data-table-view"
      phx-mounted={JS.ignore_attributes("open")}
      class={["group/view sm:relative", @class]}
    >
      <summary
        id={"#{@id}-button"}
        class="inline-flex h-8 cursor-pointer list-none items-center gap-1.5 rounded-md border bg-background px-3 text-sm font-medium shadow-xs transition-colors select-none hover:bg-accent hover:text-accent-foreground dark:border-input dark:bg-input/30 [&::-webkit-details-marker]:hidden"
      >
        <.icon name="columns-3" />
        {dgettext("moja_ui", "Table view")}
      </summary>
      <div
        role="group"
        aria-labelledby={"#{@id}-button"}
        class="absolute end-0 top-full z-30 mt-1 w-72 max-w-[calc(100vw-2rem)] rounded-md border bg-popover p-3 text-sm text-popover-foreground shadow-md group-open/view:animate-enter"
      >
        <p id={"#{@id}-columns"} class="mb-1 text-xs font-medium text-muted-foreground">
          {dgettext("moja_ui", "Columns")}
        </p>
        <ul aria-labelledby={"#{@id}-columns"} class="max-h-64 overflow-y-auto">
          <li
            :for={{{col, shown?}, index} <- Enum.with_index(@columns)}
            :key={col.key}
            class="flex h-8 items-center gap-1"
          >
            <label class="flex min-w-0 flex-1 items-center gap-2 ps-1">
              <.checkbox
                id={"#{@id}-show-#{col.dom}"}
                checked={shown?}
                disabled={col[:always] == true or (shown? and Enum.count(@layout, &elem(&1, 1)) == 1)}
                hidden_input={false}
                phx-value-columns={show(@layout, index, not shown?)}
                {@send}
              />
              <span class="truncate">{col.label}</span>
            </label>
            <.button
              :for={{step, icon} <- [{-1, "chevron-up"}, {1, "chevron-down"}]}
              id={"#{@id}-#{icon}-#{col.dom}"}
              variant="ghost"
              size="icon-sm"
              class="size-7"
              label={move_text(step, col.label)}
              data-place={
                dgettext("moja_ui", "%{column}: place %{place} of %{count}",
                  column: col.label,
                  place: index + 1,
                  count: @count
                )
              }
              aria-disabled={(index + step) not in 0..(@count - 1) && "true"}
              phx-click={(index + step) in 0..(@count - 1) && @on_view}
              phx-target={@target}
              phx-value-columns={move(@layout, index, step)}
            >
              <.icon name={icon} />
            </.button>
          </li>
        </ul>
        <div class="mt-3 grid gap-2 border-t pt-3">
          <.choice
            id={"#{@id}-size"}
            label={dgettext("moja_ui", "Row height")}
            name="size"
            value={@size}
            options={[
              {dgettext("moja_ui", "Default"), "default"},
              {dgettext("moja_ui", "Compact"), "sm"}
            ]}
            send={@send}
          />
          <.choice
            id={"#{@id}-lines"}
            label={dgettext("moja_ui", "Lines")}
            name="lines"
            value={@lines}
            options={[
              {dgettext("moja_ui", "Rows"), "rows"},
              {dgettext("moja_ui", "Cells"), "cells"},
              {dgettext("moja_ui", "None"), "none"}
            ]}
            send={@send}
          />
          <label class="flex h-7 items-center justify-between gap-2">
            {dgettext("moja_ui", "Stripes")}
            <.switch
              id={"#{@id}-striped"}
              size="sm"
              checked={@striped}
              hidden_input={false}
              phx-value-striped={to_string(not @striped)}
              {@send}
            />
          </label>
        </div>
        <.button
          id={"#{@id}-reset"}
          variant="ghost"
          size="sm"
          class="mt-2 w-full"
          phx-value-reset="true"
          {@send}
        >
          {dgettext("moja_ui", "Reset")}
        </.button>
      </div>
    </details>
    """
  end

  attr :id, :string, required: true
  attr :table, :string, required: true
  attr :formats, :list, required: true
  attr :total, :any, required: true
  attr :selected, :integer, required: true
  attr :on_export, :any, required: true
  attr :target, :any, required: true
  attr :class, :any, required: true

  # The same `<details>` as the view; on a phone both open under the whole toolbar, or they
  # would go past the edge of the screen. The hook closes it when a file is chosen; the button
  # turns until the server has answered.
  defp export_menu(assigns) do
    ~H"""
    <details
      id={@id}
      data-slot="data-table-export"
      phx-mounted={JS.ignore_attributes("open")}
      class={["group/export sm:relative", @class]}
    >
      <summary
        id={"#{@id}-button"}
        class="inline-flex h-8 cursor-pointer list-none items-center gap-1.5 rounded-md border bg-background px-3 text-sm font-medium shadow-xs transition-colors select-none hover:bg-accent hover:text-accent-foreground dark:border-input dark:bg-input/30 [&::-webkit-details-marker]:hidden"
      >
        <span class="grid *:[grid-area:1/1]">
          <.icon
            name="download"
            class="transition-[opacity,translate] group-has-[.phx-click-loading]/export:translate-y-1 group-has-[.phx-click-loading]/export:opacity-0 motion-reduce:transition-none"
          />
          <.icon
            name="loader-circle"
            class="opacity-0 transition-opacity group-has-[.phx-click-loading]/export:animate-spin group-has-[.phx-click-loading]/export:opacity-100 motion-reduce:animate-none"
          />
        </span>
        {dgettext("moja_ui", "Export")}
      </summary>
      <div
        role="group"
        aria-labelledby={"#{@id}-button"}
        class="absolute end-0 top-full z-30 mt-1 grid w-60 max-w-[calc(100vw-2rem)] gap-2 rounded-md border bg-popover p-3 text-sm text-popover-foreground shadow-md group-open/export:animate-enter"
      >
        <div
          :for={rows <- if(@selected > 0, do: ~w(selected all), else: ~w(all))}
          role="group"
          aria-labelledby={"#{@id}-#{rows}"}
          class="grid gap-1.5 not-first:border-t not-first:pt-2"
        >
          <p
            id={"#{@id}-#{rows}"}
            class="flex justify-between gap-2 text-xs font-medium text-muted-foreground"
          >
            {if rows == "all",
              do: dgettext("moja_ui", "All rows"),
              else: dgettext("moja_ui", "Selected rows")}
            <span :if={rows == "selected" or @total} class="tabular-nums">
              {if rows == "all", do: @total, else: @selected}
            </span>
          </p>
          <div class="flex gap-2">
            <.button
              :for={format <- @formats}
              id={"#{@id}-#{rows}-#{format}"}
              variant="outline"
              size="sm"
              class="flex-1"
              data-export
              aria-describedby={"#{@id}-#{rows}"}
              phx-click={@on_export}
              phx-target={@target}
              phx-value-table={@table}
              phx-value-format={format}
              phx-value-rows={rows}
            >
              <.icon name={if format == "csv", do: "file-text", else: "file-spreadsheet"} />
              {if format == "csv", do: "CSV", else: "Excel"}
            </.button>
          </div>
        </div>
      </div>
    </details>
    """
  end

  defp move_text(-1, column), do: dgettext("moja_ui", "Move %{column} earlier", column: column)
  defp move_text(1, column), do: dgettext("moja_ui", "Move %{column} later", column: column)

  # The columns as they would be after the press.
  defp show(layout, index, shown?) do
    layout
    |> List.update_at(index, fn {key, _} -> {key, shown?} end)
    |> TableQuery.columns_text()
  end

  defp move(layout, index, step) do
    if (index + step) in 0..(length(layout) - 1)//1 do
      {one, rest} = List.pop_at(layout, index)
      rest |> List.insert_at(index + step, one) |> TableQuery.columns_text()
    end
  end

  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :name, :string, required: true
  attr :value, :string, required: true
  attr :options, :list, required: true
  attr :send, :map, required: true

  defp choice(assigns) do
    ~H"""
    <div role="group" aria-labelledby={@id} class="flex items-center justify-between gap-2">
      <span id={@id}>{@label}</span>
      <span class="flex gap-0.5 rounded-md bg-muted p-0.5">
        <button
          :for={{text, value} <- @options}
          type="button"
          id={"#{@id}-#{value}"}
          aria-pressed={to_string(@value == value)}
          class="h-6 rounded-sm px-2 text-xs font-medium text-muted-foreground transition-colors hover:text-foreground aria-pressed:bg-background aria-pressed:text-foreground aria-pressed:shadow-xs"
          {%{"phx-value-#{@name}" => value}}
          {@send}
        >
          {text}
        </button>
      </span>
    </div>
    """
  end

  # What a row's checkbox chooses: the row, or every row at the ends of its branch.
  defp choose(%{kids: [], key: key}), do: %{"phx-value-id" => key}
  defp choose(entry), do: %{"phx-value-ids" => Phoenix.json_library().encode!(entry.leaves)}

  defp depth_style(extra, depth) do
    {own, extra} = Map.pop(extra, :style)
    {text, extra} = Map.pop(extra, "style")

    style =
      [own || text, "--depth:#{depth}"] |> Enum.reject(&(&1 in [nil, false])) |> Enum.join(";")

    Map.put(extra, :style, style)
  end

  defp unsaved?(%{on_edit: nil}, _key), do: false

  defp unsaved?(%{query: query}, key),
    do:
      is_map_key(query.drafts, key) or Enum.any?(query.refused, fn {{id, _}, _} -> id == key end)

  # A line at the start of the row. A pinned cell is placed already.
  defp unsaved_row(ctx) do
    [
      "sm:[&>td:first-child]:before:absolute sm:[&>td:first-child]:before:inset-y-0 sm:[&>td:first-child]:before:start-0 sm:[&>td:first-child]:before:w-0.5 sm:[&>td:first-child]:before:bg-primary sm:[&>td:first-child]:before:content-['']",
      not (not ctx.order and not ctx.selectable and ctx.detail == [] and
             hd(ctx.cols)[:pinned] == true) &&
        "sm:[&>td:first-child]:relative",
      "max-sm:border-s-2 max-sm:border-s-primary"
    ]
  end

  # The row with its drafts, so that the cells show what was typed.
  defp draft_row(%{on_edit: nil}, _key, row), do: row

  defp draft_row(ctx, key, row) do
    for {column, value} <- Map.get(ctx.query.drafts, key, %{}), reduce: row do
      row ->
        col = Enum.find(ctx.cols, &(&1.key == column))
        field = if is_atom(col[:field]) and col[:field] != nil, do: col.field, else: column
        TableQuery.put_value(row, field, value)
    end
  end

  defp editor(col, row) do
    case col[:editable] do
      kind when is_function(kind, 1) -> kind.(row)
      kind -> kind
    end
  end

  defp raw(%{field: field}, row) when is_function(field, 1), do: field.(row)
  defp raw(%{field: field}, row) when field != nil, do: Map.get(row, field)
  defp raw(col, row), do: TableQuery.value(row, col.key)

  defp field_text(value) when is_float(value), do: :erlang.float_to_binary(value, [:short])
  defp field_text(value), do: to_string(value)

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

  # The link or the button of the title cell. Its `::after` covers the cell, so a
  # click anywhere in it opens the row without a second `phx-click` on the cell.
  defp control,
    do: "rounded-sm text-start underline-offset-4 after:absolute after:inset-0 hover:underline"

  # What a row needs to be drawn. `leaves` are the keys that its checkbox chooses:
  # its own, or those of the rows at the ends of its branch.
  defp entry(build, row, depth \\ 0, under \\ []) do
    key = to_string(build.row_key.(row))
    id = if(build.row_id, do: build.row_id.(row), else: row_id(build.id, key))

    kids =
      for child <- build.children.(row), do: entry(build, child, depth + 1, [key | under])

    %{
      id: id,
      key: key,
      row: row,
      depth: depth,
      under: under,
      kids: kids,
      leaves: if(kids == [], do: [key], else: Enum.flat_map(kids, & &1.leaves)),
      enter: false,
      pinned: nil,
      number: nil,
      mark: nil
    }
  end

  # What the query says about one row. It stands in the entry for `same_rows?/1`: a row is
  # drawn again when its entry is another one.
  defp mark(entry, nil), do: entry

  defp mark(entry, query) do
    refused = for {{key, column}, value} <- query.refused, key == entry.key, do: {column, value}

    %{
      entry
      | mark:
          {Enum.count(entry.leaves, &TableQuery.selected?(query, &1)),
           TableQuery.expanded?(query, entry.key), query.drafts[entry.key], refused}
    }
  end

  # Whether a row whose entry is the same looks the same too. LiveView compares the entries
  # and leaves out such a row, on the server, on the wire and in the browser; but it only
  # does so when nothing else that a row reads has changed, and `ctx` is made anew each time.
  # A row reads the columns, the attributes, and of the query what is left here.
  @entry_reads [:selected, :expanded, :drafts, :refused]
  @not_in_a_row [:window, :window_moves, :page, :page_size, :sort_dir, :filters, :widths] ++
                  [:done, :undone]

  defp same_rows?(%{__changed__: %{} = changed} = assigns) do
    others = Map.drop(changed, [:rows, :query, :total, :more, :loading, :error])

    others == %{} and
      case changed do
        %{query: %TableQuery{} = before} -> for_rows(before) == for_rows(assigns.query)
        %{query: _} -> false
        %{} -> true
      end
  end

  defp same_rows?(_assigns), do: false

  defp for_rows(nil), do: nil

  defp for_rows(query) do
    query |> Map.drop(@entry_reads ++ @not_in_a_row) |> Map.update!(:sort_by, &(&1 != nil))
  end

  defp put_row_ctx(assigns, same_rows) do
    assigns = assign(assigns, :row_ctx, assigns.ctx)

    if same_rows,
      do: %{assigns | __changed__: Map.delete(assigns.__changed__, :row_ctx)},
      else: assigns
  end

  defp stream_entry(id, row),
    do: %{
      id: id,
      key: nil,
      row: row,
      depth: 0,
      under: [],
      kids: [],
      leaves: [],
      enter: false,
      pinned: nil,
      number: nil,
      mark: nil
    }

  # The keys of the rows the table was given. Of a long list only when they are needed.
  defp given(%{children: nil}, build, query, rows) do
    if TableQuery.selected(query) == [],
      do: [],
      else: Enum.map(rows, &to_string(build.row_key.(&1)))
  end

  defp given(_assigns, build, _query, rows), do: Enum.flat_map(rows, &entry(build, &1).leaves)

  # What the box in the header shows: the rows of the page, or the whole list of a window.
  defp chosen(_windowed, nil, _keys, _info, _pinned), do: :none

  defp chosen(windowed, query, keys, info, pinned) do
    {count, all} =
      if windowed,
        do: {MapSet.size(query.selected), info.total + pinned},
        else: {Enum.count(keys, &TableQuery.selected?(query, &1)), length(keys)}

    cond do
      count == 0 -> :none
      count >= all -> :all
      true -> :some
    end
  end

  defp select_all_text(true), do: dgettext("moja_ui", "Select all rows")
  defp select_all_text(false), do: dgettext("moja_ui", "Select all on this page")

  defp head_rows(on_filter), do: if(on_filter, do: 2, else: 1)

  # The place of each row in the whole list, for a screen reader.
  defp number(false, pinned, entries, _info, _on_filter), do: {pinned, entries}

  defp number(true, pinned, entries, info, on_filter) do
    count = fn list, from ->
      for {entry, index} <- Enum.with_index(list, from), do: %{entry | number: index}
    end

    from = head_rows(on_filter) + 1
    top = Map.get(pinned, "top", [])
    middle = from + length(top)
    counted = %{"top" => count.(top, from)}
    bottom = count.(Map.get(pinned, "bottom", []), middle + info.total)

    pinned = if pinned == %{}, do: pinned, else: Map.put(counted, "bottom", bottom)
    {pinned, count.(entries, middle + info.offset)}
  end

  # What the hook reads from the body of the rows: where they stand in the whole list.
  # A tree and a group count only their own rows.
  defp list_attrs(%{ordered: false, windowed: false}, _query, _info, _count), do: %{}

  defp list_attrs(assigns, query, info, count) do
    flat = info != nil and assigns.group_by == nil
    place = %{"data-base": flat && info.offset, "data-total": flat && info.total}

    if assigns.windowed do
      {at, _size} = query.window

      Map.merge(place, %{
        "data-window": true,
        "data-count": count,
        "data-at": at,
        "data-moves": query.window_moves
      })
    else
      place
    end
  end

  defp children_reader(nil, _query, _value), do: fn _row -> [] end

  defp children_reader(children, query, value) do
    read = if is_function(children, 1), do: children, else: &Map.get(&1, children)

    fn row ->
      if query, do: TableQuery.order(query, read.(row) || [], value), else: read.(row) || []
    end
  end

  # A row and the open rows under it, in the order in which they stand.
  defp flatten(%{kids: []} = entry, _query, _on_branch), do: [entry]

  defp flatten(entry, query, on_branch) do
    if on_branch == nil or TableQuery.branch_open?(query, entry.key) do
      enter = query != nil and query.entered == {:branch, entry.key}

      [
        entry
        | Enum.flat_map(
            entry.kids,
            &flatten(%{&1 | enter: enter or entry.enter}, query, on_branch)
          )
      ]
    else
      [entry]
    end
  end

  defp parents(%{kids: []}), do: []
  defp parents(entry), do: [entry.key | Enum.flat_map(entry.kids, &parents/1)]

  # Whether the button in the first heading opens everything (or closes it); `nil` for none.
  defp open_all(%{on_branch: event}, query, _entries, [_ | _] = parents) when event != nil,
    do: not Enum.all?(parents, &TableQuery.branch_open?(query, &1))

  defp open_all(%{on_group: event, group_by: group_by}, query, [_ | _] = entries, _parents)
       when event != nil and group_by != nil do
    read = group_reader(group_by)
    not Enum.all?(entries, &TableQuery.group_open?(query, group_key(read.(&1.row))))
  end

  defp open_all(_assigns, _query, _entries, _parents), do: nil

  defp group_reader(group_by) when is_function(group_by, 1), do: group_by
  defp group_reader(group_by), do: &Map.get(&1, group_by)

  defp group_key(nil), do: ""
  defp group_key(key), do: to_string(key)

  # The bodies of a table with groups or pinned rows. `all` is every row, or `nil`
  # when only one page was given.
  defp sections(assigns, all, entries, pinned, query, build) do
    place = fn place ->
      for list <- [pinned[place]], list not in [nil, []] do
        %{
          id: "#{assigns.id}-pinned-#{place}",
          group: nil,
          pinned: place,
          entries: Enum.flat_map(list, &flatten(&1, query, assigns.on_branch)),
          last: false
        }
      end
    end

    middle =
      cond do
        assigns.group_by ->
          group_sections(assigns, all, entries, query, build)

        entries == [] ->
          []

        true ->
          [%{id: "#{assigns.id}-rows", group: nil, pinned: nil, entries: entries, last: false}]
      end

    sections = place.("top") ++ middle ++ place.("bottom")
    List.update_at(sections, -1, &%{&1 | last: true})
  end

  defp group_sections(assigns, all, entries, query, build) do
    read = group_reader(assigns.group_by)
    rows_of = if all, do: Enum.group_by(all, read), else: %{}

    # the rows under a row stay in its group
    chunks =
      Enum.chunk_while(
        entries,
        nil,
        fn
          %{depth: 0} = entry, nil -> {:cont, {read.(entry.row), [entry]}}
          %{depth: 0} = entry, {key, list} -> next_group(entry, read.(entry.row), key, list)
          entry, {key, list} -> {:cont, {key, [entry | list]}}
        end,
        fn
          nil -> {:cont, nil}
          {key, list} -> {:cont, {key, Enum.reverse(list)}, nil}
        end
      )

    for {value, list} <- chunks do
      key = group_key(value)
      tops = for %{depth: 0} = entry <- list, do: entry
      rows = Map.get(rows_of, value) || Enum.map(tops, & &1.row)
      open = assigns.on_group == nil or TableQuery.group_open?(query, key)
      enter = open and query != nil and query.entered == {:group, key}

      count =
        cond do
          assigns.group_count -> assigns.group_count.(value)
          all -> length(rows)
          assigns.total -> nil
          true -> length(rows)
        end

      leaves =
        if all,
          do: Enum.flat_map(rows, &entry(build, &1).leaves),
          else: Enum.flat_map(tops, & &1.leaves)

      %{
        id: "#{assigns.id}-group-#{dom(key)}",
        pinned: nil,
        last: false,
        entries:
          if(open, do: for(entry <- list, do: %{entry | enter: enter or entry.enter}), else: []),
        group: %{
          id: "#{assigns.id}-group-#{dom(key)}",
          key: key,
          value: value,
          rows: rows,
          count: count,
          open: open,
          leaves: leaves
        }
      }
    end
  end

  defp next_group(entry, key, key, list), do: {:cont, {key, [entry | list]}}

  defp next_group(entry, other, key, list),
    do: {:cont, {key, Enum.reverse(list)}, {other, [entry]}}

  defp split_pinned(rows, row_pinned, query, row_key) do
    if row_pinned == nil and (query == nil or query.pins == %{}) do
      {%{}, rows}
    else
      place = fn row ->
        own = if row_pinned, do: row_pinned.(row)
        own = own || (query && TableQuery.pinned(query, row_key.(row)))
        if own, do: to_string(own)
      end

      {pinned, rest} =
        rows |> Enum.map(&{place.(&1), &1}) |> Enum.split_with(&(elem(&1, 0) in ~w(top bottom)))

      {Enum.group_by(pinned, &elem(&1, 0), &elem(&1, 1)), Enum.map(rest, &elem(&1, 1))}
    end
  end

  # Every column with a key and a text that can be part of an id.
  defp with_keys(cols) do
    for {col, index} <- Enum.with_index(cols, 1) do
      key = col[:key] || col[:sort_key] || to_string(index)
      Map.merge(col, %{key: key, dom: dom(key)})
    end
  end

  # The columns that show, as the person ordered them. A pinned one stays first.
  defp arrange(cols, %{columns: [_ | _]} = query) do
    by_key = Map.new(cols, &{&1.key, &1})

    shown =
      for {key, shown?} <- TableQuery.arrange(query, Enum.map(cols, & &1.key)),
          col = by_key[key],
          shown? or col[:always],
          do: col

    case Enum.split_with(shown, & &1[:pinned]) do
      {[], []} -> Enum.take(cols, 1)
      {pinned, rest} -> pinned ++ rest
    end
  end

  defp arrange(cols, _query), do: cols

  # The same for the "Table view" button: every column, with whether it shows.
  defp view_columns(cols, nil), do: Enum.map(cols, &{&1, true})

  defp view_columns(cols, query) do
    by_key = Map.new(cols, &{&1.key, &1})

    for {key, shown?} <- TableQuery.arrange(query, Enum.map(cols, & &1.key)),
        do: {by_key[key], shown? or by_key[key][:always] == true}
  end

  # What a person chose comes before the attributes of the table.
  defp look(assigns, nil), do: assigns

  defp look(assigns, query) do
    assign(assigns,
      size: query.size || assigns.size,
      lines: query.lines || assigns.lines,
      striped: if(query.striped == nil, do: assigns.striped, else: query.striped)
    )
  end

  defp fields(cols),
    do: for(%{field: field} = col <- cols, field != nil, into: %{}, do: {col.key, field})

  defp unsaved(query) do
    refused = for {{id, _column}, _} <- query.refused, do: id
    query.drafts |> Map.keys() |> Enum.concat(refused) |> MapSet.new()
  end

  # The hook is there only for what needs it.
  defp hook(%{
         resizable: false,
         on_view: nil,
         on_export: nil,
         on_edit: nil,
         on_more: nil,
         on_window: nil,
         on_order: nil
       }),
       do: []

  defp hook(assigns) do
    widths = (assigns.query && assigns.query.widths) || %{}

    first =
      for %{width: width} = col <- assigns.col, width != nil, into: %{}, do: {col.key, width}

    %{
      # the full name: LiveView completes a `.Name` only where it stands in the markup
      "phx-hook" => "#{inspect(__MODULE__)}.DataTable",
      "data-edit" => encode(assigns.on_edit, assigns.target),
      "data-view" =>
        (assigns.resizable or assigns.columns_movable) && encode(assigns.on_view, assigns.target),
      "data-window" => encode(assigns.on_window, assigns.target),
      "data-order" => encode(assigns.on_order, assigns.target),
      "data-columns" =>
        assigns.columns_movable &&
          TableQuery.columns_text(for {col, shown?} <- assigns.all_cols, do: {col.key, shown?}),
      "data-resizable" => assigns.on_window != nil and assigns.resizable,
      "data-widths" =>
        (assigns.resizable or assigns.on_window != nil) &&
          Phoenix.json_library().encode!(Map.merge(first, widths))
    }
  end

  defp encode(nil, _target), do: nil
  defp encode(%JS{ops: ops}, _target), do: Phoenix.json_library().encode!(ops)
  defp encode(event, nil), do: encode(JS.push(event), nil)
  defp encode(event, target), do: encode(JS.push(event, target: target), nil)

  defp width(query, col), do: (query && query.widths[col.key]) || col[:width]
  defp width_style(query, col), do: if(width = width(query, col), do: "--w:#{width}px")

  defp dom(key), do: if(key =~ ~r/\A[\w-]+\z/, do: key, else: "#{:erlang.phash2(key)}")

  defp more_text("loading"), do: dgettext("moja_ui", "Loading more rows")
  defp more_text("end"), do: dgettext("moja_ui", "No more rows")
  defp more_text("error"), do: dgettext("moja_ui", "The next rows did not load.")
  defp more_text(_ready), do: nil

  defp unsaved_text(count),
    do: dngettext("moja_ui", "1 row not saved", "%{count} rows not saved", count, count: count)

  defp refused_text(count),
    do:
      dngettext("moja_ui", "1 value to correct", "%{count} values to correct", count,
        count: count
      )

  # How far under the top of the box a row stays, below the heading that stays.
  defp under_head(%{size: "sm", filters: true}), do: "sm:top-20"
  defp under_head(%{size: "sm"}), do: "sm:top-8"
  defp under_head(%{filters: true}), do: "sm:top-22"
  defp under_head(_ctx), do: "sm:top-10"

  defp pinned_place("top", ctx),
    do: ["sm:sticky sm:z-6 sm:shadow-[0_1px_0_var(--border)]", under_head(ctx)]

  defp pinned_place("bottom", _ctx),
    do: "sm:sticky sm:bottom-0 sm:z-6 sm:shadow-[0_-1px_0_var(--border)]"

  # A pinned row and the row of a group are tinted, and opaque: others go under them.
  defp tint(ctx) do
    if ctx.variant == "frame",
      do: "sm:bg-[color-mix(in_oklab,var(--muted)_60%,var(--card))]",
      else: "sm:bg-[color-mix(in_oklab,var(--muted)_60%,var(--background))]"
  end

  defp check_more(assigns, stream?) do
    cols = assigns.col

    cond do
      assigns.children != nil and stream? ->
        "a row of a stream has no `children`: a stream holds one element for each row"

      stream? and assigns.group_by != nil ->
        "a stream has no groups: the table cannot read its rows"

      stream? and (assigns.on_view != nil or assigns.on_edit != nil or assigns.row_pinned != nil) ->
        "a stream draws a row once, so it has no `on_view`, `on_edit` or pinned rows"

      stream? and (assigns.on_order != nil or assigns.on_window != nil) ->
        "a stream has no `on_order` or `on_window`: the table does not know where its rows stand"

      assigns.on_window != nil and
          (assigns.scroll_class == nil or assigns.query == nil or assigns.query.window == nil) ->
        "`on_window` needs a `scroll_class` and a `query` with a `:window`, as in `TableQuery.new(window: 40)`"

      assigns.on_window == nil and assigns.query != nil and assigns.query.window != nil ->
        "a `query` with a `:window` needs `on_window`, or the other rows are never reached"

      assigns.on_window != nil and
          (assigns.group_by != nil or assigns.children != nil or assigns.detail != []) ->
        "a window needs rows of one height, so it has no groups, `children` or `:detail`"

      assigns.columns_movable and assigns.on_view == nil ->
        "`columns_movable` needs `on_view`, which holds the order of the columns"

      assigns.query == nil and
          Enum.any?(
            [:on_group, :on_branch, :on_view, :on_filter, :on_edit],
            &(assigns[&1] != nil)
          ) ->
        "`on_group`, `on_branch`, `on_view`, `on_filter` and `on_edit` need a `query`, which holds their state"

      assigns.total != nil and assigns.group_by != nil and
          Enum.any?(cols, &is_function(&1[:subtotal], 1)) ->
        "with `total` the table sees one page, so a `subtotal` of its rows would be wrong: take the group's key as a second argument"

      Enum.any?(cols, & &1[:editable]) and assigns.on_edit == nil ->
        "an `editable` column needs `on_edit`"

      Enum.any?(cols, &(&1[:editable] && !(&1[:key] || &1[:sort_key]))) ->
        "an `editable` column needs a `key`, the name of its value in the row"

      assigns.more in ~w(ready error) and assigns.on_more == nil ->
        "`more` needs `on_more`, the event that brings the rows"

      true ->
        nil
    end
  end

  defp context(assigns) do
    %{
      query: assigns.query,
      selectable: assigns.selectable,
      on_select: assigns.on_select,
      target: assigns.target,
      row_click: assigns.row_click,
      row_link: assigns.row_link,
      row_attrs: assigns.row_attrs,
      cols: assigns.cols,
      action: assigns.action,
      detail: assigns.detail,
      on_expand: assigns.on_expand,
      colspan: assigns.colspan,
      variant: assigns.variant,
      size: assigns.size,
      lines: assigns.lines,
      striped: assigns.striped,
      sticky: assigns.scroll_class != nil,
      id: assigns.id,
      grouped: assigns.group_by != nil,
      fixed: assigns.fixed,
      windowed: assigns.windowed,
      order: assigns.ordered,
      tree: assigns.children != nil,
      guides: assigns.guides,
      on_branch: assigns.on_branch,
      on_group: assigns.on_group,
      group: assigns.group,
      group_sticky: assigns.group_sticky,
      filters: assigns.on_filter != nil,
      on_edit: assigns.on_edit
    }
  end

  # The strips above and below the panel of a frame.
  defp bar("frame"), do: "sm:px-3 sm:py-2"
  defp bar(_variant), do: nil

  # A cell that others scroll under needs a fill of its own.
  defp surface("frame"), do: "sm:bg-card"
  defp surface(_variant), do: "sm:bg-background"

  defp cell(ctx),
    do: [ctx.size == "sm" && "sm:py-1", ctx.lines == "cells" && "sm:not-last:border-e"]

  # The line under a heading that stays is drawn: a border would scroll away.
  defp head(ctx) do
    [
      ctx.size == "sm" && "sm:h-8",
      ctx.lines == "cells" && "sm:not-last:border-e",
      ctx.variant == "frame" && "text-muted-foreground",
      ctx.sticky &&
        [
          "sm:sticky sm:top-0 sm:z-10 sm:after:absolute sm:after:inset-x-0 sm:after:bottom-0 sm:after:h-px sm:after:bg-border",
          surface(ctx.variant)
        ]
    ]
  end

  # The fills of a row are see-through, so a pinned cell mixes its own.
  defp pinned(ctx) do
    mix =
      if ctx.variant == "frame",
        do: "[--row-tint:color-mix(in_oklab,var(--muted)_50%,var(--card))]",
        else: "[--row-tint:color-mix(in_oklab,var(--muted)_50%,var(--background))]"

    [
      "sm:sticky sm:start-0 sm:z-1",
      surface(ctx.variant),
      mix,
      ctx.striped &&
        if(ctx.grouped,
          do: "sm:[tr:nth-child(odd_of_:not([data-detail]))>&]:bg-(--row-tint)",
          else: "sm:[tr:nth-child(even_of_:not([data-detail],[data-empty]))>&]:bg-(--row-tint)"
        ),
      "sm:[tr:hover>&]:bg-(--row-tint) sm:[tr:has([aria-expanded=true])>&]:bg-(--row-tint)",
      "sm:[tr[data-state=selected]>&]:bg-muted"
    ]
  end

  defp row_extra(%{row_attrs: nil}, _row), do: {nil, %{}}

  # The table keeps the attributes it sets itself.
  defp row_extra(ctx, row) do
    own = [:id, "id", :role, "role"]
    attrs = row |> ctx.row_attrs.() |> Map.new() |> Map.drop(own)
    {atom, attrs} = Map.pop(attrs, :class)
    {string, attrs} = Map.pop(attrs, "class")
    {[atom, string], attrs}
  end

  defp check!(assigns, stream?) do
    message =
      cond do
        assigns.on_select != nil and assigns.query == nil ->
          "`on_select` needs a `query`, which holds the selection"

        assigns.row_link != nil and assigns.row_click != nil ->
          "give `row_link` or `row_click`, not both"

        assigns.detail != [] and (assigns.query == nil or assigns.on_expand == nil) ->
          "`:detail` needs `on_expand` and a `query`, which holds the open rows"

        stream? and assigns.detail != [] ->
          "a row of a stream has no `:detail`: a stream holds one element for each row"

        stream? and assigns.on_select != nil ->
          "a stream has no selection: the table cannot read its rows, so it cannot tell which keys exist"

        stream? and assigns.row_id != nil ->
          "a stream gives every row its own id, so `row_id` is not used"

        stream? and assigns.query != nil and assigns.total == nil ->
          "a stream is not sorted or paged by the table: give `total` and sort and page it yourself, or leave out `query`"

        true ->
          check_more(assigns, stream?)
      end

    if message, do: raise(ArgumentError, "<.data_table id=#{inspect(assigns.id)}> " <> message)
  end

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

  defp with_roles(cols, sortable?) do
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

      Map.merge(col, %{
        role: role,
        sortable: sortable? and col[:sort_key] != nil,
        last: index == length(cols) - 1
      })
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

  defp skeleton_rows(query), do: min((query && query.page_size) || 5, 10)
end
