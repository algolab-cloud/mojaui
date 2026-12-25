defmodule MojaUI.Examples.Tabs.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Tab chosen by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server knows which tab is open.")

  # The example route sends a tick every second, so browser tests can check
  # that the selected tab and its ARIA survive server patches.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "overview", changes: 0)}

  @impl true
  def handle_event("set", %{"tab" => tab}, socket), do: {:noreply, assign(socket, :value, tab)}

  # on_change: the person's choice.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-4">
      <.tabs id="tabs-server" value={@value} on_change="changed" target={@myself}>
        <.tabs_list for="tabs-server" label={dgettext("examples", "Report")}>
          <.tabs_trigger for="tabs-server" value="overview">
            {dgettext("examples", "Overview")}
          </.tabs_trigger>
          <.tabs_trigger for="tabs-server" value="analytics">
            {dgettext("examples", "Analytics")}
          </.tabs_trigger>
          <.tabs_trigger for="tabs-server" value="reports">
            {dgettext("examples", "Reports")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content
          :for={{value, text} <- panels()}
          for="tabs-server"
          value={value}
          selected={value == @value}
          class="rounded-xl border p-4 text-sm"
        >
          <p>{text}</p>
          <p id={"tabs-server-#{value}-tick"} class="text-muted-foreground">
            {dgettext("examples", "Server updates: %{count}", count: @tick)}
          </p>
        </.tabs_content>
      </.tabs>
      <div class="flex flex-wrap gap-2">
        <.button
          id="tabs-server-set-reports"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-tab="reports"
          phx-target={@myself}
        >
          {dgettext("examples", "Show reports")}
        </.button>
        <.button
          id="tabs-server-set-overview"
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-tab="overview"
          phx-target={@myself}
        >
          {dgettext("examples", "Show overview")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="tabs-server-value" class="font-medium text-foreground">{@value}</span>
        <span id="tabs-server-changes" class="sr-only">{@changes}</span>
      </p>
    </div>
    """
  end

  defp panels do
    [
      {"overview", dgettext("examples", "Calls, visitors and sign-ups for the last 30 days.")},
      {"analytics", dgettext("examples", "Where your visitors come from and what they read.")},
      {"reports", dgettext("examples", "Monthly reports, ready to download.")}
    ]
  end
end
