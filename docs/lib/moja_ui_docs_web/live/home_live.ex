defmodule MojaUIDocsWeb.HomeLive do
  @moduledoc """
  The home page of the docs site: what MojaUI is, where to start, and the
  components in the registry.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, dgettext("docs", "Home"))
     |> assign(:groups, groups())}
  end

  # The components, then the blocks.
  defp groups do
    {blocks, components} =
      Enum.split_with(MojaUIDocs.Registry.components(), & &1["block"])

    [
      {"home-components", dgettext("docs", "Components"), components},
      {"home-blocks", dgettext("docs", "Blocks"), blocks}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path}>
      <section id="home" class="max-w-3xl space-y-6 py-8">
        <p class="text-sm font-medium text-muted-foreground">
          {dgettext("docs", "Pre-alpha, not ready for use.")}
        </p>
        <h1 class="text-4xl font-semibold tracking-tight">MojaUI</h1>
        <p id="tagline" class="text-lg text-muted-foreground">
          {dgettext(
            "docs",
            "Components for Phoenix LiveView in the look of shadcn/ui. Copy them into your app and make them your own."
          )}
        </p>
        <div class="flex flex-wrap gap-2">
          <.link
            navigate="/docs/installation"
            class="inline-flex h-9 items-center justify-center rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground shadow-xs hover:bg-primary/90"
          >
            {dgettext("docs", "Get started")}
          </.link>
          <.link
            navigate="/docs/theming"
            class="inline-flex h-9 items-center justify-center rounded-md border bg-background px-4 text-sm font-medium shadow-xs hover:bg-accent hover:text-accent-foreground"
          >
            {dgettext("docs", "Theming")}
          </.link>
        </div>
      </section>

      <section :for={{id, title, entries} <- @groups} id={id} class="space-y-4 border-t py-8">
        <h2 class="text-2xl font-semibold tracking-tight">{title}</h2>
        <p :if={entries == []} class="text-muted-foreground">
          {dgettext("docs", "No components yet.")}
        </p>
        <ul class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          <li :for={c <- entries}>
            <.link
              navigate={"/components/" <> c["name"]}
              class="block rounded-xl border bg-card p-4 text-card-foreground shadow-sm hover:bg-accent"
            >
              <span class="font-medium">{c["name"]}</span>
              <span
                :if={c["description"]}
                class="mt-1 block text-sm text-muted-foreground"
                data-description
              >
                {MojaUIDocs.Registry.description(c)}
              </span>
            </.link>
          </li>
        </ul>
      </section>
    </Layouts.app>
    """
  end
end
