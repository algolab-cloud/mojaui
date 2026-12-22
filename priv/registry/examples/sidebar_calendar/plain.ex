defmodule MojaUI.Examples.SidebarCalendar.Plain do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarCalendar
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "The calendar alone")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, day: ~D[2026-10-25], off: [])}

  @impl true
  def handle_event("day", %{"value" => value}, socket),
    do: {:noreply, assign(socket, day: Date.from_iso8601!(value))}

  def handle_event("toggle", %{"id" => id}, socket) do
    off = socket.assigns.off
    {:noreply, assign(socket, off: if(id in off, do: off -- [id], else: [id | off]))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_calendar
        id={"#{@id}-app"}
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        value={@day}
        on_date_change="day"
        target={@myself}
        shortcut={false}
        cookie={false}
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
        <ul id={"#{@id}-plan"} class="max-w-md divide-y text-sm">
          <li :for={{time, what} <- plan(@day, @off)} class="flex gap-4 py-2">
            <span class="text-muted-foreground tabular-nums">{time}</span>
            <span class="font-medium">{what}</span>
          </li>
        </ul>
        <p :if={plan(@day, @off) == []} class="text-sm text-muted-foreground">
          {dgettext("examples", "Nothing on this day.")}
        </p>
      </.sidebar_calendar>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp plan(day, off) do
    for {time, what, list} <- [
          {"09:00", dgettext("examples", "Stock count"), "work"},
          {"11:30", dgettext("examples", "Supplier visit"), "work"},
          {"17:00", dgettext("examples", "School meeting"), "home"}
        ],
        day.day != 25,
        list not in off,
        do: {time, what}
  end
end
