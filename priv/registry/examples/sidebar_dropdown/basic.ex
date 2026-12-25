defmodule MojaUI.Examples.SidebarDropdown.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarDropdown
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sections as menus")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "first")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_dropdown
        id={"#{@id}-app"}
        brand={dgettext("examples", "Handbook")}
        brand_note={dgettext("examples", "For the whole team")}
        brand_icon="scroll-text"
        items={items()}
        current={@page}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <:note>
          <div class="grid gap-2 rounded-lg border bg-background p-3 text-sm">
            <p class="font-medium">{dgettext("examples", "What is new")}</p>
            <p class="text-xs text-muted-foreground">
              {dgettext("examples", "Get one short email a month.")}
            </p>
            <.button size="sm" class="max-md:h-10">{dgettext("examples", "Sign me up")}</.button>
          </div>
        </:note>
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
      </.sidebar_dropdown>
    </div>
    """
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
