defmodule MojaUI.Examples.NavigationMenu.ServerState do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Current page and open panel from the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server knows which panel is open.")

  # The example route sends a tick every second, so browser tests can check
  # that an open panel survives server patches. The links patch the URL
  # (`?page=…`); the route passes the query as `params`, and the link for that
  # page is `current`. `value` is the open panel, set by the buttons or by the
  # person (`on_change`).
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  @impl true
  def handle_event("open", %{"item" => item}, socket),
    do: {:noreply, assign(socket, :value, item)}

  def handle_event("close", _params, socket), do: {:noreply, assign(socket, :value, nil)}

  # on_change: the person's choice.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, page(assigns[:params]))

    ~H"""
    <div id={@id} class="flex min-h-80 w-full flex-col gap-4">
      <div class="flex flex-wrap justify-center gap-2">
        <.button
          id="nav-server-open-billing"
          variant="outline"
          size="sm"
          phx-click="open"
          phx-value-item="billing"
          phx-target={@myself}
        >
          {dgettext("examples", "Open billing")}
        </.button>
        <.button
          id="nav-server-close"
          variant="outline"
          size="sm"
          phx-click="close"
          phx-target={@myself}
        >
          {dgettext("examples", "Close")}
        </.button>
      </div>
      <p class="text-center text-sm text-muted-foreground">
        {dgettext("examples", "Page:")}
        <span id="nav-server-page" class="font-medium text-foreground">{@page}</span>
        · {dgettext("examples", "Open on the server:")}
        <span id="nav-server-value" class="font-medium text-foreground">{@value || "-"}</span>
        <span id="nav-server-changes" class="sr-only">{@changes}</span>
        <span id="nav-server-tick" class="sr-only">{@tick}</span>
      </p>
      <div class="flex items-start justify-center">
        <.navigation_menu
          id="nav-server"
          label={dgettext("examples", "Account")}
          value={@value}
          on_change="changed"
          target={@myself}
        >
          <.navigation_menu_list for="nav-server">
            <.navigation_menu_item for="nav-server" value="settings">
              <.navigation_menu_trigger for="nav-server" value="settings">
                {dgettext("examples", "Settings")}
              </.navigation_menu_trigger>
              <.navigation_menu_content for="nav-server" value="settings">
                <ul class="grid w-[220px] gap-1">
                  <li :for={{key, title} <- pages(:settings)}>
                    <.navigation_menu_link
                      for="nav-server"
                      patch={"?page=#{key}"}
                      current={@page == key}
                    >
                      {title}
                    </.navigation_menu_link>
                  </li>
                </ul>
              </.navigation_menu_content>
            </.navigation_menu_item>
            <.navigation_menu_item for="nav-server" value="billing">
              <.navigation_menu_trigger for="nav-server" value="billing">
                {dgettext("examples", "Billing")}
              </.navigation_menu_trigger>
              <.navigation_menu_content for="nav-server" value="billing">
                <ul class="grid w-[220px] gap-1">
                  <li :for={{key, title} <- pages(:billing)}>
                    <.navigation_menu_link
                      for="nav-server"
                      patch={"?page=#{key}"}
                      current={@page == key}
                    >
                      {title}
                    </.navigation_menu_link>
                  </li>
                </ul>
              </.navigation_menu_content>
            </.navigation_menu_item>
            <.navigation_menu_item for="nav-server" value="help">
              <.navigation_menu_link
                for="nav-server"
                patch="?page=help"
                current={@page == "help"}
                class={navigation_menu_trigger_style()}
              >
                {dgettext("examples", "Help")}
              </.navigation_menu_link>
            </.navigation_menu_item>
          </.navigation_menu_list>
          <.navigation_menu_indicator for="nav-server" />
        </.navigation_menu>
      </div>
    </div>
    """
  end

  defp pages(:settings) do
    [
      {"profile", dgettext("examples", "Profile")},
      {"security", dgettext("examples", "Security")},
      {"notifications", dgettext("examples", "Notifications")}
    ]
  end

  defp pages(:billing) do
    [
      {"plan", dgettext("examples", "Plan")},
      {"invoices", dgettext("examples", "Invoices")},
      {"payment-methods", dgettext("examples", "Payment methods")}
    ]
  end

  defp page(%{"page" => p})
       when p in ~w(profile security notifications plan invoices payment-methods help), do: p

  defp page(_params), do: "profile"
end
