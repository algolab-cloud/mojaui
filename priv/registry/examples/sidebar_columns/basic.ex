defmodule MojaUI.Examples.SidebarColumns.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarColumns
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sections and messages")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, section: "inbox", q: "", unread: false)}

  @impl true
  def handle_event("section", %{"id" => id}, socket),
    do: {:noreply, assign(socket, section: id)}

  def handle_event("search", %{"q" => q}, socket), do: {:noreply, assign(socket, q: q)}
  def handle_event("unread", _params, socket), do: {:noreply, update(socket, :unread, &(!&1))}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "1")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_columns
        id={"#{@id}-app"}
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        sections={sections()}
        section={@section}
        on_section="section"
        entries={entries(@section, @q, @unread == true, @page)}
        target={@myself}
        search={@q}
        on_search="search"
        unread={@unread}
        on_unread="unread"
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
        <p class="text-sm text-muted-foreground">{dgettext("examples", "The page goes here.")}</p>
        <dl class="max-w-md divide-y text-sm">
          <div class="flex justify-between gap-4 py-2">
            <dt class="text-muted-foreground">{dgettext("examples", "Open orders")}</dt>
            <dd class="font-medium tabular-nums">12</dd>
          </div>
          <div class="flex justify-between gap-4 py-2">
            <dt class="text-muted-foreground">{dgettext("examples", "Unread messages")}</dt>
            <dd class="font-medium tabular-nums">5</dd>
          </div>
        </dl>
        <div aria-hidden="true" class="grid gap-4 md:grid-cols-3">
          <div :for={_ <- 1..3} class="aspect-video rounded-xl bg-muted/60"></div>
        </div>
        <div aria-hidden="true" class="h-80 rounded-xl bg-muted/60"></div>
      </.sidebar_columns>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp sections do
    [
      %{id: "inbox", label: dgettext("examples", "Inbox"), icon: "inbox"},
      %{id: "sent", label: dgettext("examples", "Sent"), icon: "mail"},
      %{id: "team", label: dgettext("examples", "Team"), icon: "users"}
    ]
  end

  defp entries(section, q, unread, current) do
    needle = String.downcase(q)

    for m <- mail(section),
        String.contains?(String.downcase(m.title <> " " <> m.sub), needle),
        !unread or m.unread,
        do: Map.merge(m, %{patch: "?page=#{m.id}", current: m.id == current})
  end

  defp mail("inbox") do
    [
      %{
        id: "1",
        title: "Asha K.",
        sub: dgettext("examples", "Order A-1041 is ready?"),
        value: "10:42",
        unread: true
      },
      %{
        id: "2",
        title: "Neema J.",
        sub: dgettext("examples", "Receipt for yesterday"),
        value: "09:15",
        unread: true
      },
      %{
        id: "3",
        title: "Juma R.",
        sub: dgettext("examples", "New delivery address"),
        value: dgettext("examples", "Monday"),
        unread: false
      }
    ]
  end

  defp mail("sent") do
    [
      %{
        id: "4",
        title: "Baraka M.",
        sub: dgettext("examples", "Your order has left"),
        value: dgettext("examples", "Monday"),
        unread: false
      }
    ]
  end

  defp mail(_section), do: []
end
