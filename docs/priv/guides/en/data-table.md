# Data table

This guide builds one screen in steps: a plain list of orders, then sorting, pages, filters, a selection with an action, and an address that can be shared. Stop at the step that is enough for you.

This is where it ends up. Sort it, turn the page, tick a row.

<!-- example: data_table/basic -->

## Before you start

```sh
mix moja_ui.add data_table badge button select toolbar
mix phx.gen.schema Sales.Order orders number customer status amount:integer placed_on:date
mix ecto.migrate
```

## 1. A plain table

Rows, and one `:col` for each column. Nothing else is needed for a short list.

```elixir
defmodule MyApp.Sales do
  import Ecto.Query

  alias MyApp.Repo
  alias MyApp.Sales.Order

  def list_orders, do: Repo.all(from o in Order, order_by: [desc: o.placed_on])
end
```

```elixir
defmodule MyAppWeb.OrderLive.Index do
  use MyAppWeb, :live_view

  alias MyApp.Sales

  def mount(_params, _session, socket) do
    {:ok, assign(socket, orders: Sales.list_orders())}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.data_table id="orders" label="Orders" rows={@orders}>
        <:col :let={o} label="Order" class="font-medium">{o.number}</:col>
        <:col :let={o} label="Customer">{o.customer}</:col>
        <:col :let={o} label="Status">
          <.badge variant={if o.status == "paid", do: "secondary", else: "outline"}>
            {o.status}
          </.badge>
        </:col>
        <:col :let={o} label="Date">{Calendar.strftime(o.placed_on, "%d %b %Y")}</:col>
        <:col :let={o} label="Amount" align="end">{o.amount}</:col>
        <:empty title="No orders yet" description="New orders show up here." />
      </.data_table>
    </Layouts.app>
    """
  end
end
```

```elixir
live "/orders", OrderLive.Index
```

`label` is the name of the table for screen readers. On a phone each row becomes a card, with the first column as its title. Pick another title with `mobile="title"`, or leave a column out with `mobile="hidden"`.

## 2. Sorting and pages

`MojaUI.TableQuery` remembers the sort, the page and the selection. Give it to the table, and answer two events with one line each:

```elixir
alias MojaUI.TableQuery

def mount(_params, _session, socket) do
  query = TableQuery.new(page_size: 10, sort_by: "placed_on", sort_dir: "desc")
  {:ok, assign(socket, query: query, orders: Sales.list_orders())}
end

def handle_event("sort", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.sort(&1, params))}

def handle_event("page", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.paginate(&1, params))}
```

```heex
<.data_table id="orders" label="Orders" rows={@orders} query={@query} on_sort="sort" on_page="page">
  <:col :let={o} label="Order" sort_key="number">{o.number}</:col>
  <:col :let={o} label="Customer" sort_key="customer">{o.customer}</:col>
  <:col :let={o} label="Date" sort_key="placed_on">{o.placed_on}</:col>
  <:col :let={o} label="Amount" sort_key="amount" align="end">{o.amount}</:col>
</.data_table>
```

A column with `sort_key` gets a button in its heading. The table has every row, so it sorts and cuts the pages itself. That is fine for some hundreds of rows. For more, go on.

## 3. Let the database do it

Ask for one page at a time. `page_info/2` turns the query and the number of rows into an offset, and never points past the last page.

```elixir
defmodule MyApp.Sales do
  import Ecto.Query

  alias MojaUI.TableQuery
  alias MyApp.Repo
  alias MyApp.Sales.Order

  @sort_fields %{
    "number" => :number,
    "customer" => :customer,
    "amount" => :amount,
    "placed_on" => :placed_on
  }

  def sort_keys, do: Map.keys(@sort_fields)

  @doc "One page of orders: `{rows, total}`."
  def page_orders(%TableQuery{} = query, filters \\ %{}) do
    orders = filter(Order, filters)
    total = Repo.aggregate(orders, :count)
    info = TableQuery.page_info(query, total)

    rows =
      orders
      |> sort(query)
      |> limit(^info.page_size)
      |> offset(^info.offset)
      |> Repo.all()

    {rows, total}
  end

  # The id comes last, so two rows with the same amount never swap pages.
  defp sort(orders, query) do
    field = Map.get(@sort_fields, query.sort_by, :placed_on)
    dir = if query.sort_dir == "desc", do: :desc, else: :asc
    order_by(orders, [o], [{^dir, field(o, ^field)}, {:asc, o.id}])
  end

  defp filter(orders, filters) do
    Enum.reduce(filters, orders, fn
      {"q", q}, orders when is_binary(q) and q != "" ->
        like = "%" <> String.replace(q, ~r/[\\%_]/, "\\\\\\0") <> "%"
        where(orders, [o], like(o.customer, ^like) or like(o.number, ^like))

      {"status", status}, orders when status in ~w(paid pending cancelled) ->
        where(orders, [o], o.status == ^status)

      _other, orders ->
        orders
    end)
  end
end
```

