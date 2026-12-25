defmodule MojaUI.Examples.SidebarSubmenus.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarSubmenus

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While the menu loads")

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
        items={[]}
        current={@page}
        loading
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
end
