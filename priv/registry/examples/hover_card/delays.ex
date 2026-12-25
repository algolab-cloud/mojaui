defmodule MojaUI.Examples.HoverCard.Delays do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.HoverCard
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Delays")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Set how long it waits before opening and before closing.")

  # The server sends a tick every second, so the cards are patched while open.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, open: false)}

  @impl true
  def handle_event("server-open", _params, socket), do: {:noreply, assign(socket, :open, true)}
  def handle_event("server-close", _params, socket), do: {:noreply, assign(socket, :open, false)}

  def handle_event("open-change", %{"open" => open}, socket),
    do: {:noreply, assign(socket, :open, open)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-6 text-sm">
      <div class="flex flex-wrap items-center gap-6">
        <.hover_card
          :for={{key, label, delay, close_delay} <- cards()}
          id={"hover-card-#{key}"}
          delay={delay}
          close_delay={close_delay}
        >
          <.hover_card_trigger>
            <a
              id={"hover-card-#{key}-link"}
              href={"##{key}"}
              class="font-medium underline underline-offset-4"
            >
              {label}
            </a>
          </.hover_card_trigger>
          <.hover_card_content>
            <p>
              {dgettext("examples", "Opens after %{open} ms, closes %{close} ms after you leave.",
                open: delay,
                close: close_delay
              )}
            </p>
          </.hover_card_content>
        </.hover_card>
      </div>
      <div class="flex flex-wrap items-center gap-4">
        <.hover_card
          id="hover-card-server"
          open={@open}
          on_open_change="open-change"
          target={@myself}
        >
          <.hover_card_trigger>
            <a
              id="hover-card-server-link"
              href="#server"
              class="font-medium underline underline-offset-4"
            >
              {dgettext("examples", "Server card")}
            </a>
          </.hover_card_trigger>
          <.hover_card_content>
            <p>{dgettext("examples", "The server can open this card too.")}</p>
          </.hover_card_content>
        </.hover_card>
        <.button
          id="hover-card-server-open"
          variant="outline"
          size="sm"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="hover-card-server-close"
          variant="outline"
          size="sm"
          phx-click="server-close"
          phx-target={@myself}
        >
          {dgettext("examples", "Close from the server")}
        </.button>
      </div>
      <p id="hover-card-server-state" class="text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the card open."),
          else: dgettext("examples", "The server sees the card closed.")}
      </p>
      <p id="hover-card-tick" class="text-xs text-muted-foreground">
        {dgettext("examples", "Server updates: %{count}", count: @tick)}
      </p>
    </div>
    """
  end

  defp cards do
    [
      {"instant", dgettext("examples", "No delay"), 0, 0},
      {"default", dgettext("examples", "Default delay"), 700, 300},
      {"slow", dgettext("examples", "Long delay"), 1200, 600}
    ]
  end
end
