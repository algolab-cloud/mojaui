defmodule MojaUI.Examples.SidebarFloating.Plain do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarFloating

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Without a name or an account")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "overview")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_floating
        id={"#{@id}-app"}
        current={@page}
        items={items()}
        shortcut={false}
        cookie={false}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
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
      </.sidebar_floating>
    </div>
    """
  end

  defp items do
    [
      %{
        id: "overview",
        label: dgettext("examples", "Overview"),
        icon: "layout-dashboard",
        patch: "?page=overview"
      },
      %{id: "calls", label: dgettext("examples", "Calls"), icon: "phone", patch: "?page=calls"},
      %{id: "team", label: dgettext("examples", "Team"), icon: "contact", patch: "?page=team"},
      %{
        id: "settings",
        label: dgettext("examples", "Settings"),
        icon: "settings",
        patch: "?page=settings"
      }
    ]
  end
end
