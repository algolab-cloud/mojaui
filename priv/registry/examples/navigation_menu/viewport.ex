defmodule MojaUI.Examples.NavigationMenu.Viewport do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NavigationMenu
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Shared viewport with a server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The shared box changes size as you move between panels.")

  # `viewport` is not patched after it mounts, so a server tick leaves an open
  # panel alone. The links patch the URL (`?page=…`); `remount` follows the
  # page, so the menu is mounted again, closed, with the new `current` link.
  # It follows once the menu has closed and its panel has finished leaving
  # (`@settle` ms): mounting a menu again while a panel is still open or
  # closing can leave the new menu showing a stale panel.
  @settle 400

  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, value: nil, changes: 0, closing: false, mounted: nil)}

  @impl true
  def update(%{settled: true}, socket) do
    {:ok, assign(socket, closing: false, mounted: socket.assigns.page)}
  end

  def update(assigns, socket) do
    socket = assign(socket, assigns)
    page = page(socket.assigns[:params])
    socket = assign(socket, :page, page)

    if socket.assigns.value || socket.assigns.closing do
      {:ok, socket}
    else
      {:ok, assign(socket, :mounted, page)}
    end
  end

  @impl true
  def handle_event("open", %{"item" => item}, socket),
    do: {:noreply, assign(socket, :value, item)}

  def handle_event("close", _params, socket), do: {:noreply, assign(socket, :value, nil)}

  def handle_event("changed", %{"value" => value}, socket) do
    if is_nil(value) do
      Phoenix.LiveView.send_update_after(
        __MODULE__,
        [id: socket.assigns.id, settled: true],
        @settle
      )
    end

    {:noreply,
     assign(socket, value: value, closing: is_nil(value), changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-80 w-full flex-col gap-4">
      <div class="flex flex-wrap justify-center gap-2">
        <.button
          id="nav-viewport-open-billing"
          variant="outline"
          size="sm"
          phx-click="open"
          phx-value-item="billing"
          phx-target={@myself}
        >
          {dgettext("examples", "Open billing")}
        </.button>
        <.button
          id="nav-viewport-close"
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
        <span id="nav-viewport-page" class="font-medium text-foreground">{@page}</span>
        · {dgettext("examples", "Open on the server:")}
        <span id="nav-viewport-value" class="font-medium text-foreground">{@value || "-"}</span>
        <span id="nav-viewport-changes" class="sr-only">{@changes}</span>
        <span id="nav-viewport-tick" class="sr-only">{@tick}</span>
      </p>
      <div class="flex items-start justify-center">
        <.navigation_menu
          id="nav-viewport"
          label={dgettext("examples", "Account")}
          viewport
          remount={@mounted}
          value={@value}
          on_change="changed"
          target={@myself}
        >
          <.navigation_menu_list for="nav-viewport">
            <.navigation_menu_item for="nav-viewport" value="settings">
              <.navigation_menu_trigger for="nav-viewport" value="settings">
                {dgettext("examples", "Settings")}
              </.navigation_menu_trigger>
              <.navigation_menu_content for="nav-viewport" value="settings">
                <ul class="grid w-[220px] gap-1">
                  <li :for={{key, title} <- pages(:settings)}>
                    <.navigation_menu_link
                      for="nav-viewport"
                      patch={"?page=#{key}"}
                      current={@page == key}
                    >
                      {title}
                    </.navigation_menu_link>
                  </li>
                </ul>
              </.navigation_menu_content>
            </.navigation_menu_item>
            <.navigation_menu_item for="nav-viewport" value="billing">
              <.navigation_menu_trigger for="nav-viewport" value="billing">
                {dgettext("examples", "Billing")}
              </.navigation_menu_trigger>
              <.navigation_menu_content for="nav-viewport" value="billing">
                <ul class="grid w-[300px] gap-1">
                  <li :for={{key, title} <- pages(:billing)}>
                    <.navigation_menu_link
                      for="nav-viewport"
                      patch={"?page=#{key}"}
                      current={@page == key}
                    >
                      {title}
                    </.navigation_menu_link>
                  </li>
                </ul>
              </.navigation_menu_content>
            </.navigation_menu_item>
            <.navigation_menu_item for="nav-viewport" value="help">
              <.navigation_menu_link
                for="nav-viewport"
                patch="?page=help"
                current={@page == "help"}
                class={navigation_menu_trigger_style()}
              >
                {dgettext("examples", "Help")}
              </.navigation_menu_link>
            </.navigation_menu_item>
          </.navigation_menu_list>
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
       when p in ~w(profile security notifications plan invoices payment-methods help),
       do: p

  defp page(_params), do: "profile"
end
