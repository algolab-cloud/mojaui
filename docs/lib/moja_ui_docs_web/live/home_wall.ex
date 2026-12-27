defmodule MojaUIDocsWeb.HomeWall do
  @moduledoc """
  The wall of working pieces on the home page. Every card is made of registry
  components, and what can be pressed, typed or chosen works: the state is in
  this live component and nothing is saved.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.CN, only: [cn: 1]
  import MojaUI.Components.Avatar
  import MojaUI.Components.Badge
  import MojaUI.Components.Bubble
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Calendar, only: [calendar: 1]
  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.Checkbox
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.InputGroup
  import MojaUI.Components.InputOtp, only: [input_otp: 1]
  import MojaUI.Components.Item
  import MojaUI.Components.Kbd
  import MojaUI.Components.Label, only: [label: 1]
  import MojaUI.Components.Message
  import MojaUI.Components.MessageScroller
  import MojaUI.Components.Progress
  import MojaUI.Components.RadioGroup
  import MojaUI.Components.Rating
  import MojaUI.Components.Segmented
  import MojaUI.Components.Select, only: [select: 1]
  import MojaUI.Components.Separator
  import MojaUI.Components.Slider
  import MojaUI.Components.Spinner
  import MojaUI.Components.Switch
  import MojaUI.Components.Textarea, only: [textarea: 1]
  import MojaUI.Components.Timeline
  import MojaUI.Components.ToggleGroup
  import MojaUIDocsWeb.PageIcons

  @impl true
  def mount(socket) do
    {:ok,
     assign(socket,
       method: "mobile",
       phone: "",
       pay_error: nil,
       paid: false,
       day: "2026-11-12",
       slot: "10:30",
       messages: first_messages(),
       calls: "all",
       range: "6",
       limit: 60,
       code: nil,
       stars: nil,
       roles: %{"am" => "owner", "nj" => "editor", "dk" => "viewer"}
     )}
  end

  @impl true
  def handle_event("pay_change", params, socket) do
    {:noreply,
     assign(socket,
       method: params["method"] || socket.assigns.method,
       phone: params["phone"] || socket.assigns.phone,
       pay_error: nil
     )}
  end

  def handle_event("pay", params, socket) do
    phone = params["phone"] || ""

    if socket.assigns.method == "mobile" and
         String.length(String.replace(phone, ~r/\D/, "")) < 9 do
      {:noreply, assign(socket, phone: phone, pay_error: :phone)}
    else
      {:noreply, assign(socket, phone: phone, pay_error: nil, paid: true)}
    end
  end

  def handle_event("pay_again", _params, socket),
    do: {:noreply, assign(socket, paid: false, phone: "", pay_error: nil)}

  def handle_event("day", %{"value" => day}, socket),
    do: {:noreply, assign(socket, day: day, slot: nil)}

  def handle_event("slot", %{"value" => slot}, socket), do: {:noreply, assign(socket, slot: slot)}

  def handle_event("send", %{"text" => text}, socket) do
    case String.trim(text) do
      "" ->
        {:noreply, socket}

      text ->
        text = String.slice(text, 0, 200)
        # The last twenty, so that a page left open does not grow.
        id = System.unique_integer([:positive, :monotonic])

        messages =
          socket.assigns.messages ++
            [%{id: "m#{id}", mine: true, text: text}, %{id: "a#{id}", mine: false, text: :reply}]

        {:noreply, assign(socket, messages: Enum.take(messages, -20))}
    end
  end

  def handle_event("calls", %{"value" => value}, socket),
    do: {:noreply, assign(socket, calls: value)}

  def handle_event("range", %{"value" => value}, socket),
    do: {:noreply, assign(socket, range: value)}

  def handle_event("limit", %{"limit" => limit}, socket) do
    case Integer.parse(limit) do
      {n, _} -> {:noreply, assign(socket, limit: n)}
      :error -> {:noreply, socket}
    end
  end

  def handle_event("code", %{"value" => code}, socket), do: {:noreply, assign(socket, code: code)}

  def handle_event("rate", %{"stars" => stars}, socket),
    do: {:noreply, assign(socket, stars: stars)}

  def handle_event("role", %{"_target" => [who]} = params, socket),
    do: {:noreply, assign(socket, roles: Map.put(socket.assigns.roles, who, params[who]))}

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid grid-cols-2 items-start gap-6">
      <div class="grid items-start gap-6 max-md:grid-cols-2 xl:grid-cols-2">
        <div class="flex min-w-0 flex-col gap-6">
          <.controls id={@id} />
          <.menus />
          <.usage id={@id} limit={@limit} myself={@myself} />
          <.team id={@id} roles={@roles} myself={@myself} />
        </div>
        <div class="flex min-w-0 flex-col gap-6">
          <.income id={@id} range={@range} myself={@myself} />
          <.calls id={@id} calls={@calls} myself={@myself} />
          <.channels id={@id} />
          <.import_progress />
        </div>
      </div>
      <div class="grid items-start gap-6 max-md:grid-cols-2 xl:grid-cols-2">
        <div class="flex min-w-0 flex-col gap-6">
          <.payment
            id={@id}
            method={@method}
            phone={@phone}
            error={@pay_error}
            paid={@paid}
            myself={@myself}
          />
          <.booking id={@id} day={@day} slot={@slot} myself={@myself} />
          <.verify id={@id} code={@code} myself={@myself} />
          <.feedback id={@id} stars={@stars} myself={@myself} />
        </div>
        <div class="flex min-w-0 flex-col gap-6">
          <.connect_device />
          <.chat id={@id} messages={@messages} myself={@myself} />
          <.delivery id={@id} />
          <.alerts id={@id} />
        </div>
      </div>
    </div>
    """
  end

  # ---------------------------------------------------------------------------
  # First column

  attr :id, :string, required: true

  defp controls(assigns) do
    ~H"""
    <.card class="gap-5 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_content class="grid gap-4 px-5">
        <div class="flex flex-wrap gap-2">
          <.button>
            {dgettext("pages", "Save")}<.icon name="arrow-right" class="rtl:-scale-x-100" />
          </.button>
          <.button variant="secondary">{dgettext("pages", "Preview")}</.button>
          <.button variant="outline">{dgettext("pages", "Cancel")}</.button>
        </div>
        <.input_group class="border-transparent bg-muted/60 shadow-none">
          <.input_group_addon><.icon name="search" /></.input_group_addon>
          <.input_group_input
            id={"#{@id}-search"}
            name="search"
            placeholder={dgettext("pages", "Search customers")}
            aria-label={dgettext("pages", "Search customers")}
          />
          <.input_group_addon align="inline-end">
            <.kbd label="Slash">/</.kbd>
          </.input_group_addon>
        </.input_group>
        <.textarea
          id={"#{@id}-note"}
          name="note"
          placeholder={dgettext("pages", "Write a note")}
          aria-label={dgettext("pages", "Note")}
          class="min-h-20 border-transparent bg-muted/60 shadow-none"
        />
        <div class="flex items-center justify-between gap-3">
          <div class="flex gap-2">
            <.badge>{dgettext("pages", "New")}</.badge>
            <.badge variant="secondary">{dgettext("pages", "Draft")}</.badge>
          </div>
          <div class="flex items-center gap-3">
            <.radio_group
              id={"#{@id}-size"}
              name="size"
              value="a"
              orientation="horizontal"
              aria-label={dgettext("pages", "Size")}
              class="flex gap-2"
            >
              <.radio_group_item
                id={"#{@id}-size-a"}
                name="size"
                value="a"
                selected="a"
                aria-label={dgettext("pages", "Small")}
              />
              <.radio_group_item
                id={"#{@id}-size-b"}
                name="size"
                value="b"
                selected="a"
                aria-label={dgettext("pages", "Large")}
              />
            </.radio_group>
            <.checkbox
              id={"#{@id}-check"}
              name="check"
              checked
              aria-label={dgettext("pages", "Remember")}
            />
            <.switch
              id={"#{@id}-switch"}
              name="switch"
              checked
              aria-label={dgettext("pages", "Switched on")}
            />
          </div>
        </div>
        <div class="flex items-center justify-between gap-2">
          <.button variant="outline" size="sm" navigate="/components/alert_dialog">
            {dgettext("pages", "Alert Dialog")}
          </.button>
          <.button_group label={dgettext("pages", "Actions")}>
            <.button variant="outline" size="sm">{dgettext("pages", "Share")}</.button>
            <.dropdown_menu id={"#{@id}-more"}>
              <.dropdown_menu_trigger>
                <.button
                  variant="outline"
                  size="icon-sm"
                  label={dgettext("pages", "More actions")}
                >
                  <.icon name="chevron-down" />
                </.button>
              </.dropdown_menu_trigger>
              <.dropdown_menu_content align="end" class="w-48">
                <.dropdown_menu_item>
                  <.icon name="copy" />{dgettext("pages", "Make a copy")}
                </.dropdown_menu_item>
                <.dropdown_menu_item>
                  <.icon name="download" />{dgettext("pages", "Download")}
                </.dropdown_menu_item>
                <.dropdown_menu_separator />
                <.dropdown_menu_item variant="destructive">
                  {dgettext("pages", "Delete")}
                </.dropdown_menu_item>
              </.dropdown_menu_content>
            </.dropdown_menu>
          </.button_group>
        </div>
      </.card_content>
    </.card>
    """
  end

  defp menus(assigns) do
    ~H"""
    <div class="grid grid-cols-2 gap-4">
      <.menu
        title={dgettext("pages", "Shop")}
        items={[
          {:icon, "layout-dashboard", dgettext("pages", "Overview"), true},
          {:page, "package", dgettext("pages", "Products"), false},
          {:page, "truck", dgettext("pages", "Deliveries"), false},
          {:icon, "users", dgettext("pages", "Customers"), false},
          {:icon, "scroll-text", dgettext("pages", "Reports"), false}
        ]}
      />
      <.menu
        title={dgettext("pages", "Support")}
        items={[
          {:icon, "circle-question-mark", dgettext("pages", "Help centre"), false},
          {:icon, "file-text", dgettext("pages", "Docs"), false},
          {:icon, "mail", dgettext("pages", "Contact us"), false},
          {:icon, "life-buoy", dgettext("pages", "Status"), false},
          {:icon, "globe", dgettext("pages", "Community"), false}
        ]}
      />
      <.menu
        title={dgettext("pages", "Planning")}
        items={[
          {:icon, "chart-column", dgettext("pages", "Analytics"), true},
          {:page, "wallet", dgettext("pages", "Budget"), false},
          {:icon, "calendar", dgettext("pages", "Calendar"), false},
          {:icon, "list-checks", dgettext("pages", "Tasks"), false},
          {:page, "store", dgettext("pages", "Branches"), false}
        ]}
      />
      <.menu
        title={dgettext("pages", "Account")}
        items={[
          {:icon, "user", dgettext("pages", "Profile"), false},
          {:icon, "credit-card", dgettext("pages", "Billing"), true},
          {:icon, "bell", dgettext("pages", "Alerts"), false},
          {:page, "key-round", dgettext("pages", "Security"), false},
          {:page, "globe", dgettext("pages", "Language"), false}
        ]}
      />
    </div>
    """
  end

  attr :title, :string, required: true
  attr :items, :list, required: true

  defp menu(assigns) do
    ~H"""
    <.card class="min-w-0 gap-2 rounded-2xl border-border/70 px-2 py-4 shadow-xs">
      <p class="px-2 text-xs font-medium text-muted-foreground">{@title}</p>
      <ul class="grid gap-0.5">
        <li
          :for={{set, name, text, current?} <- @items}
          class={[
            "flex h-8 items-center gap-2 rounded-md px-2 text-sm",
            current? && "bg-accent font-medium text-accent-foreground"
          ]}
        >
          <.icon :if={set == :icon} name={name} />
          <.page_icon :if={set == :page} name={name} />
          <span class="truncate">{text}</span>
        </li>
      </ul>
    </.card>
    """
  end

  attr :id, :string, required: true
  attr :limit, :integer, required: true
  attr :myself, :any, required: true

  defp usage(assigns) do
    ~H"""
    <.card class="gap-5 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Plan usage")}</.card_title>
        <.card_description>{dgettext("pages", "Renews on 1 December.")}</.card_description>
      </.card_header>
      <.card_content class="grid gap-5 px-5">
        <div :for={{name, used, of, pct} <- usage_rows()} class="grid gap-2">
          <div class="flex items-baseline justify-between text-sm">
            <span>{name}</span>
            <span class="text-muted-foreground tabular-nums">{used} / {of}</span>
          </div>
          <.progress value={pct} label={name} />
        </div>
        <.separator />
        <form id={"#{@id}-usage"} phx-change="limit" phx-target={@myself} class="grid gap-3">
          <div class="flex items-baseline justify-between">
            <.label for={"#{@id}-limit"}>{dgettext("pages", "Spending limit")}</.label>
            <output for={"#{@id}-limit"} class="text-lg font-semibold tabular-nums">
              TZS {money(@limit * 1000)}
            </output>
          </div>
          <.slider
            id={"#{@id}-limit"}
            name="limit"
            value={@limit}
            min={10}
            max={200}
            step={10}
          />
          <p class="text-sm text-muted-foreground">
            {dgettext("pages", "We stop and ask you before going over it.")}
          </p>
        </form>
      </.card_content>
    </.card>
    """
  end

  defp usage_rows do
    [
      {dgettext("pages", "Call minutes"), "1,240", "2,000", 62},
      {dgettext("pages", "Messages"), "8,310", "10,000", 83},
      {dgettext("pages", "Storage"), "3.1 GB", "20 GB", 16}
    ]
  end

  attr :id, :string, required: true
  attr :roles, :map, required: true
  attr :myself, :any, required: true

  defp team(assigns) do
    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Team")}</.card_title>
        <.card_description>{dgettext("pages", "Who can see and change what.")}</.card_description>
      </.card_header>
      <.card_content class="px-5">
        <form id={"#{@id}-team"} phx-change="role" phx-target={@myself} class="flex flex-col gap-4">
          <div :for={{key, initials, name, work} <- people()} class="flex items-center gap-3">
            <.avatar>
              <.avatar_fallback>{initials}</.avatar_fallback>
            </.avatar>
            <div class="min-w-0 flex-1">
              <p class="truncate text-sm font-medium">{name}</p>
              <p class="truncate text-sm text-muted-foreground">{work}</p>
            </div>
            <.select
              id={"#{@id}-role-#{key}"}
              name={key}
              value={@roles[key]}
              size="sm"
              label={dgettext("pages", "Role of %{name}", name: name)}
              options={[
                {dgettext("pages", "Owner"), "owner"},
                {dgettext("pages", "Editor"), "editor"},
                {dgettext("pages", "Viewer"), "viewer"}
              ]}
              class="w-28 shrink-0"
            />
          </div>
        </form>
      </.card_content>
    </.card>
    """
  end

  defp people do
    [
      {"am", "AM", "Amani Moshi", dgettext("pages", "Front desk")},
      {"nj", "NJ", "Neema Joseph", dgettext("pages", "Accounts")},
      {"dk", "DK", "Daudi Komba", dgettext("pages", "Deliveries")}
    ]
  end

  # ---------------------------------------------------------------------------
  # Second column

  attr :id, :string, required: true
  attr :range, :string, required: true
  attr :myself, :any, required: true

  defp income(assigns) do
    assigns = assign(assigns, :data, Enum.take(income_data(), -String.to_integer(assigns.range)))

    ~H"""
    <.card class="gap-5 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Sales")}</.card_title>
        <.card_description>{dgettext("pages", "Paid orders, by month")}</.card_description>
        <.card_action>
          <.segmented_tabs
            items={[
              %{value: "3", label: dgettext("pages", "3 m")},
              %{value: "6", label: dgettext("pages", "6 m")}
            ]}
            value={@range}
            label={dgettext("pages", "Months shown")}
            on_change="range"
            target={@myself}
          />
        </.card_action>
      </.card_header>
      <.card_content class="grid gap-4 px-5">
        <.chart
          id={"#{@id}-sales"}
          class="h-52"
          label={dgettext("pages", "Paid orders by month, in millions of shillings")}
          headers={[
            dgettext("pages", "Month"),
            dgettext("pages", "Online"),
            dgettext("pages", "Shop")
          ]}
          rows={@data}
          options={
            %{
              color: ["var(--foreground)", "var(--muted-foreground)"],
              tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
              legend: %{bottom: 0},
              grid: %{left: 0, right: 0, top: 8, bottom: 32},
              xAxis: %{type: "category", data: Enum.map(@data, &hd/1), axisLine: %{show: false}},
              yAxis: %{type: "value", axisLabel: %{show: false}, splitLine: %{show: false}},
              series: [
                %{
                  name: dgettext("pages", "Online"),
                  type: "bar",
                  barMaxWidth: 20,
                  data: Enum.map(@data, &Enum.at(&1, 1)),
                  itemStyle: %{borderRadius: 6, opacity: 0.88}
                },
                %{
                  name: dgettext("pages", "Shop"),
                  type: "bar",
                  barMaxWidth: 20,
                  data: Enum.map(@data, &Enum.at(&1, 2)),
                  itemStyle: %{borderRadius: 6, opacity: 0.35}
                }
              ]
            }
          }
        />
        <div class="grid grid-cols-2 gap-3">
          <div class="rounded-xl bg-muted/60 p-4">
            <p class="text-xs text-muted-foreground">{dgettext("pages", "This month")}</p>
            <p class="mt-1 text-lg font-semibold tabular-nums">12.4 M</p>
            <p class="mt-1 flex items-center gap-1 text-xs text-muted-foreground">
              <.page_icon name="trending-up" class="size-3.5" />8.2%
            </p>
          </div>
          <div class="rounded-xl bg-muted/60 p-4">
            <p class="text-xs text-muted-foreground">{dgettext("pages", "Average order")}</p>
            <p class="mt-1 text-lg font-semibold tabular-nums">46,500</p>
            <p class="mt-1 text-xs text-muted-foreground">{dgettext("pages", "267 orders")}</p>
          </div>
        </div>
        <.button navigate="/charts/bar" class="w-full">
          {dgettext("pages", "View full report")}
        </.button>
      </.card_content>
    </.card>
    """
  end

  defp income_data do
    [
      [dgettext("pages", "Jun"), 4, 3],
      [dgettext("pages", "Jul"), 5, 4],
      [dgettext("pages", "Aug"), 5, 3],
      [dgettext("pages", "Sep"), 7, 4],
      [dgettext("pages", "Oct"), 6, 5],
      [dgettext("pages", "Nov"), 8.2, 4.2]
    ]
  end

  attr :id, :string, required: true
  attr :calls, :string, required: true
  attr :myself, :any, required: true

  defp calls(assigns) do
    assigns =
      assign(
        assigns,
        :rows,
        Enum.filter(call_rows(), &(assigns.calls == "all" or &1.kind == :missed))
      )

    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Calls today")}</.card_title>
        <.card_action>
          <.segmented_tabs
            items={[
              %{value: "all", label: dgettext("pages", "All")},
              %{value: "missed", label: dgettext("pages", "Missed")}
            ]}
            value={@calls}
            label={dgettext("pages", "Which calls")}
            on_change="calls"
            target={@myself}
          />
        </.card_action>
      </.card_header>
      <%!-- The height of four rows, so that the filter does not move the wall. --%>
      <.card_content id={"#{@id}-calls"} class="min-h-59 px-3">
        <.item_group role="list" class="gap-1">
          <.item :for={call <- @rows} size="sm" role="listitem" class="flex-nowrap gap-3 px-2 py-2">
            <.item_media class={
              cn(["text-muted-foreground", call.kind == :missed && "text-destructive"])
            }>
              <.page_icon name={"phone-#{call.kind}"} />
            </.item_media>
            <.item_content class="min-w-0 gap-0">
              <.item_title class="max-w-full"><span class="truncate">{call.who}</span></.item_title>
              <.item_description class="truncate">{call.note}</.item_description>
            </.item_content>
            <.item_actions class="text-sm text-muted-foreground tabular-nums">
              {call.at}
            </.item_actions>
          </.item>
        </.item_group>
      </.card_content>
    </.card>
    """
  end

  defp call_rows do
    [
      %{
        kind: :incoming,
        who: "Rehema Said",
        note: dgettext("pages", "Asked for a delivery date, 4 min"),
        at: "11:42"
      },
      %{
        kind: :missed,
        who: "+255 700 000 118",
        note: dgettext("pages", "Rang for 25 seconds"),
        at: "11:08"
      },
      %{
        kind: :outgoing,
        who: "Juma Kessy",
        note: dgettext("pages", "Order confirmed, 2 min"),
        at: "10:35"
      },
      %{
        kind: :missed,
        who: "Zawadi Mrema",
        note: dgettext("pages", "Left a voice message"),
        at: "09:51"
      }
    ]
  end

  attr :id, :string, required: true

  defp channels(assigns) do
    names = [
      dgettext("pages", "Phone"),
      dgettext("pages", "Chat"),
      dgettext("pages", "Email"),
      dgettext("pages", "Shop")
    ]

    assigns =
      assign(assigns,
        rows: Enum.zip_with(names, [46, 28, 15, 11], &[&1, &2]),
        alphas: [0.9, 0.62, 0.36, 0.16]
      )

    ~H"""
    <.card class="gap-2 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Where customers reach us")}</.card_title>
        <.card_description>{dgettext("pages", "Share of contacts, last 30 days")}</.card_description>
      </.card_header>
      <.card_content class="px-5">
        <.chart
          id={"#{@id}-channels"}
          class="h-56"
          label={dgettext("pages", "Share of contacts by channel")}
          headers={[dgettext("pages", "Channel"), dgettext("pages", "Percent")]}
          rows={@rows}
          options={
            %{
              tooltip: %{trigger: "item", valueKind: "percent"},
              legend: %{bottom: 0},
              series: [
                %{
                  type: "pie",
                  radius: ["52%", "76%"],
                  center: ["50%", "44%"],
                  itemStyle: %{borderColor: "var(--card)", borderWidth: 3, borderRadius: 4},
                  label: %{show: false},
                  data:
                    Enum.zip_with(@rows, @alphas, fn [name, value], alpha ->
                      %{
                        name: name,
                        value: value,
                        itemStyle: %{color: "var(--foreground)", opacity: alpha}
                      }
                    end)
                }
              ]
            }
          }
        />
      </.card_content>
    </.card>
    """
  end

  defp import_progress(assigns) do
    ~H"""
    <.card class="gap-3 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_content class="grid gap-3 px-5">
        <div class="flex items-center gap-3 text-sm">
          <.spinner class="text-muted-foreground" />
          <span class="flex-1 font-medium">{dgettext("pages", "Bringing in customers")}</span>
          <span class="text-muted-foreground tabular-nums">320 / 500</span>
        </div>
        <.progress value={64} label={dgettext("pages", "Bringing in customers")} />
      </.card_content>
    </.card>
    """
  end

  # ---------------------------------------------------------------------------
  # Third column

  attr :id, :string, required: true
  attr :method, :string, required: true
  attr :phone, :string, required: true
  attr :error, :any, required: true
  attr :paid, :boolean, required: true
  attr :myself, :any, required: true

  defp payment(%{paid: true} = assigns) do
    ~H"""
    <.card class="min-h-123 justify-center rounded-2xl border-border/70 py-5 shadow-xs">
      <.empty id={"#{@id}-paid"} role="status" class="border-0">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="check" class="text-success" /></.empty_media>
          <.empty_title>{dgettext("pages", "Payment received")}</.empty_title>
          <.empty_description>
            {dgettext("pages", "TZS 84,000 for invoice 1042. This is a demo: no money moved.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button variant="outline" phx-click="pay_again" phx-target={@myself}>
            {dgettext("pages", "Pay again")}
          </.button>
        </.empty_content>
      </.empty>
    </.card>
    """
  end

  defp payment(assigns) do
    ~H"""
    <.card class="min-h-123 gap-5 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Pay invoice 1042")}</.card_title>
        <.card_description>{dgettext("pages", "Due in 3 days")}</.card_description>
        <.card_action class="text-lg font-semibold tabular-nums">TZS 84,000</.card_action>
      </.card_header>
      <.card_content class="flex flex-1 flex-col px-5">
        <form
          id={"#{@id}-pay"}
          phx-change="pay_change"
          phx-submit="pay"
          phx-target={@myself}
          novalidate
          class="flex flex-1 flex-col gap-5"
        >
          <div role="radiogroup" aria-label={dgettext("pages", "How to pay")} class="grid gap-2">
            <label
              :for={{value, icon, title, note} <- methods()}
              class="flex cursor-pointer items-center gap-3 rounded-md border px-3 py-2.5 has-checked:border-primary has-checked:bg-accent"
            >
              <.page_icon :if={icon != "credit-card"} name={icon} />
              <.icon :if={icon == "credit-card"} name={icon} />
              <span class="grid flex-1 text-sm">
                <span class="font-medium">{title}</span>
                <span class="text-muted-foreground">{note}</span>
              </span>
              <.radio_group_item
                id={"#{@id}-pay-#{value}"}
                name="method"
                value={value}
                selected={@method}
              />
            </label>
          </div>
          <div :if={@method == "mobile"} class="grid gap-2">
            <.label for={"#{@id}-pay-phone"}>{dgettext("pages", "Phone number")}</.label>
            <.input
              id={"#{@id}-pay-phone"}
              name="phone"
              type="tel"
              value={@phone}
              placeholder="0700 000 000"
              aria-invalid={@error && "true"}
              aria-describedby={"#{@id}-pay-help"}
              class="border-transparent bg-muted/60 shadow-none"
            />
            <p
              id={"#{@id}-pay-help"}
              class={["text-sm", if(@error, do: "text-destructive", else: "text-muted-foreground")]}
            >
              {if @error,
                do: dgettext("pages", "Write a number of at least 9 digits."),
                else: dgettext("pages", "You approve it on your phone.")}
            </p>
          </div>
          <div :if={@method == "card"} class="grid grid-cols-2 gap-x-3 gap-y-2">
            <.label for={"#{@id}-pay-card"} class="col-span-2">
              {dgettext("pages", "Card number")}
            </.label>
            <.input
              id={"#{@id}-pay-card"}
              name="card"
              inputmode="numeric"
              autocomplete="off"
              placeholder="0000 0000 0000 0000"
              class="col-span-2"
            />
            <.input
              id={"#{@id}-pay-expiry"}
              name="expiry"
              autocomplete="off"
              placeholder={dgettext("pages", "MM / YY")}
              aria-label={dgettext("pages", "Expiry date")}
            />
            <.input
              id={"#{@id}-pay-cvc"}
              name="cvc"
              autocomplete="off"
              placeholder="CVC"
              aria-label={dgettext("pages", "Security code")}
            />
          </div>
          <dl :if={@method == "bank"} class="grid gap-2 rounded-lg bg-muted p-4 text-sm">
            <div class="flex justify-between gap-3">
              <dt class="text-muted-foreground">{dgettext("pages", "Account")}</dt>
              <dd class="font-medium tabular-nums">000 123 456 789</dd>
            </div>
            <div class="flex justify-between gap-3">
              <dt class="text-muted-foreground">{dgettext("pages", "Reference")}</dt>
              <dd class="font-medium tabular-nums">INV-1042</dd>
            </div>
          </dl>
          <.button type="submit" class="mt-auto w-full">{dgettext("pages", "Pay now")}</.button>
        </form>
      </.card_content>
    </.card>
    """
  end

  defp methods do
    [
      {"mobile", "smartphone", dgettext("pages", "Mobile money"),
       dgettext("pages", "From your phone")},
      {"card", "credit-card", dgettext("pages", "Card"), dgettext("pages", "Credit or debit")},
      {"bank", "landmark", dgettext("pages", "Bank transfer"), dgettext("pages", "1 to 2 days")}
    ]
  end

  attr :id, :string, required: true
  attr :day, :string, required: true
  attr :slot, :string, required: true
  attr :myself, :any, required: true

  defp booking(assigns) do
    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Book a visit")}</.card_title>
        <.card_description>{dgettext("pages", "Choose a day, then a time.")}</.card_description>
      </.card_header>
      <.card_content class="grid gap-4 px-5">
        <.calendar
          id={"#{@id}-day"}
          value={@day}
          month="2026-11-01"
          today="2026-11-10"
          min="2026-11-10"
          unavailable={~w(2026-11-15 2026-11-18 2026-11-22 2026-11-29)}
          fixed_weeks
          on_change="day"
          target={@myself}
          class="mx-auto p-0"
        />
        <.toggle_group
          id={"#{@id}-slot"}
          type="single"
          variant="outline"
          size="sm"
          value={@slot}
          on_change="slot"
          target={@myself}
          label={dgettext("pages", "Time")}
          class="grid w-full grid-cols-3 gap-2"
        >
          <:item
            :for={time <- ~w(09:00 10:30 12:00 14:00 15:30 17:00)}
            value={time}
            class="rounded-md! border-s!"
          >
            {time}
          </:item>
        </.toggle_group>
        <.button class="w-full" disabled={is_nil(@slot)}>
          {if @slot,
            do: dgettext("pages", "Book %{time}", time: @slot),
            else: dgettext("pages", "Choose a time")}
        </.button>
      </.card_content>
    </.card>
    """
  end

  attr :id, :string, required: true
  attr :code, :any, required: true
  attr :myself, :any, required: true

  defp verify(assigns) do
    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Check your phone")}</.card_title>
        <.card_description>
          {dgettext("pages", "Type the 6 digits we sent. Any six will do here.")}
        </.card_description>
      </.card_header>
      <.card_content class="grid gap-3 px-5">
        <.input_otp
          id={"#{@id}-otp"}
          name="otp"
          length={6}
          label={dgettext("pages", "Code from the message")}
          on_complete="code"
          target={@myself}
        />
        <p
          role="status"
          class={["text-sm", if(@code, do: "text-success", else: "text-muted-foreground")]}
        >
          {if @code,
            do: dgettext("pages", "Thank you, the number is confirmed."),
            else: dgettext("pages", "The code works for 10 minutes.")}
        </p>
      </.card_content>
    </.card>
    """
  end

  # ---------------------------------------------------------------------------
  # Fourth column

  defp connect_device(assigns) do
    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-6 shadow-xs">
      <.card_content class="grid justify-items-center gap-4 px-5 text-center">
        <div class="rounded-xl bg-white p-3.5 shadow-xs ring-1 ring-black/5">
          <svg
            viewBox="0 0 21 21"
            class="size-36 text-neutral-950"
            role="img"
            aria-label={dgettext("pages", "QR code to link a phone")}
          >
            <path
              fill="currentColor"
              d="M0 0h7v7H0zm1 1v5h5V1zm1 1h3v3H2zm12-2h7v7h-7zm1 1v5h5V1zm1 1h3v3h-3zM0 14h7v7H0zm1 1v5h5v-5zm1 1h3v3H2zM9 0h1v1H9zm2 0h2v1h-2zM8 2h2v1H8zm3 0h1v2h-1zM8 4h1v2H8zm2 1h3v1h-3zM0 8h2v1H0zm3 0h3v1H3zm4 0h2v2H7zm3 0h2v1h-2zm3 0h3v1h-3zm4 0h4v1h-4zM1 10h2v2H1zm3 0h2v1H4zm4 1h2v1H8zm3-1h2v2h-2zm3 1h2v1h-2zm3-1h2v2h-2zm2 2h2v1h-2zM0 12h1v1H0zm4 0h3v1H4zm6 0h1v2h-1zm2 1h3v1h-3zm4 0h2v2h-2zM8 14h2v2H8zm3 1h2v1h-2zm3 0h2v2h-2zm4 0h3v1h-3zM8 17h1v2H8zm2 0h2v2h-2zm3 1h2v1h-2zm3-1h2v2h-2zm3 0h2v1h-2zM9 20h2v1H9zm3 0h3v1h-3zm4-1h2v2h-2zm3 0h2v2h-2z"
            />
          </svg>
        </div>
        <div class="grid gap-1">
          <p class="font-semibold">{dgettext("pages", "Scan to connect your phone")}</p>
          <p class="max-w-56 text-sm text-muted-foreground">
            {dgettext("pages", "Open the app and scan this code to link your device.")}
          </p>
        </div>
      </.card_content>
    </.card>
    """
  end

  attr :id, :string, required: true
  attr :messages, :list, required: true
  attr :myself, :any, required: true

  defp chat(assigns) do
    ~H"""
    <.card class="h-112 gap-0 rounded-2xl border-border/70 py-0 shadow-xs">
      <div class="flex items-center gap-3 border-b px-5 py-4">
        <.avatar>
          <.avatar_fallback>{"HD"}</.avatar_fallback>
        </.avatar>
        <div class="min-w-0 flex-1">
          <p class="text-sm font-medium">{dgettext("pages", "Help desk")}</p>
          <p class="text-sm text-muted-foreground">
            {dgettext("pages", "Usually answers in minutes")}
          </p>
        </div>
        <.live_dot label={dgettext("pages", "Online")} />
      </div>
      <div class="min-h-0 flex-1">
        <.message_scroller id={"#{@id}-chat"}>
          <.message_scroller_viewport>
            <.message_scroller_content id={"#{@id}-chat-list"} class="gap-4 p-5">
              <.message_scroller_item
                :for={m <- @messages}
                id={"#{@id}-#{m.id}"}
                class="[content-visibility:visible]"
              >
                <.message align={if m.mine, do: "end", else: "start"}>
                  <.message_content>
                    <.bubble variant={if m.mine, do: "default", else: "muted"}>
                      <.bubble_content>{message_text(m.text)}</.bubble_content>
                    </.bubble>
                  </.message_content>
                </.message>
              </.message_scroller_item>
            </.message_scroller_content>
          </.message_scroller_viewport>
          <.message_scroller_button />
        </.message_scroller>
      </div>
      <form
        id={"#{@id}-chat-#{length(@messages)}-#{List.last(@messages).id}"}
        phx-submit="send"
        phx-target={@myself}
        class="p-4 pt-2"
      >
        <.input_group>
          <.input_group_input
            id={"#{@id}-chat-text"}
            name="text"
            autocomplete="off"
            maxlength="200"
            placeholder={dgettext("pages", "Write a message")}
            aria-label={dgettext("pages", "Message")}
          />
          <.input_group_addon align="inline-end">
            <.input_group_button
              type="submit"
              variant="default"
              size="icon-xs"
              label={dgettext("pages", "Send")}
            >
              <.icon name="arrow-up" />
            </.input_group_button>
          </.input_group_addon>
        </.input_group>
      </form>
    </.card>
    """
  end

  defp first_messages do
    [
      %{id: "1", mine: false, text: :hello},
      %{id: "2", mine: true, text: :question},
      %{id: "3", mine: false, text: :answer},
      %{id: "4", mine: true, text: :thanks}
    ]
  end

  defp message_text(:hello), do: dgettext("pages", "Hello! How can we help today?")

  defp message_text(:question),
    do: dgettext("pages", "Can you bring my order on Friday instead of Thursday?")

  defp message_text(:answer),
    do: dgettext("pages", "Yes. Friday, between 9 and 12. We call when we are close.")

  defp message_text(:thanks), do: dgettext("pages", "Perfect, thank you.")

  defp message_text(:reply),
    do: dgettext("pages", "Got it. This answer came from the server, over LiveView.")

  defp message_text(text), do: text

  attr :id, :string, required: true

  defp delivery(assigns) do
    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Order 2087")}</.card_title>
        <.card_description>{dgettext("pages", "2 parcels, 6.4 kg")}</.card_description>
        <.card_action>
          <.badge variant="secondary">{dgettext("pages", "On its way")}</.badge>
        </.card_action>
      </.card_header>
      <.card_content class="px-5">
        <.timeline id={"#{@id}-order"} label={dgettext("pages", "Order 2087")}>
          <.timeline_item
            at={~N[2026-11-12 11:20:00]}
            today={~D[2026-11-12]}
            icon="route"
            title={dgettext("pages", "Out for delivery")}
          >
            {dgettext("pages", "The driver has 3 stops before you.")}
          </.timeline_item>
          <.timeline_item
            at={~N[2026-11-12 08:05:00]}
            today={~D[2026-11-12]}
            icon="check"
            title={dgettext("pages", "Packed")}
          />
          <.timeline_item
            at={~N[2026-11-11 16:42:00]}
            today={~D[2026-11-12]}
            icon="credit-card"
            title={dgettext("pages", "Paid")}
          />
        </.timeline>
      </.card_content>
    </.card>
    """
  end

  attr :id, :string, required: true

  defp alerts(assigns) do
    ~H"""
    <.card class="gap-4 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_header class="px-5">
        <.card_title>{dgettext("pages", "Tell me about")}</.card_title>
      </.card_header>
      <.card_content class="grid gap-4 px-5">
        <div :for={{key, title, note, on?} <- alert_rows()} class="flex items-start gap-4">
          <div class="grid flex-1 gap-0.5">
            <.label for={"#{@id}-alert-#{key}"}>{title}</.label>
            <p id={"#{@id}-alert-#{key}-note"} class="text-sm text-muted-foreground">{note}</p>
          </div>
          <.switch
            id={"#{@id}-alert-#{key}"}
            name={key}
            checked={on?}
            aria-describedby={"#{@id}-alert-#{key}-note"}
          />
        </div>
      </.card_content>
    </.card>
    """
  end

  defp alert_rows do
    [
      {"missed", dgettext("pages", "Missed calls"), dgettext("pages", "At once, on this device"),
       true},
      {"orders", dgettext("pages", "New orders"), dgettext("pages", "Once an hour, together"),
       true},
      {"summary", dgettext("pages", "Weekly summary"),
       dgettext("pages", "Monday morning, by email"), false}
    ]
  end

  attr :id, :string, required: true
  attr :stars, :any, required: true
  attr :myself, :any, required: true

  defp feedback(assigns) do
    ~H"""
    <.card class="gap-3 rounded-2xl border-border/70 py-5 shadow-xs">
      <.card_content class="grid justify-items-center gap-3 px-5 text-center">
        <p class="font-semibold">{dgettext("pages", "How was the visit?")}</p>
        <form id={"#{@id}-feedback"} phx-change="rate" phx-target={@myself}>
          <.rating
            id={"#{@id}-stars"}
            name="stars"
            value={@stars}
            label={dgettext("pages", "Stars")}
          />
        </form>
        <p role="status" class="text-sm text-muted-foreground">
          {if @stars,
            do: dgettext("pages", "Thank you for telling us."),
            else: dgettext("pages", "One tap is enough.")}
        </p>
      </.card_content>
    </.card>
    """
  end

  defp money(amount),
    do: amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")
end