The sort key comes from the browser. The map `@sort_fields` lets only known columns through, and never makes an atom out of what somebody typed.

On Postgres use `ilike` in place of `like`, so that capitals do not matter.

## 4. Filters, and everything in the URL

When the sort, the page and the filters live in the address, a refresh keeps them, the Back button works, and a colleague can be sent the link. The page then has one way in: `handle_params/3`.

```elixir
defmodule MyAppWeb.OrderLive.Index do
  use MyAppWeb, :live_view

  alias MojaUI.TableQuery
  alias MyApp.Sales

  @statuses [{"All", ""}, {"Paid", "paid"}, {"Pending", "pending"}, {"Cancelled", "cancelled"}]

  def mount(_params, _session, socket) do
    query =
      TableQuery.new(
        page_size: 10,
        sort_by: "placed_on",
        sort_dir: "desc",
        sort_keys: Sales.sort_keys()
      )

    {:ok, assign(socket, query: query, statuses: @statuses)}
  end

  def handle_params(params, _uri, socket) do
    filters = Map.take(params, ~w(q status))

    {:noreply,
     socket
     |> assign(filters: filters, filter_form: to_form(filters))
     |> update(:query, &TableQuery.put_params(&1, params))
     |> load_orders()}
  end

  def handle_event("filter", params, socket) do
    filters = Map.take(params, ~w(q status))
    query = %{socket.assigns.query | page: 1}
    {:noreply, push_patch(socket, to: orders_path(query, filters))}
  end

  def handle_event("clear_filters", _params, socket),
    do: {:noreply, push_patch(socket, to: orders_path(%{socket.assigns.query | page: 1}, %{}))}

  defp load_orders(socket) do
    %{query: query, filters: filters} = socket.assigns
    {orders, total} = Sales.page_orders(query, filters)
    assign(socket, orders: orders, total: total)
  end

  defp orders_path(query, filters) do
    filters = Map.reject(filters, fn {_key, value} -> value in [nil, ""] end)
    ~p"/orders?#{Map.merge(TableQuery.to_params(query), filters)}"
  end
end
```

The filters go in a `toolbar`. The table gets three things: this page's rows, the `total`, and `patch`, which turns the headings and the pager into links:

```heex
<.toolbar
  for={@filter_form}
  id="order-filters"
  phx-change="filter"
  phx-submit="filter"
  active={@filters["q"] not in [nil, ""] or @filters["status"] not in [nil, ""]}
  on_clear="clear_filters"
>
  <.toolbar_search
    id="order-search"
    name="q"
    value={@filters["q"]}
    label="Search orders"
    placeholder="Search orders"
    phx-debounce="300"
    on_clear="clear_filters"
  />
  <.select
    id="order-status"
    name="status"
    value={@filters["status"] || ""}
    label="Status"
    options={@statuses}
  />
</.toolbar>

<.data_table
  id="orders"
  label="Orders"
  rows={@orders}
  total={@total}
  query={@query}
  patch={&orders_path(&1, @filters)}
>
  <:col :let={o} label="Order" sort_key="number" class="font-medium">{o.number}</:col>
  <:col :let={o} label="Customer" sort_key="customer">{o.customer}</:col>
  <:col :let={o} label="Status">{o.status}</:col>
  <:col :let={o} label="Date" sort_key="placed_on">{o.placed_on}</:col>
  <:col :let={o} label="Amount" sort_key="amount" align="end">{o.amount}</:col>
  <:empty title="No orders match" description="Try fewer filters." />
</.data_table>
```

Every filter goes back to page 1. The events `sort` and `page` are not needed any more. Here it runs: watch the address of this page.

<!-- example: data_table/patch -->

## 5. Select rows and act on them

`on_select` adds the checkboxes. What stands in `:bulk` shows while something is selected.

```heex
<.data_table id="orders" label="Orders" rows={@orders} total={@total} query={@query}
  patch={&orders_path(&1, @filters)} on_select="select">
  <:col :let={o} label="Order" sort_key="number">{o.number}</:col>
  <:bulk>
    <.button
      size="sm"
      variant="outline"
      phx-click={JS.push("cancel") |> JS.focus(to: "#orders-select-all")}
    >
      Cancel orders
    </.button>
  </:bulk>
</.data_table>
```

