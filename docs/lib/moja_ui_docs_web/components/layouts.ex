defmodule MojaUIDocsWeb.Layouts do
  @moduledoc """
  The docs site's layouts: `root` (the HTML document, with the theme script),
  `example_root` (the chrome-less document of the example routes) and `app`
  (header, navigation and content of every docs page).
  """
  use MojaUIDocsWeb, :html
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents

  embed_templates "layouts/*"

  @doc """
  The frame of a docs page: header with the theme and language switches, the
  navigation (guides, then components grouped by class, then the blocks, from
  `registry.json`)
  and the page content.

      <Layouts.app locale={@locale} current_path={@current_path}>
        <h1>…</h1>
      </Layouts.app>
  """
  attr :locale, :string, required: true
  attr :current_path, :string, default: "/"
  attr :flash, :map, default: %{}, doc: "The page's flash, shown as toasts."

  attr :sidebar, :boolean,
    default: true,
    doc: "`false` is a full-width page, without the navigation."

  slot :inner_block, required: true

  def app(assigns) do
    assigns =
      assigns
      |> assign(:guides, MojaUIDocsWeb.GuideLive.pages())
      |> assign(:groups, MojaUIDocs.Registry.groups())

    ~H"""
    <div class="min-h-svh bg-background text-foreground">
      <a
        href="#content"
        class="fixed start-4 -top-20 z-50 inline-flex h-9 items-center rounded-md border bg-background px-3 text-sm font-medium focus:top-4"
      >
        {dgettext("docs", "Skip to content")}
      </a>
      <header class="sticky top-0 z-40 border-b bg-background/95 backdrop-blur">
        <div class="mx-auto flex h-14 max-w-7xl items-center gap-4 px-4 sm:px-6">
          <a
            href="/"
            id="brand"
            class="inline-flex h-9 items-center gap-2 rounded-md px-1 font-semibold"
          >
            <span class="inline-flex size-6 items-center justify-center rounded-md bg-primary text-xs text-primary-foreground">
              M
            </span>
            <span>MojaUI</span>
          </a>
          <nav aria-label={dgettext("docs", "Main")} class="hidden items-center gap-1 text-sm sm:flex">
            <.link
              navigate="/docs/installation"
              class="inline-flex h-8 items-center rounded-md px-2 text-muted-foreground hover:bg-accent hover:text-foreground"
            >
              {dgettext("docs", "Docs")}
            </.link>
          </nav>
          <div class="ms-auto flex items-center gap-2">
            <.language_switch locale={@locale} path={@current_path} />
            <.theme_toggle />
          </div>
        </div>
      </header>

      <main :if={!@sidebar} id="content" class="min-w-0">
        {render_slot(@inner_block)}
      </main>
      <div :if={@sidebar} class="mx-auto flex max-w-7xl gap-10 px-4 sm:px-6">
        <aside class="sticky top-14 hidden h-[calc(100svh-3.5rem)] w-56 shrink-0 overflow-y-auto py-8 md:block">
          <nav id="docs-nav" aria-label={dgettext("docs", "Documentation")} class="space-y-6 text-sm">
            <div>
              <h2 class="mb-2 px-2 text-xs font-medium text-muted-foreground">
                {dgettext("docs", "Getting started")}
              </h2>
              <ul class="space-y-0.5">
                <li :for={{slug, title} <- @guides}>
                  <.nav_link path={"/docs/" <> slug} current={@current_path}>{title}</.nav_link>
                </li>
              </ul>
            </div>
            <div :for={{class, entries} <- @groups} data-class={class}>
              <h2 class="mb-2 px-2 text-xs font-medium text-muted-foreground">
                {class_title(class)}
              </h2>
              <ul class="space-y-0.5">
                <li :for={entry <- entries}>
                  <.nav_link path={"/components/" <> entry["name"]} current={@current_path}>
                    {entry["name"]}
                  </.nav_link>
                </li>
              </ul>
            </div>
            <p :if={@groups == []} class="px-2 text-muted-foreground">
              {dgettext("docs", "No components yet.")}
            </p>
          </nav>
        </aside>

        <main id="content" class="min-w-0 flex-1 py-8">
          {render_slot(@inner_block)}
        </main>
      </div>

      <div
        id="connection-lost"
        role="status"
        hidden
        phx-disconnected={JS.remove_attribute("hidden", to: "#connection-lost")}
        phx-connected={JS.set_attribute({"hidden", ""}, to: "#connection-lost")}
        class="fixed end-4 bottom-4 z-50 rounded-lg border bg-popover px-4 py-3 text-sm text-popover-foreground shadow-md"
      >
        {dgettext("docs", "Connection lost. Reconnecting…")}
      </div>
      <MojaUI.Components.Sonner.toaster id="toaster" flash={@flash} />
    </div>
    """
  end

  attr :path, :string, required: true
  attr :current, :string, default: nil
  slot :inner_block, required: true

  defp nav_link(assigns) do
    ~H"""
    <.link
      navigate={@path}
      aria-current={@path == @current && "page"}
      class={[
        "flex h-8 items-center rounded-md px-2",
        if(@path == @current,
          do: "bg-accent font-medium text-accent-foreground",
          else: "text-muted-foreground hover:bg-accent hover:text-accent-foreground"
        )
      ]}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  @doc "The heading of a class group, or of the blocks, in the navigation."
  @spec class_title(String.t()) :: String.t()
  def class_title("a"), do: dgettext("docs", "Markup")
  def class_title("b"), do: dgettext("docs", "With a hook")
  def class_title("c"), do: dgettext("docs", "Widgets")
  def class_title("blocks"), do: dgettext("docs", "Blocks")
  def class_title(other), do: other
end
