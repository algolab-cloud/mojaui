defmodule MojaUIDocsWeb.ThemePreviewLive do
  @moduledoc """
  What the theme builder shows, `/theme-preview/:scene`: a page without the site's frame,
  made of registry components only, so it looks as an app with this theme would.

  `preset` gives the first theme and `theme` the mode; the builder writes later themes into the
  page. The controls work in the browser and send nothing that matters.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  # The site is built with the registry's parts, not with the generated ones.
  import MojaUIDocsWeb.CoreComponents, only: []

  import MojaUI.Components.{
    Alert,
    Avatar,
    Badge,
    BarList,
    Bubble,
    Button,
    Calendar,
    Card,
    Chart,
    Checkbox,
    Dialog,
    DropdownMenu,
    Field,
    Icon,
    InputOtp,
    Item,
    Popover,
    Progress,
    RadioGroup,
    Select,
    Separator,
    Sidebar,
    Slider,
    Stat,
    Switch,
    Table,
    Tabs,
    Textarea,
    Tooltip
  }

  import MojaUIDocsWeb.PageIcons

  # The docs app's own `input` has the same name.
  alias MojaUI.Components.{DropdownMenuExtras, Input}
  alias MojaUI.Theme

  @scenes ~w(cards dashboard forms)

  @doc "The scenes, the first one shown first."
  @spec scenes() :: [String.t()]
  def scenes, do: @scenes

  @impl true
  def mount(%{"scene" => scene} = params, _session, socket) when scene in @scenes do
    theme =
      case Theme.decode(params["preset"]) do
        {:ok, theme} -> theme
        {:error, _} -> %Theme{}
      end

    {:ok,
     socket
     |> assign(:scene, scene)
     |> assign(:theme, if(params["theme"] in ~w(light dark), do: params["theme"]))
     |> assign(:page_title, dgettext("docs", "Preview"))
     |> assign(:preview_css, MojaUIDocsWeb.Plugs.SiteTheme.style(theme)), layout: false}
  end

  def mount(%{"scene" => scene}, _session, _socket),
    do: raise(MojaUIDocs.NotFoundError, "no preview #{inspect(scene)}")

  @impl true
  def handle_params(_params, _uri, socket), do: {:noreply, socket}

  @impl true
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  # The builder shows one or two of these pages in frames beside its own `<main>`.
  defp main_name("light"), do: dgettext("docs", "Preview, light")
  defp main_name("dark"), do: dgettext("docs", "Preview, dark")
  defp main_name(_site), do: dgettext("docs", "Preview")

  @impl true
  def render(%{scene: "cards"} = assigns) do
    ~H"""
    <main
      id="scene-cards"
      aria-label={main_name(@theme)}
      class="gap-6 bg-muted/50 p-4 *:mb-6 *:break-inside-avoid sm:columns-2 md:p-6 lg:columns-3"
    >
      <h1 class="sr-only">{dgettext("docs", "Cards")}</h1>
      <.payments />
      <.payout />
      <.goals />
      <.team />
      <.messages />
      <.calls />
      <.days />
      <.notify />
      <.code />
      <.notices />
    </main>
    """
  end

  def render(%{scene: "dashboard"} = assigns) do
    ~H"""
    <.sidebar_provider id="scene-dashboard" class="min-h-svh" style="--sidebar-width: 13rem">
      <.sidebar
        id="scene-sidebar"
        collapsible="none"
        label={dgettext("docs", "Shop")}
        class="hidden min-h-svh border-e lg:flex"
      >
        <.sidebar_header>
          <div class="flex items-center gap-2 p-2 text-sm font-semibold">
            <span class="grid size-8 place-items-center rounded-md bg-sidebar-primary text-sidebar-primary-foreground">
              <.icon name="star" />
            </span>
            {dgettext("docs", "Corner shop")}
          </div>
        </.sidebar_header>
        <.sidebar_content>
          <.sidebar_group>
            <.sidebar_group_label>{dgettext("docs", "Today")}</.sidebar_group_label>
            <.sidebar_menu>
              <.sidebar_menu_item :for={{name, count, current} <- places()}>
                <.sidebar_menu_button current={current}>{name}</.sidebar_menu_button>
                <.sidebar_menu_badge :if={count}>{count}</.sidebar_menu_badge>
              </.sidebar_menu_item>
            </.sidebar_menu>
          </.sidebar_group>
        </.sidebar_content>
      </.sidebar>
      <.sidebar_inset aria-label={main_name(@theme)}>
        <header class="flex flex-wrap items-center gap-3 border-b px-4 py-3 md:px-6">
          <h1 class="me-auto text-lg font-semibold">{dgettext("docs", "Sales")}</h1>
          <.button variant="outline" size="sm">
            <.icon name="download" /> {dgettext("docs", "Export")}
          </.button>
          <.button size="sm"><.icon name="plus" /> {dgettext("docs", "New sale")}</.button>
        </header>
        <div class="grid gap-6 p-4 md:p-6">
          <.stat_band id="scene-stats" cols={4}>
            <.stat
              label={dgettext("docs", "Sales")}
              value="4.2M"
              unit="TZS"
              delta="12%"
              delta_dir="up"
            />
            <.stat label={dgettext("docs", "Orders")} value="318" delta="4%" delta_dir="up" />
            <.stat
              label={dgettext("docs", "Returned")}
              value="6"
              delta="2%"
              delta_dir="up"
              delta_good="down"
            />
            <.stat
              label={dgettext("docs", "Answer time")}
              value="1.8"
              unit={dgettext("docs", "min")}
              delta="9%"
              delta_dir="down"
              delta_good="down"
            />
          </.stat_band>
          <div class="grid gap-6 lg:grid-cols-3">
            <.card class="min-w-0 lg:col-span-2">
              <.card_header>
                <.card_title>{dgettext("docs", "Sales by place")}</.card_title>
                <.card_description>
                  {dgettext("docs", "The last six months, in millions")}
                </.card_description>
              </.card_header>
              <.card_content>
                <.chart
                  id="scene-area"
                  class="h-64"
                  label={dgettext("docs", "Sales by place")}
                  headers={[dgettext("docs", "Month") | Enum.map(places_sold(), &elem(&1, 0))]}
                  rows={rows(places_sold())}
                  options={area(places_sold())}
                />
              </.card_content>
            </.card>
            <.card class="min-w-0">
              <.card_header>
                <.card_title>{dgettext("docs", "How people pay")}</.card_title>
                <.card_description>{dgettext("docs", "Orders this month")}</.card_description>
              </.card_header>
              <.card_content>
                <.chart
                  id="scene-donut"
                  class="h-64"
                  label={dgettext("docs", "How people pay")}
                  headers={[dgettext("docs", "Way"), dgettext("docs", "Orders")]}
                  rows={Enum.map(ways(), &Tuple.to_list/1)}
                  options={donut(ways())}
                />
              </.card_content>
            </.card>
          </div>
          <div class="grid gap-6 lg:grid-cols-3">
            <.card class="min-w-0 lg:col-span-2">
              <.card_header>
                <.card_title>{dgettext("docs", "Latest orders")}</.card_title>
              </.card_header>
              <.card_content>
                <.orders />
              </.card_content>
            </.card>
            <.card class="min-w-0">
              <.card_content>
                <.bar_list
                  id="scene-goods"
                  title={dgettext("docs", "Best sold")}
                  note={dgettext("docs", "pieces")}
                  items={[
                    %{label: dgettext("docs", "Rice, 5 kg"), value: 142},
                    %{label: dgettext("docs", "Cooking oil"), value: 97},
                    %{label: dgettext("docs", "Sugar, 1 kg"), value: 88},
                    %{label: dgettext("docs", "Tea"), value: 41},
                    %{label: dgettext("docs", "Soap"), value: 33}
                  ]}
                />
              </.card_content>
            </.card>
          </div>
        </div>
      </.sidebar_inset>
    </.sidebar_provider>
    """
  end

  def render(%{scene: "forms"} = assigns) do
    ~H"""
    <main
      id="scene-forms"
      aria-label={main_name(@theme)}
      class="grid items-start gap-6 p-4 md:grid-cols-2 md:p-6 lg:grid-cols-3"
    >
      <%!-- The open menu comes first: in one column it would cover the form above it. --%>
      <h1 class="sr-only">{dgettext("docs", "Forms")}</h1>
      <div class="grid gap-6">
        <.card>
          <.card_header>
            <.card_title>{dgettext("docs", "Menus")}</.card_title>
            <.card_description>
              {dgettext("docs", "Open them: these are the real parts.")}
            </.card_description>
          </.card_header>
          <.card_content class="grid min-h-80 content-start gap-4">
            <.menu />
          </.card_content>
        </.card>
        <.card>
          <.card_content class="grid gap-4">
            <.select
              id="scene-place"
              name="place"
              label={dgettext("docs", "Place")}
              placeholder={dgettext("docs", "Choose a place")}
              options={Enum.map(places_sold(), fn {name, _} -> {name, name} end)}
              class="w-full"
            />
            <div class="flex flex-wrap gap-2">
              <.window />
              <.popover id="scene-popover">
                <.popover_trigger for="scene-popover">{dgettext("docs", "Popover")}</.popover_trigger>
                <.popover_content for="scene-popover">
                  <.popover_header>
                    <.popover_title for="scene-popover">
                      {dgettext("docs", "Opening hours")}
                    </.popover_title>
                    <.popover_description for="scene-popover">
                      {dgettext("docs", "Monday to Saturday, 8 to 18.")}
                    </.popover_description>
                  </.popover_header>
                </.popover_content>
              </.popover>
              <.tooltip id="scene-tooltip">
                <.tooltip_trigger>
                  <.button variant="outline" size="icon" label={dgettext("docs", "Download")}>
                    <.icon name="download" />
                  </.button>
                </.tooltip_trigger>
                <.tooltip_content>{dgettext("docs", "Download")}</.tooltip_content>
              </.tooltip>
            </div>
          </.card_content>
        </.card>
      </div>

      <.card>
        <.card_header>
          <.card_title>{dgettext("docs", "New customer")}</.card_title>
          <.card_description>
            {dgettext("docs", "Name and number are enough to begin.")}
          </.card_description>
        </.card_header>
        <.card_content>
          <form id="customer-form" phx-submit="save" class="grid gap-5">
            <.field :let={c} id="customer-name" label={dgettext("docs", "Full name")}>
              <Input.input {c} placeholder={dgettext("docs", "As on the invoice")} />
            </.field>
            <.field
              :let={c}
              id="customer-phone"
              label={dgettext("docs", "Phone")}
              description={dgettext("docs", "We send the receipt here.")}
            >
              <Input.input {c} type="tel" value="0712 000 000" />
            </.field>
            <.field
              :let={c}
              id="customer-mail"
              label={dgettext("docs", "E-mail")}
              errors={[dgettext("docs", "This is not an e-mail address.")]}
            >
              <Input.input {c} value="asha@" />
            </.field>
            <.field :let={c} id="customer-note" label={dgettext("docs", "Note")}>
              <.textarea {c} placeholder={dgettext("docs", "Where to deliver, when to call")} />
            </.field>
            <label class="flex items-center gap-2 text-sm">
              <.checkbox id="customer-agree" name="agree" checked />
              {dgettext("docs", "May get news from us")}
            </label>
            <div class="flex flex-wrap justify-end gap-2">
              <.button variant="ghost">{dgettext("docs", "Cancel")}</.button>
              <.button type="submit">{dgettext("docs", "Save")}</.button>
            </div>
          </form>
        </.card_content>
      </.card>

      <div class="grid gap-6">
        <.card>
          <.card_header>
            <.card_title>{dgettext("docs", "Plan")}</.card_title>
          </.card_header>
          <.card_content class="grid gap-5">
            <.radio_group
              id="scene-plan"
              name="plan"
              value="shop"
              aria-label={dgettext("docs", "Plan")}
            >
              <:item
                value="stall"
                label={dgettext("docs", "Stall")}
                description={dgettext("docs", "One person, one phone")}
              />
              <:item
                value="shop"
                label={dgettext("docs", "Shop")}
                description={dgettext("docs", "Up to five people")}
              />
              <:item
                value="chain"
                label={dgettext("docs", "Chain")}
                description={dgettext("docs", "Several places")}
              />
            </.radio_group>
            <.separator />
            <.toggles />
          </.card_content>
        </.card>
        <.buttons />
        <.alert variant="destructive">
          <:icon><.icon name="triangle-alert" /></:icon>
          <.alert_title>{dgettext("docs", "The payment did not go through")}</.alert_title>
          <.alert_description>
            {dgettext("docs", "Nothing was taken. Try again in a minute.")}
          </.alert_description>
        </.alert>
      </div>
    </main>
    """
  end

  ## Cards

  defp payments(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Payments received")}</.card_title>
        <.card_description>{dgettext("docs", "The last six months, in millions")}</.card_description>
      </.card_header>
      <.card_content class="grid gap-4">
        <.chart
          id="scene-bars"
          class="h-48"
          label={dgettext("docs", "Payments received")}
          headers={[dgettext("docs", "Month"), "TZS"]}
          rows={Enum.zip_with(months(), [2.1, 2.9, 2.4, 3.4, 1.9, 4.2], &[&1, &2])}
          options={
            %{
              tooltip: %{trigger: "axis"},
              grid: %{left: 0, right: 0, top: 8, bottom: 0, containLabel: true},
              xAxis: %{type: "category", data: months()},
              yAxis: %{type: "value", show: false},
              series: [
                %{type: "bar", data: [2.1, 2.9, 2.4, 3.4, 1.9, 4.2], itemStyle: %{borderRadius: 4}}
              ]
            }
          }
        />
        <div class="grid grid-cols-2 gap-3">
          <div class="rounded-md bg-muted p-3">
            <p class="flex items-center gap-1.5 text-xs text-muted-foreground">
              <.page_icon name="calendar-days" class="size-3.5" /> {dgettext("docs", "Next payout")}
            </p>
            <p class="font-semibold">{dgettext("docs", "Friday")}</p>
          </div>
          <div class="rounded-md bg-muted p-3">
            <p class="flex items-center gap-1.5 text-xs text-muted-foreground">
              <.page_icon name="wallet" class="size-3.5" /> {dgettext("docs", "Waiting")}
            </p>
            <p class="font-semibold tabular-nums">TZS 640,000</p>
          </div>
        </div>
      </.card_content>
      <.card_footer>
        <.button class="w-full">{dgettext("docs", "See the whole report")}</.button>
      </.card_footer>
    </.card>
    """
  end

  defp payout(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "When to pay out")}</.card_title>
        <.card_description>
          {dgettext("docs", "Money leaves when the balance reaches this much.")}
        </.card_description>
      </.card_header>
      <.card_content class="grid gap-5">
        <.select
          id="scene-currency"
          name="currency"
          label={dgettext("docs", "Currency")}
          value="tzs"
          options={[
            {dgettext("docs", "Tanzanian shilling"), "tzs"},
            {dgettext("docs", "Kenyan shilling"), "kes"},
            {dgettext("docs", "US dollar"), "usd"}
          ]}
          class="w-full"
        />
        <div class="grid gap-3">
          <div class="flex items-baseline justify-between">
            <label for="scene-least" class="text-sm font-medium">{dgettext("docs", "Least amount")}</label>
            <span class="text-xl font-semibold tabular-nums">250,000</span>
          </div>
          <.slider id="scene-least" name="least" value={25} />
        </div>
        <.field :let={c} id="scene-note" label={dgettext("docs", "Note")}>
          <.textarea {c} placeholder={dgettext("docs", "For the bank statement")} />
        </.field>
      </.card_content>
      <.card_footer class="gap-2">
        <.button class="flex-1">{dgettext("docs", "Save")}</.button>
        <.button variant="outline" class="flex-1">{dgettext("docs", "Cancel")}</.button>
      </.card_footer>
    </.card>
    """
  end

  defp goals(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Savings")}</.card_title>
        <.card_action>
          <.badge variant="secondary">{dgettext("docs", "2 of 3 on time")}</.badge>
        </.card_action>
      </.card_header>
      <.card_content class="grid gap-5">
        <div :for={{icon, name, saved, share} <- goals()} class="flex items-center gap-3">
          <span class="grid size-9 shrink-0 place-items-center rounded-md bg-muted">
            <.page_icon name={icon} class="size-4" />
          </span>
          <div class="grid min-w-0 flex-1 gap-2">
            <div class="flex items-baseline justify-between gap-2 text-sm">
              <span class="font-medium">{name}</span>
              <span class="text-muted-foreground tabular-nums">{saved}</span>
            </div>
            <.progress value={share} label={name} />
          </div>
        </div>
      </.card_content>
    </.card>
    """
  end

  defp team(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Team")}</.card_title>
        <.card_description>
          {dgettext("docs", "Who may see sales and answer customers")}
        </.card_description>
      </.card_header>
      <.card_content>
        <.item_group>
          <.item :for={{initials, name, role, variant} <- people()} size="sm" class="px-0">
            <.item_media>
              <.avatar>
                <.avatar_fallback>{initials}</.avatar_fallback>
              </.avatar>
            </.item_media>
            <.item_content>
              <.item_title>{name}</.item_title>
              <.item_description>{role}</.item_description>
            </.item_content>
            <.item_actions>
              <.badge variant={variant}>
                {if variant == "outline",
                  do: dgettext("docs", "Invited"),
                  else: dgettext("docs", "Active")}
              </.badge>
            </.item_actions>
          </.item>
        </.item_group>
      </.card_content>
      <.card_footer>
        <.button variant="secondary" class="w-full">
          <.icon name="plus" /> {dgettext("docs", "Invite someone")}
        </.button>
      </.card_footer>
    </.card>
    """
  end

  defp messages(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Messages")}</.card_title>
      </.card_header>
      <.card_content class="flex flex-col gap-3">
        <.bubble variant="muted">
          <.bubble_content>{dgettext("docs", "Hello, is my order ready?")}</.bubble_content>
        </.bubble>
        <.bubble align="end">
          <.bubble_content>{dgettext("docs", "It leaves the shop at two o'clock.")}</.bubble_content>
        </.bubble>
        <.bubble variant="muted">
          <.bubble_content>{dgettext("docs", "Thank you!")}</.bubble_content>
        </.bubble>
        <form id="scene-reply" phx-submit="send" class="flex gap-2 pt-2">
          <Input.input
            id="scene-reply-text"
            name="text"
            value=""
            aria-label={dgettext("docs", "Your answer")}
            placeholder={dgettext("docs", "Write an answer")}
          />
          <.button type="submit">{dgettext("docs", "Send")}</.button>
        </form>
      </.card_content>
    </.card>
    """
  end

  defp calls(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Calls today")}</.card_title>
      </.card_header>
      <.card_content>
        <.tabs id="scene-calls" value="all">
          <.tabs_list for="scene-calls" label={dgettext("docs", "Calls")} class="w-full">
            <.tabs_trigger for="scene-calls" value="all">{dgettext("docs", "All")}</.tabs_trigger>
            <.tabs_trigger for="scene-calls" value="missed">
              {dgettext("docs", "Missed")}
            </.tabs_trigger>
          </.tabs_list>
          <.tabs_content for="scene-calls" value="all" selected>
            <.call_rows calls={calls_today()} />
          </.tabs_content>
          <.tabs_content for="scene-calls" value="missed">
            <.call_rows calls={Enum.filter(calls_today(), &(elem(&1, 3) == :missed))} />
          </.tabs_content>
        </.tabs>
      </.card_content>
    </.card>
    """
  end

  attr :calls, :list, required: true

  defp call_rows(assigns) do
    ~H"""
    <ul class="divide-y text-sm">
      <li :for={{name, time, length, state} <- @calls} class="flex items-center gap-3 py-2.5">
        <.page_icon
          name={if state == :missed, do: "phone-missed", else: "phone-incoming"}
          class={if state == :missed, do: "size-4 text-destructive", else: "size-4 text-success"}
        />
        <span class="min-w-0 flex-1 truncate font-medium">{name}</span>
        <span class="text-muted-foreground tabular-nums">{length}</span>
        <span class="tabular-nums">{time}</span>
      </li>
    </ul>
    """
  end

  defp days(assigns) do
    ~H"""
    <.card class="items-center">
      <.calendar
        id="scene-days"
        value="2027-01-14"
        month="2027-01-01"
        today="2027-01-12"
        aria-label={dgettext("docs", "Delivery day")}
        class="bg-transparent p-0"
      />
    </.card>
    """
  end

  defp notify(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Tell me about")}</.card_title>
      </.card_header>
      <.card_content><.toggles /></.card_content>
    </.card>
    """
  end

  defp toggles(assigns) do
    ~H"""
    <div class="grid gap-4">
      <label :for={{id, icon, name, on} <- alerts()} class="flex items-center gap-3 text-sm">
        <.page_icon name={icon} class="size-4 text-muted-foreground" />
        <span class="flex-1">{name}</span> <.switch id={"scene-" <> id} name={id} checked={on} />
      </label>
    </div>
    """
  end

  defp code(assigns) do
    ~H"""
    <.card>
      <.card_header>
        <.card_title>{dgettext("docs", "Check your phone")}</.card_title>
        <.card_description>
          {dgettext("docs", "We sent six numbers to 0712 000 000.")}
        </.card_description>
      </.card_header>
      <.card_content class="grid gap-3">
        <.input_otp
          id="scene-code"
          name="code"
          value="482"
          label={dgettext("docs", "Code")}
        />
        <p class="text-sm text-muted-foreground">
          {dgettext("docs", "Nothing came?")}
          <a href="#scene-cards" class="font-medium text-link underline underline-offset-4">
            {dgettext("docs", "Send again")}
          </a>
        </p>
      </.card_content>
    </.card>
    """
  end

  defp notices(assigns) do
    ~H"""
    <div class="grid gap-4">
      <.alert>
        <:icon><.icon name="info" class="text-info" /></:icon>
        <.alert_title>{dgettext("docs", "Stock is counted on Sunday")}</.alert_title>
        <.alert_description>{dgettext("docs", "The shop opens an hour later.")}</.alert_description>
      </.alert>
      <.buttons />
    </div>
    """
  end

  defp buttons(assigns) do
    ~H"""
    <.card>
      <.card_content class="flex flex-wrap items-center gap-2">
        <.button size="sm">{dgettext("docs", "Pay")}</.button>
        <.button size="sm" variant="secondary">{dgettext("docs", "Later")}</.button>
        <.button size="sm" variant="outline">{dgettext("docs", "Details")}</.button>
        <.button size="sm" variant="destructive">{dgettext("docs", "Delete")}</.button>
        <.button size="sm" variant="ghost">{dgettext("docs", "Skip")}</.button>
        <.button size="sm" variant="link">{dgettext("docs", "Help")}</.button>
        <.badge>{dgettext("docs", "New")}</.badge>
        <.badge variant="secondary">{dgettext("docs", "Paid")}</.badge>
        <.badge variant="outline">{dgettext("docs", "Draft")}</.badge>
        <.badge variant="destructive">{dgettext("docs", "Late")}</.badge>
      </.card_content>
    </.card>
    """
  end

  ## Dashboard

  defp orders(assigns) do
    ~H"""
    <.table label={dgettext("docs", "Latest orders")}>
      <.table_header>
        <.table_row>
          <.table_head>{dgettext("docs", "Order")}</.table_head>
          <.table_head>{dgettext("docs", "Customer")}</.table_head>
          <.table_head>{dgettext("docs", "State")}</.table_head>
          <.table_head class="text-end">TZS</.table_head>
        </.table_row>
      </.table_header>
      <.table_body>
        <.table_row :for={{number, name, state, amount} <- latest()}>
          <.table_cell class="font-medium tabular-nums">{number}</.table_cell>
          <.table_cell>{name}</.table_cell>
          <.table_cell>
            <.badge variant={badge_of(state)}>{state_name(state)}</.badge>
          </.table_cell>
          <.table_cell class="text-end tabular-nums">{amount}</.table_cell>
        </.table_row>
      </.table_body>
    </.table>
    """
  end

  defp badge_of(:paid), do: "default"
  defp badge_of(:sent), do: "secondary"
  defp badge_of(:draft), do: "outline"
  defp badge_of(:late), do: "destructive"

  defp state_name(:paid), do: dgettext("docs", "Paid")
  defp state_name(:sent), do: dgettext("docs", "Sent")
  defp state_name(:draft), do: dgettext("docs", "Draft")
  defp state_name(:late), do: dgettext("docs", "Late")

  ## Menus

  defp menu(assigns) do
    ~H"""
    <.dropdown_menu id="scene-menu" open>
      <.dropdown_menu_trigger class="w-fit">
        <span class="inline-flex h-9 items-center gap-2 rounded-md border bg-background px-4 text-sm font-medium shadow-xs dark:border-input dark:bg-input/30">
          {dgettext("docs", "Order 1042")} <.icon name="chevron-down" />
        </span>
      </.dropdown_menu_trigger>
      <.dropdown_menu_content class="w-56">
        <.dropdown_menu_label>{dgettext("docs", "Order")}</.dropdown_menu_label>
        <.dropdown_menu_item>
          <.icon name="check" /> {dgettext("docs", "Mark as paid")}
          <.dropdown_menu_shortcut>⌘P</.dropdown_menu_shortcut>
        </.dropdown_menu_item>
        <.dropdown_menu_item>
          <.icon name="download" /> {dgettext("docs", "Receipt")}
          <.dropdown_menu_shortcut>⌘R</.dropdown_menu_shortcut>
        </.dropdown_menu_item>
        <.dropdown_menu_separator />
        <DropdownMenuExtras.dropdown_menu_checkbox_item value="urgent" checked>
          {dgettext("docs", "Urgent")}
        </DropdownMenuExtras.dropdown_menu_checkbox_item>
        <.dropdown_menu_separator />
        <.dropdown_menu_item variant="destructive">
          <.icon name="x" /> {dgettext("docs", "Cancel the order")}
        </.dropdown_menu_item>
      </.dropdown_menu_content>
    </.dropdown_menu>
    """
  end

  defp window(assigns) do
    ~H"""
    <.dialog id="scene-dialog">
      <.dialog_trigger for="scene-dialog" variant="outline">
        {dgettext("docs", "Dialog")}
      </.dialog_trigger>
      <.dialog_content for="scene-dialog">
        <.dialog_header>
          <.dialog_title for="scene-dialog">{dgettext("docs", "Close the till?")}</.dialog_title>
          <.dialog_description for="scene-dialog">
            {dgettext("docs", "Sales after this count for tomorrow.")}
          </.dialog_description>
        </.dialog_header>
        <.field :let={c} id="scene-cash" label={dgettext("docs", "Cash counted")}>
          <Input.input {c} inputmode="numeric" value="318,500" />
        </.field>
        <.dialog_footer>
          <.dialog_close for="scene-dialog">
            <.button variant="outline">{dgettext("docs", "Cancel")}</.button>
          </.dialog_close>
          <.dialog_close for="scene-dialog" id="scene-dialog-done">
            <.button>{dgettext("docs", "Close the till")}</.button>
          </.dialog_close>
        </.dialog_footer>
      </.dialog_content>
    </.dialog>
    """
  end

  ## What the scenes talk about. Invented; the names are common first names.

  defp months do
    [
      dgettext("docs", "Jan"),
      dgettext("docs", "Feb"),
      dgettext("docs", "Mar"),
      dgettext("docs", "Apr"),
      dgettext("docs", "May"),
      dgettext("docs", "Jun")
    ]
  end

  defp places_sold do
    [
      {dgettext("docs", "Market"), [1.1, 1.3, 1.2, 1.7, 1.5, 1.9]},
      {dgettext("docs", "Town"), [0.8, 0.9, 1.2, 1.1, 1.4, 1.3]},
      {dgettext("docs", "Online"), [0.2, 0.4, 0.5, 0.7, 0.8, 1.0]}
    ]
  end

  defp rows(series) do
    for {month, i} <- Enum.with_index(months()),
        do: [month | Enum.map(series, fn {_, values} -> Enum.at(values, i) end)]
  end

  defp area(series) do
    %{
      tooltip: %{trigger: "axis"},
      legend: %{bottom: 0},
      grid: %{left: 0, right: 16, top: 8, bottom: 32, containLabel: true},
      xAxis: %{type: "category", data: months(), boundaryGap: false},
      yAxis: %{type: "value"},
      series:
        for {name, values} <- series do
          %{
            name: name,
            type: "line",
            smooth: true,
            symbol: "none",
            data: values,
            areaStyle: %{opacity: 0.14}
          }
        end
    }
  end

  defp ways do
    [
      {dgettext("docs", "Mobile money"), 168},
      {dgettext("docs", "Cash"), 84},
      {dgettext("docs", "Card"), 38},
      {dgettext("docs", "Bank"), 20},
      {dgettext("docs", "Credit"), 8}
    ]
  end

  defp donut(ways) do
    %{
      tooltip: %{trigger: "item"},
      legend: %{bottom: 0},
      series: [
        %{
          type: "pie",
          radius: ["48%", "72%"],
          center: ["50%", "42%"],
          label: %{show: false},
          data: for({name, value} <- ways, do: %{name: name, value: value})
        }
      ]
    }
  end

  defp places do
    [
      {dgettext("docs", "Sales"), nil, true},
      {dgettext("docs", "Orders"), "12", false},
      {dgettext("docs", "Customers"), nil, false},
      {dgettext("docs", "Messages"), "3", false},
      {dgettext("docs", "Stock"), nil, false}
    ]
  end

  defp goals do
    [
      {"refrigerator", dgettext("docs", "New fridge"), "TZS 910,000", 65},
      {"graduation-cap", dgettext("docs", "School fees"), "TZS 480,000", 82},
      {"store", dgettext("docs", "Second shop"), "TZS 2,150,000", 24}
    ]
  end

  defp people do
    [
      {"AS", "Asha", dgettext("docs", "Owner"), "secondary"},
      {"JU", "Juma", dgettext("docs", "Seller"), "secondary"},
      {"NE", "Neema", dgettext("docs", "Books"), "outline"}
    ]
  end

  defp calls_today do
    [
      {"Baraka", "09:12", "3:40", :answered},
      {"0713 000 000", "10:05", "–", :missed},
      {"Rehema", "11:31", "1:12", :answered},
      {"Salim", "13:20", "–", :missed}
    ]
  end

  defp alerts do
    [
      {"new-order", "package", dgettext("docs", "A new order"), true},
      {"missed-call", "phone-missed", dgettext("docs", "A missed call"), true},
      {"low-stock", "package-open", dgettext("docs", "Little stock left"), false}
    ]
  end

  defp latest do
    [
      {"1042", "Asha", :paid, "84,000"},
      {"1041", "Baraka", :sent, "126,500"},
      {"1040", "Rehema", :late, "37,000"},
      {"1039", "Salim", :draft, "12,800"},
      {"1038", "Neema", :paid, "240,000"}
    ]
  end
end
