# Jedwali la data

Mwongozo huu unajenga skrini moja kwa hatua: orodha ya kawaida ya oda, kisha kupanga, kurasa, vichujio, uchaguzi wenye kitendo, na anwani inayoweza kushirikiwa. Simama kwenye hatua inayokutosha.

Hapa ndipo inapoishia. Ipange, geuza ukurasa, weka alama kwenye safu.

<!-- example: data_table/basic -->

## Kabla ya kuanza

```sh
mix moja_ui.add data_table badge button select toolbar
mix phx.gen.schema Sales.Order orders number customer status amount:integer placed_on:date
mix ecto.migrate
```

## 1. Jedwali la kawaida

Safu, na `:col` moja kwa kila safu wima. Hakuna kingine kinachohitajika kwa orodha fupi.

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

`label` ni jina la jedwali kwa wasomaji wa skrini. Kwenye simu kila safu inakuwa kadi, safu wima ya kwanza ikiwa kichwa chake. Chagua kichwa kingine kwa `mobile="title"`, au acha safu wima nje kwa `mobile="hidden"`.

## 2. Kupanga na kurasa

`MojaUI.TableQuery` inakumbuka mpangilio, ukurasa na uchaguzi. Ipe jedwali, na ujibu matukio mawili kwa mstari mmoja kila moja:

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

Safu wima yenye `sort_key` inapata kitufe kwenye kichwa chake. Jedwali lina safu zote, kwa hiyo linapanga na kugawa kurasa lenyewe. Hiyo inatosha kwa safu mia kadhaa. Kwa zaidi, endelea.

## 3. Iachie hifadhidata kazi hiyo

Omba ukurasa mmoja kwa wakati. `page_info/2` inageuza query na idadi ya safu kuwa offset, na haielekezi kamwe kupita ukurasa wa mwisho.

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

Ufunguo wa kupanga unatoka kwenye kivinjari. Map ya `@sort_fields` inaruhusu safu wima zinazojulikana tu, na haitengenezi kamwe atom kutokana na kilichoandikwa na mtu.

Kwenye Postgres tumia `ilike` badala ya `like`, ili herufi kubwa zisijalishe.

## 4. Vichujio, na kila kitu kwenye URL

Mpangilio, ukurasa na vichujio vikikaa kwenye anwani, kupakia upya kunavihifadhi, kitufe cha Nyuma kinafanya kazi, na mwenzako anaweza kutumiwa kiungo. Hapo ukurasa una mlango mmoja: `handle_params/3`.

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

Vichujio vinakaa ndani ya `toolbar`. Jedwali linapewa vitu vitatu: safu za ukurasa huu, `total`, na `patch`, inayogeuza vichwa na vitufe vya kurasa kuwa viungo:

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

Kila kichujio kinarudi ukurasa wa 1. Matukio ya `sort` na `page` hayahitajiki tena. Hapa inaendeshwa: tazama anwani ya ukurasa huu.

<!-- example: data_table/patch -->

## 5. Chagua safu na uzifanyie kazi

`on_select` inaongeza visanduku. Kilicho ndani ya `:bulk` kinaonekana kitu kikiwa kimechaguliwa.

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

Uchaguzi unabaki ukihama ukurasa. Kwa hiyo unaweza pia kushika safu ambayo haipo tena, au iliyofichwa na kichujio. Iulize hifadhidata zipi zimebaki, kila safu zinapopakiwa na mara moja zaidi kabla ya kutenda:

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

Id zinatoka kwenye kivinjari, kwa hiyo ni ombi, si haki. Kama watu wanaruhusiwa kugusa oda zao tu, `existing_ids/2` ndipo mahali pa kusema hivyo.

Upau unaondoka kitendo kikikamilika, na fokasi pamoja nao. `JS.focus` inaihamisha hadi kwenye kisanduku cha kichwa, ili anayetumia kibodi asianze tena juu ya ukurasa.

## 6. Safu mpya zinapotokea

Orodha inayokua watu wakiitazama ni bora iwekwe kama stream. Tuma ujumbe oda inapotengenezwa, na iweke juu:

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

Safu za stream hazihifadhiwi kwenye seva, kwa hiyo jedwali kama hilo haliwezi kuzichagua, wala kuzipanga lenyewe.

<!-- example: data_table/stream -->

## 7. Faili la Excel

`on_export` huongeza kitufe cha "Hamisha nje": Excel au CSV, kwa safu zote au zilizochaguliwa. Tukio husema ni zipi, wewe unasoma safu, na `MojaUI.TableExport` hutengeneza faili:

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

`get_orders/1` na `all_orders/2` ni zako: ya pili ni hoja ya hatua ya 3 bila ukurasa wake. Faili husoma orodha nzima, kwa hiyo hakikisha hapo mtu huyu anaruhusiwa kuona nini.

Toa thamani na si maandishi yake: hapo namba inaweza kujumlishwa kwenye Excel, na tarehe kupangwa. Kama safu zote tayari ziko kwenye `rows`, `TableExport.rows/4` hukuchagulia, kama kwenye mfano huu. Kwa safu laki moja tumia controller na `TableExport.csv_stream/3`, ambayo huzituma kadiri zinavyotoka kwenye hifadhidata.

<!-- example: data_table/export -->

## Ipime

```elixir
test "filters by status", %{conn: conn} do
  {:ok, view, _html} = live(conn, ~p"/orders")
  MojaUI.Test.change_value(view, "#order-filters", "status", "paid")
  assert_patch(view, ~p"/orders?dir=desc&sort=placed_on&status=paid")
end
```

Zaidi iko kwenye [Majaribio](/docs/testing). Kila sifa, pamoja na kupakia, makosa na kufungua safu, iko kwenye [ukurasa wa data_table](/components/data_table).
