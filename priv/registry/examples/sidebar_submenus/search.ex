defmodule MojaUI.Examples.SidebarSubmenus.Search do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarSubmenus

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A search over the menu")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, q: "")}

  @impl true
  def handle_event("search", %{"q" => q}, socket), do: {:noreply, assign(socket, q: q)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "first")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_submenus
        id={"#{@id}-app"}
        brand={dgettext("examples", "Handbook")}
        brand_note={dgettext("examples", "For the whole team")}
        brand_icon="scroll-text"
        items={found(@q)}
        current={@page}
        search={@q}
        on_search="search"
        target={@myself}
        submenus="open"
        shortcut={false}
        cookie={false}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <article class="max-w-prose space-y-4 text-sm leading-relaxed">
          <h1 class="text-xl font-semibold tracking-tight">{dgettext("examples", "First steps")}</h1>
          <p class="text-muted-foreground">
            {dgettext("examples", "Three things to do on your first day, in about ten minutes.")}
          </p>
          <h2 class="pt-2 font-medium">{dgettext("examples", "Add what you sell")}</h2>
          <p>
            {dgettext("examples", "Give each product a name and a price. You can add pictures later.")}
          </p>
          <h2 class="pt-2 font-medium">{dgettext("examples", "Invite the people you work with")}</h2>
          <p>
            {dgettext(
              "examples",
              "Each person gets a sign-in of their own, so you always know who did what."
            )}
          </p>
          <h2 class="pt-2 font-medium">{dgettext("examples", "Make a first order")}</h2>
          <p>{dgettext("examples", "Try it with a small one. A test order can be deleted.")}</p>
        </article>
      </.sidebar_submenus>
    </div>
    """
  end

  # Keeps a section when its name fits, or else only the pages that fit.
  defp found(q) do
    q = q |> String.trim() |> String.downcase()
    fits? = &String.contains?(String.downcase(&1.label), q)

    Enum.flat_map(items(), fn item ->
      children = Enum.filter(item[:children] || [], fits?)

      cond do
        fits?.(item) -> [item]
        children != [] -> [%{item | children: children}]
        true -> []
      end
    end)
  end

  defp items do
    [
      %{
        id: "start",
        label: dgettext("examples", "Getting started"),
        icon: "folder",
        children: [
          %{id: "install", label: dgettext("examples", "Installation"), patch: "?page=install"},
          %{id: "first", label: dgettext("examples", "First steps"), patch: "?page=first"},
          %{id: "import", label: dgettext("examples", "Import data"), patch: "?page=import"}
        ]
      },
      %{
        id: "sales",
        label: dgettext("examples", "Sales"),
        icon: "shopping-cart",
        children: [
          %{id: "new_order", label: dgettext("examples", "New order"), patch: "?page=new_order"},
          %{id: "returns", label: dgettext("examples", "Returns"), patch: "?page=returns"},
          %{id: "delivery", label: dgettext("examples", "Delivery"), patch: "?page=delivery"}
        ]
      },
      %{
        id: "money",
        label: dgettext("examples", "Payments"),
        icon: "credit-card",
        children: [
          %{id: "cash", label: dgettext("examples", "Cash"), patch: "?page=cash"},
          %{id: "phone_pay", label: dgettext("examples", "By phone"), patch: "?page=phone_pay"},
          %{id: "refunds", label: dgettext("examples", "Refunds"), patch: "?page=refunds"}
        ]
      },
      %{
        id: "people",
        label: dgettext("examples", "People"),
        icon: "users",
        children: [
          %{id: "roles", label: dgettext("examples", "Roles"), patch: "?page=roles"},
          %{id: "invites", label: dgettext("examples", "Invitations"), patch: "?page=invites"}
        ]
      },
      %{id: "help", label: dgettext("examples", "Help"), icon: "life-buoy", patch: "?page=help"}
    ]
  end
end