The selection holds across pages. So it can also hold a row that is gone by now, or that a filter hides. Ask the database which are left, each time the rows load and once more before you act:

```elixir
# in MyApp.Sales
def existing_ids(ids, filters) do
  Repo.all(from o in filter(Order, filters), where: o.id in ^ids, select: o.id)
end

def cancel_orders(ids) do
  Repo.update_all(from(o in Order, where: o.id in ^ids), set: [status: "cancelled"])
end
```

```elixir
# in the LiveView
def handle_event("select", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.select(&1, params))}

def handle_event("cancel", _params, socket) do
  socket = keep_selected(socket)
  ids = TableQuery.selected(socket.assigns.query)
  Sales.cancel_orders(ids)

  {:noreply,
   socket
   |> update(:query, &TableQuery.select(&1, %{"none" => ""}))
   |> load_orders()}
end

defp load_orders(socket) do
  %{query: query, filters: filters} = socket.assigns
  {orders, total} = Sales.page_orders(query, filters)

  socket
  |> assign(orders: orders, total: total)
  |> keep_selected()
end

# Forgets the selected rows that are gone, or that the filters hide.
defp keep_selected(socket) do
  %{query: query, filters: filters} = socket.assigns
  ids = query |> TableQuery.selected() |> Sales.existing_ids(filters)
  assign(socket, :query, TableQuery.keep(query, ids))
end
```

The ids come from the browser, so they are a wish, not a right. If people may only touch their own orders, `existing_ids/2` is the place to say so.

The bar disappears when the action is done, and the focus with it. `JS.focus` moves it to the box in the heading, so that somebody on the keyboard does not start again at the top of the page.

## 6. New rows as they happen

A list that grows while people watch is best kept as a stream. Send a message when an order is made, and put it on top:

```elixir
defmodule MyAppWeb.OrderLive.Feed do
  use MyAppWeb, :live_view

  alias MyApp.Sales

  def mount(_params, _session, socket) do
    if connected?(socket), do: Phoenix.PubSub.subscribe(MyApp.PubSub, "orders")
    {:ok, stream(socket, :orders, Enum.take(Sales.list_orders(), 20))}
  end

  def handle_info({:order_placed, order}, socket),
    do: {:noreply, stream_insert(socket, :orders, order, at: 0, limit: 20)}

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.data_table id="live-orders" label="Newest orders" rows={@streams.orders}>
        <:col :let={o} label="Order" class="font-medium">{o.number}</:col>
        <:col :let={o} label="Customer">{o.customer}</:col>
        <:col :let={o} label="Amount" align="end">{o.amount}</:col>
        <:empty title="No orders yet" />
      </.data_table>
    </Layouts.app>
    """
  end
end
```

```elixir
# where an order is made
Phoenix.PubSub.broadcast(MyApp.PubSub, "orders", {:order_placed, order})
```

The rows of a stream are not kept on the server, so such a table cannot select them, and cannot sort them by itself.

<!-- example: data_table/stream -->

## 7. A file for Excel

`on_export` adds an "Export" button: Excel or CSV, of all the rows or of the chosen ones. The event says which, you read the rows, and `MojaUI.TableExport` makes the file:

```heex
<.data_table id="orders" … on_export="export">
```

```elixir
alias MojaUI.TableExport

def handle_event("export", params, socket) do
  %{query: query} = socket.assigns

  columns = [
    %{key: "number", label: "Order"},
    %{key: "customer", label: "Customer"},
    %{key: "placed_on", label: "Placed"},
    %{key: "amount", label: "Amount"}
  ]

  orders =
    if params["rows"] == "selected",
      do: Sales.get_orders(TableQuery.selected(query)),
      else: Sales.all_orders(query, socket.assigns.filters)

  {:noreply, TableExport.push(socket, params, orders, columns, name: "orders")}
end
```

`get_orders/1` and `all_orders/2` are yours: the second is the query of step 3 without its page. An export reads the whole list, so check there what this person may see.

Give the value and not its text: a number can then be added up in Excel, and a date sorted. When every row is in `rows` already, `TableExport.rows/4` picks them for you, as in this example. For a hundred thousand rows use a controller and `TableExport.csv_stream/3`, which sends them as they come from the database.

<!-- example: data_table/export -->

## Test it

```elixir
test "filters by status", %{conn: conn} do
  {:ok, view, _html} = live(conn, ~p"/orders")
  MojaUI.Test.change_value(view, "#order-filters", "status", "paid")
  assert_patch(view, ~p"/orders?dir=desc&sort=placed_on&status=paid")
end
```

More in [Testing](/docs/testing). Every attribute, with loading, errors and opening a row, is on the [data_table page](/components/data_table).
