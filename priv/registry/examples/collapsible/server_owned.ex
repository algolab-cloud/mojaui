defmodule MojaUI.Examples.Collapsible.ServerOwned do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Owned by the server")

  def description,
    do: dgettext("examples", "The server owns the open state.")

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, open: false, changes: 0)}

  def handle_event("open-change", %{"open" => open}, socket) do
    {:noreply, assign(socket, open: open == "true", changes: socket.assigns.changes + 1)}
  end

  def handle_event("server-open", _params, socket), do: {:noreply, assign(socket, :open, true)}
  def handle_event("server-close", _params, socket), do: {:noreply, assign(socket, :open, false)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col items-start gap-3 p-6" data-tick={@tick}>
      <div class="flex flex-wrap gap-2">
        <.button
          id="collapsible-server-open"
          variant="outline"
          size="sm"
          phx-click="server-open"
          phx-target={@myself}
        >
          {dgettext("examples", "Open from the server")}
        </.button>
        <.button
          id="collapsible-server-close"
          variant="ghost"
          size="sm"
          phx-click="server-close"
          phx-target={@myself}
        >
          {dgettext("examples", "Close from the server")}
        </.button>
      </div>
      <p id="collapsible-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the section open."),
          else: dgettext("examples", "The server sees the section closed.")}
      </p>
      <p id="collapsible-server-changes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Changes by the person: %{count}", count: @changes)}
      </p>
      <.collapsible
        :let={c}
        id="collapsible-server"
        open={@open}
        on_open_change="open-change"
        target={@myself}
        class="flex w-full flex-col gap-2"
      >
        <.collapsible_trigger
          {c}
          id="collapsible-server-trigger"
          label={dgettext("examples", "Toggle details")}
          class={button_variants(variant: "outline", size: "icon") <> " self-start"}
        >
          <.icon name="chevrons-up-down" />
        </.collapsible_trigger>
        <.collapsible_content class="rounded-md border px-4 py-3 text-sm">
          {dgettext("examples", "Server updates: %{count}", count: @tick)}
        </.collapsible_content>
      </.collapsible>
    </div>
    """
  end
end
