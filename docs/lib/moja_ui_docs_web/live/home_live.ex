defmodule MojaUIDocsWeb.HomeLive do
  @moduledoc """
  The home page of the docs site: what MojaUI is, where to start, and a wall of
  working pieces (`MojaUIDocsWeb.HomeWall`).
  """
  # Not `MojaUIDocsWeb, :live_view`: its core components have a `button` too.
  use Phoenix.LiveView
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUIDocsWeb.PageComponents

  alias MojaUIDocsWeb.Layouts

  @impl true
  def mount(_params, _session, socket) do
    {blocks, components} =
      MojaUIDocs.Registry.components()
      |> Enum.reject(& &1["docs_only"])
      |> Enum.split_with(& &1["block"])

    {:ok,
     socket
     |> assign(:page_title, dgettext("docs", "Home"))
     |> assign(:counts, %{components: length(components), blocks: length(blocks)})}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <.hero id="home" title={dgettext("pages", "Your own component library for LiveView")}>
        <:note>{dgettext("docs", "Pre-alpha, not ready for use.")}</:note>
        <p id="tagline">
          {dgettext(
            "docs",
            "Components for Phoenix LiveView in the look of shadcn/ui. Copy them into your app and make them your own."
          )}
        </p>
        <:actions>
          <.button navigate="/docs/installation">{dgettext("docs", "Get started")}</.button>
          <.button variant="secondary" navigate="/components">
            {dgettext("pages", "See the components")}
          </.button>
        </:actions>
      </.hero>

      <section
        aria-label={dgettext("pages", "MojaUI at work")}
        class="bg-linear-to-b from-background to-muted to-20% px-4 pb-16 sm:px-6 dark:to-background"
      >
        <div class="mx-auto max-w-360">
          <.live_component module={MojaUIDocsWeb.HomeWall} id="wall" />
        </div>
      </section>

      <section id="own" class="border-t">
        <div class="mx-auto grid max-w-360 gap-10 px-4 py-16 sm:px-6 lg:grid-cols-2 lg:items-center lg:gap-16">
          <div class="flex min-w-0 flex-col gap-4">
            <h2 class="text-3xl font-semibold tracking-tight text-balance">
              {dgettext("pages", "One command, and the code is yours")}
            </h2>
            <p class="text-pretty text-muted-foreground">
              {dgettext(
                "pages",
                "The source goes into your app, in your folder, in your language. Read it, change it, ship it. A small package keeps the JavaScript up to date."
              )}
            </p>
            <div class="flex items-center justify-between gap-3 rounded-lg border bg-card py-2 ps-4 pe-2 font-mono text-sm">
              <code tabindex="0" class="min-w-0 rounded-sm overflow-x-auto whitespace-nowrap">{"mix moja_ui.add button dialog data_table"}</code>
              <.copy_button
                id="copy-add"
                text="mix moja_ui.add button dialog data_table"
                label={dgettext("pages", "Copy the command")}
              />
            </div>
          </div>
          <ul class="min-w-0 divide-y border-y">
            <li :for={{path, title, note} <- links(@counts)}>
              <.link
                navigate={path}
                class="group flex items-center gap-4 rounded-sm py-4"
              >
                <span class="grid flex-1 gap-0.5">
                  <span class="font-medium">{title}</span>
                  <span class="text-sm text-muted-foreground">{note}</span>
                </span>
                <.icon
                  name="arrow-right"
                  class="text-muted-foreground transition-transform duration-150 group-hover:translate-x-1 rtl:-scale-x-100 rtl:group-hover:-translate-x-1"
                />
              </.link>
            </li>
          </ul>
        </div>
      </section>
    </Layouts.app>
    """
  end

  defp links(counts) do
    [
      {"/components", dgettext("pages", "%{count} components", count: counts.components),
       dgettext("pages", "From a button to a data table, each with live examples.")},
      {"/blocks", dgettext("pages", "%{count} blocks", count: counts.blocks),
       dgettext("pages", "Sidebars, sign-in pages and a dashboard, ready to change.")},
      {"/examples/dashboard", dgettext("pages", "Whole pages"),
       dgettext("pages", "A dashboard, a list of tasks and a sign-in page, to try.")},
      {"/charts/area", dgettext("pages", "Charts"),
       dgettext("pages", "In your colours, with a table for screen readers.")},
      {"/colors", dgettext("pages", "Colours"),
       dgettext("pages", "The whole Tailwind palette, one click to copy.")}
    ]
  end
end
