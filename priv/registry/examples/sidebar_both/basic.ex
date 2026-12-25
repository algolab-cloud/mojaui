defmodule MojaUI.Examples.SidebarBoth.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarBoth
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A menu and a day planner")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, day: "2026-10-16")}

  @impl true
  def handle_event("day", %{"value" => day}, socket), do: {:noreply, assign(socket, day: day)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "plan")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_both
        id={"#{@id}-app"}
        brand={dgettext("examples", "Notes")}
        brand_icon="file"
        items={items()}
        favourites={favourites()}
        folders={folders()}
        current={@page}
        day={@day}
        events={events(@day)}
        user={user()}
        on_day="day"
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
        <article class="max-w-prose space-y-4 text-sm leading-relaxed">
          <h1 class="text-xl font-semibold tracking-tight">
            {dgettext("examples", "Plan for October")}
          </h1>
          <p class="text-muted-foreground">
            {dgettext("examples", "Written with the whole team on Monday.")}
          </p>
          <p>
            {dgettext(
              "examples",
              "The rains are near, so we order umbrellas and boots early this year."
            )}
          </p>
          <ul class="list-disc space-y-1 ps-5">
            <li>{dgettext("examples", "Count the stock before the 10th.")}</li>
            <li>{dgettext("examples", "Ask three suppliers for a price.")}</li>
            <li>{dgettext("examples", "Paint the front of the shop.")}</li>
          </ul>
        </article>
      </.sidebar_both>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  # An example only: a host reads the day's events here.
  defp events("2026-10-16") do
    [
      %{
        time: "09:30",
        title: dgettext("examples", "Stock count"),
        note: dgettext("examples", "Main store")
      },
      %{time: "12:00", title: dgettext("examples", "Lunch with a supplier")},
      %{
        time: "15:15",
        title: dgettext("examples", "Delivery"),
        note: dgettext("examples", "Two boxes of boots")
      }
    ]
  end

  defp events(_day), do: []

  defp items do
    [
      %{id: "today", label: dgettext("examples", "Today"), icon: "house", patch: "?page=today"},
      %{
        id: "inbox",
        label: dgettext("examples", "Inbox"),
        icon: "inbox",
        patch: "?page=inbox",
        count: 4
      },
      %{
        id: "assistant",
        label: dgettext("examples", "Assistant"),
        icon: "sparkles",
        patch: "?page=assistant"
      }
    ]
  end

  defp favourites do
    [
      %{
        id: "plan",
        label: dgettext("examples", "Plan for October"),
        icon: "file",
        patch: "?page=plan"
      },
      %{
        id: "prices",
        label: dgettext("examples", "Price list"),
        icon: "file",
        patch: "?page=prices"
      },
      %{
        id: "contacts",
        label: dgettext("examples", "Suppliers"),
        icon: "contact",
        patch: "?page=contacts"
      }
    ]
  end

  defp folders do
    [
      %{
        id: "team",
        label: dgettext("examples", "Team"),
        icon: "folder",
        children: [
          %{id: "rota", label: dgettext("examples", "Rota"), patch: "?page=rota"},
          %{id: "meetings", label: dgettext("examples", "Meetings"), patch: "?page=meetings"}
        ]
      },
      %{
        id: "shop",
        label: dgettext("examples", "Main shop"),
        icon: "folder",
        children: [
          %{id: "repairs", label: dgettext("examples", "Repairs"), patch: "?page=repairs"},
          %{id: "window", label: dgettext("examples", "The window"), patch: "?page=window"}
        ]
      }
    ]
  end
end
