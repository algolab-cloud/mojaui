defmodule MojaUI.Examples.DashboardFull.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DashboardFull
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.NativeSelect

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Figures, a chart and a table to work in")

  alias MojaUI.TableQuery

  # The assign is `table`, because the docs page hands every example its URL as
  # `query`.

  @impl true
  def mount(socket) do
    {:ok,
     assign(socket,
       tick: 0,
       orders: orders(),
       table: TableQuery.new(page_size: 6, sort_keys: ~w(number customer amount)),
       range: "90",
       view: "all",
       search: "",
       hidden: [],
       row: nil,
       row_open: false
     )}
  end

  @impl true
  def handle_event("range", %{"value" => range}, socket) when range in ~w(90 30 7),
    do: {:noreply, assign(socket, range: range)}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  def handle_event("view", %{"value" => view}, socket), do: {:noreply, assign(socket, view: view)}

  def handle_event("filter", %{"orders" => %{"q" => q}}, socket),
    do: {:noreply, assign(socket, search: q)}

  def handle_event("clear", _params, socket), do: {:noreply, assign(socket, search: "")}

  def handle_event("column", %{"value" => key, "checked" => checked}, socket) do
    hidden = List.delete(socket.assigns.hidden, key)
    hidden = if checked in [true, "true"], do: hidden, else: [key | hidden]
    {:noreply, assign(socket, hidden: hidden)}
  end

  def handle_event("open", params, socket) do
    id = params["id"] || params["value"]
    row = Enum.find(socket.assigns.orders, &(to_string(&1.id) == to_string(id)))
    {:noreply, assign(socket, row: row, row_open: row != nil)}
  end

  def handle_event("detail", %{"open" => open}, socket),
    do: {:noreply, assign(socket, row_open: open)}

  def handle_event("close", _params, socket), do: {:noreply, assign(socket, row_open: false)}

  # An example only: a host saves the order here.
  def handle_event("save", params, socket) do
    socket =
      change(socket, [params["order"]], fn order ->
        %{
          order
          | customer: params["customer"],
            status: params["status"],
            amount: String.to_integer(params["amount"])
        }
      end)

    {:noreply, assign(socket, row_open: false)}
  end

  # One row from its menu, or the selected ones.
  def handle_event("mark", %{"value" => id}, socket) when id != "",
    do: {:noreply, change(socket, [id], &%{&1 | status: "paid"})}

  def handle_event("mark", _params, socket) do
    shown = found(socket.assigns.orders, socket.assigns.view, socket.assigns.search)
    table = TableQuery.keep(socket.assigns.table, Enum.map(shown, & &1.id))

    {:noreply,
     socket
     |> change(TableQuery.selected(table), &%{&1 | status: "paid"})
     |> assign(table: TableQuery.keep(table, []))}
  end

  def handle_event("delete", %{"value" => id}, socket) do
    orders = Enum.reject(socket.assigns.orders, &(to_string(&1.id) == id))
    {:noreply, assign(socket, orders: orders)}
  end

  defp change(socket, ids, fun) do
    ids = Enum.map(ids, &to_string/1)

    update(socket, :orders, fn orders ->
      Enum.map(orders, &if(to_string(&1.id) in ids, do: fun.(&1), else: &1))
    end)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-200 w-full transform-gpu overflow-hidden rounded-xl border">
      <.dashboard_full
        id={"#{@id}-app"}
        items={items()}
        secondary={secondary()}
        current="overview"
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        stats={stats()}
        chart={chart(@range)}
        ranges={[
          %{value: "90", label: dgettext("examples", "3 months")},
          %{value: "30", label: dgettext("examples", "30 days")},
          %{value: "7", label: dgettext("examples", "7 days")}
        ]}
        range={@range}
        on_range="range"
        table_title={dgettext("examples", "Orders")}
        rows={found(@orders, @view, @search)}
        query={@table}
        on_sort="sort"
        on_page="page"
        on_select="select"
        views={views(@orders)}
        view={@view}
        on_view="view"
        filter={to_form(%{"q" => @search}, as: "orders")}
        on_filter="filter"
        on_clear_search="clear"
        search_label={dgettext("examples", "Search orders")}
        hidden={@hidden}
        on_column="column"
        on_row="open"
        detail={@row}
        detail_open={@row_open}
        on_detail_open_change="detail"
        detail_title={@row && @row.number}
        detail_note={dgettext("examples", "Change the order, then save it.")}
        target={@myself}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <:account_menu>
          <.dropdown_menu_item patch="?page=settings">
            <.icon name="settings" />{dgettext("examples", "Settings")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="log-out" />{dgettext("examples", "Sign out")}
          </.dropdown_menu_item>
        </:account_menu>
        <:actions>
          <.button size="sm" class="max-sm:hidden">
            <.icon name="plus" />{dgettext("examples", "New order")}
          </.button>
        </:actions>
        <:col
          :let={o}
          label={dgettext("examples", "Order number")}
          sort_key="number"
          class="font-medium"
        >
          {o.number}
        </:col>
        <:col :let={o} key="customer" label={dgettext("examples", "Customer")} sort_key="customer">
          {o.customer}
        </:col>
        <:col :let={o} key="status" label={dgettext("examples", "Status")}>
          <.badge variant="outline">
            <.icon name={mark(o.status)} class={o.status == "paid" && "text-success"} />{status(
              o.status
            )}
          </.badge>
        </:col>
        <:col :let={o} key="channel" label={dgettext("examples", "Where")} mobile="hidden">
          {channel(o.channel)}
        </:col>
        <:col
          :let={o}
          key="amount"
          label={dgettext("examples", "Amount")}
          sort_key="amount"
          align="end"
        >
          {money(o.amount)}
        </:col>
        <:bulk>
          <.button size="sm" variant="outline" phx-click="mark" phx-target={@myself}>
            <.icon name="check" />{dgettext("examples", "Mark as paid")}
          </.button>
        </:bulk>
        <:row_menu :let={o}>
          <.dropdown_menu_item on_select="open" value={o.id} target={@myself}>
            {dgettext("examples", "Open")}
          </.dropdown_menu_item>
          <.dropdown_menu_item
            on_select="mark"
            value={o.id}
            target={@myself}
            disabled={o.status == "paid"}
          >
            {dgettext("examples", "Mark as paid")}
          </.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item on_select="delete" value={o.id} target={@myself} variant="destructive">
            {dgettext("examples", "Delete")}
          </.dropdown_menu_item>
        </:row_menu>
        <:detail_body :let={o}>
          <form
            id={"#{@id}-order"}
            phx-submit="save"
            phx-target={@myself}
            class="grid gap-4"
          >
            <input type="hidden" name="order" value={o.id} />
            <.field :let={c} id={"#{@id}-customer-#{o.id}"} label={dgettext("examples", "Customer")}>
              <.input {c} name="customer" value={o.customer} required />
            </.field>
            <.field :let={c} id={"#{@id}-amount-#{o.id}"} label={dgettext("examples", "Amount")}>
              <.input {c} name="amount" type="number" min="0" value={o.amount} required />
            </.field>
            <.field :let={c} id={"#{@id}-status-#{o.id}"} label={dgettext("examples", "Status")}>
              <.native_select
                {c}
                name="status"
                value={o.status}
                options={[
                  {dgettext("examples", "Paid"), "paid"},
                  {dgettext("examples", "Pending"), "pending"},
                  {dgettext("examples", "Late"), "late"}
                ]}
              />
            </.field>
          </form>
        </:detail_body>
        <:detail_footer>
          <.button type="submit" form={"#{@id}-order"}>{dgettext("examples", "Save")}</.button>
          <.button variant="outline" phx-click="close" phx-target={@myself}>
            {dgettext("examples", "Cancel")}
          </.button>
        </:detail_footer>
      </.dashboard_full>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp items do
    [
      %{
        id: "overview",
        label: dgettext("examples", "Overview"),
        icon: "layout-dashboard",
        patch: "?page=overview"
      },
      %{
        id: "orders",
        label: dgettext("examples", "Orders"),
        icon: "shopping-cart",
        patch: "?page=orders",
        count: 12
      },
      %{
        id: "customers",
        label: dgettext("examples", "Customers"),
        icon: "users",
        patch: "?page=customers"
      },
      %{
        id: "products",
        label: dgettext("examples", "Products"),
        icon: "package",
        patch: "?page=products"
      },
      %{
        id: "reports",
        label: dgettext("examples", "Reports"),
        icon: "chart-column",
        patch: "?page=reports"
      }
    ]
  end

  defp secondary do
    [
      %{
        id: "settings",
        label: dgettext("examples", "Settings"),
        icon: "settings",
        patch: "?page=settings"
      },
      %{
        id: "support",
        label: dgettext("examples", "Help"),
        icon: "life-buoy",
        patch: "?page=support"
      }
    ]
  end

  defp stats do
    [
      %{
        label: dgettext("examples", "Orders today"),
        value: 48,
        delta: "12%",
        delta_dir: "up",
        note: dgettext("examples", "than yesterday"),
        spark: [22, 30, 27, 35, 41, 38, 48]
      },
      %{
        label: dgettext("examples", "Sales"),
        prefix: "TZS",
        value: "1,284,000",
        delta: "8%",
        delta_dir: "up",
        note: dgettext("examples", "than yesterday"),
        spark: [90, 84, 99, 104, 97, 119, 128]
      },
      %{
        label: dgettext("examples", "New customers"),
        value: 9,
        delta: "4%",
        delta_dir: "down",
        note: dgettext("examples", "than yesterday"),
        spark: [12, 9, 11, 13, 10, 10, 9]
      },
      %{
        label: dgettext("examples", "Late"),
        value: 3,
        delta: "2",
        delta_dir: "down",
        delta_good: "down",
        note: dgettext("examples", "than yesterday"),
        spark: [7, 6, 6, 8, 5, 5, 3]
      }
    ]
  end

  # Made-up numbers: fewer orders at the weekend, and slow growth.
  defp chart(range) do
    days =
      for {date, i} <- Enum.with_index(Date.range(~D[2026-07-01], ~D[2026-09-28])) do
        weekend = if Date.day_of_week(date) > 5, do: 0.55, else: 1

        %{
          label: Calendar.strftime(date, "%d/%m"),
          values: [
            round((22 + rem(i * i * 7 + i * 13, 17) + i * 0.2) * weekend),
            round((12 + rem(i * i * 5 + i * 11, 9) + i * 0.1) * weekend)
          ]
        }
      end

    %{
      title: dgettext("examples", "Orders by day"),
      note: dgettext("examples", "Online and at the counter"),
      x_label: dgettext("examples", "Day"),
      series: [%{name: dgettext("examples", "Online")}, %{name: dgettext("examples", "Counter")}],
      data: Enum.take(days, -String.to_integer(range))
    }
  end

  defp views(orders) do
    count = fn status -> Enum.count(orders, &(&1.status == status)) end

    [
      %{value: "all", label: dgettext("examples", "All")},
      %{value: "paid", label: dgettext("examples", "Paid"), count: count.("paid")},
      %{value: "pending", label: dgettext("examples", "Pending"), count: count.("pending")},
      %{value: "late", label: dgettext("examples", "Late"), count: count.("late")}
    ]
  end

  defp found(orders, view, search) do
    needle = String.downcase(search)

    Enum.filter(orders, fn order ->
      view in ["all", order.status] and
        String.contains?(String.downcase(order.number <> " " <> order.customer), needle)
    end)
  end

  defp orders do
    names =
      ~w(Asha Baraka Neema Juma Rehema Daudi Zuhura Hamisi Amina Salim Grace Peter Halima Joseph)

    for {name, i} <- Enum.with_index(names) do
      %{
        id: 1041 + i,
        number: "A-#{1041 + i}",
        customer: name <> " " <> String.at("KMJRSLATBN", rem(i, 10)) <> ".",
        amount: 12_000 + rem(i * 37, 19) * 4_500,
        status: Enum.at(~w(paid pending paid late paid), rem(i, 5)),
        channel: Enum.at(~w(online counter), rem(i, 2))
      }
    end
  end

  defp status("paid"), do: dgettext("examples", "Paid")
  defp status("pending"), do: dgettext("examples", "Pending")
  defp status("late"), do: dgettext("examples", "Late")

  defp mark("paid"), do: "circle-check"
  defp mark("pending"), do: "circle"
  defp mark("late"), do: "circle-alert"

  defp channel("online"), do: dgettext("examples", "Online")
  defp channel("counter"), do: dgettext("examples", "Counter")

  defp money(amount),
    do: amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")
end
