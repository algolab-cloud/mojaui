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
    {:ok,
     socket
     |> assign(:page_title, dgettext("docs", "Home"))
     |> assign(:counts, MojaUIDocs.Registry.counts())}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <.hero id="home" title={dgettext("pages", "Your own component library for LiveView")}>
        <:note><.announcement /></:note>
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
        class="relative overflow-hidden px-4 pb-8 max-md:h-136 max-md:pb-0 sm:px-6 md:max-h-[82rem]"
      >
        <%!-- A phone gets a small picture of it, the wall itself drawn at under half its size. --%>
        <div
          id="wall-frame"
          phx-hook=".Wall"
          phx-mounted={Phoenix.LiveView.JS.ignore_attributes("inert")}
          class="mx-auto max-w-360 max-md:w-350 max-md:origin-top-left max-md:scale-45 max-md:rtl:origin-top-right"
        >
          <.live_component module={MojaUIDocsWeb.HomeWall} id="wall" />
        </div>
        <div
          aria-hidden="true"
          class="pointer-events-none absolute inset-x-0 bottom-0 h-32 bg-linear-to-t from-background via-background/85 to-transparent"
        />
      </section>

      <section id="own" class="border-t">
        <div class="mx-auto flex max-w-360 flex-col gap-4 px-4 py-6 sm:px-6 lg:flex-row lg:items-center lg:justify-between">
          <div class="flex items-center justify-between gap-3 rounded-lg border bg-card py-1.5 ps-3.5 pe-1.5 font-mono text-sm lg:min-w-96">
            <code
              tabindex="0"
              class="min-w-0 overflow-x-auto rounded-sm whitespace-nowrap max-sm:mask-r-from-[calc(100%-2rem)] max-sm:pe-8"
            >{"mix moja_ui.add button dialog data_table"}</code>
            <.copy_button
              id="copy-add"
              text="mix moja_ui.add button dialog data_table"
              label={dgettext("pages", "Copy the command")}
            />
          </div>
          <ul class="flex flex-wrap items-center gap-x-6 gap-y-2 text-sm">
            <li :for={{path, title} <- links(@counts)}>
              <.link
                navigate={path}
                class="group inline-flex items-center gap-1.5 font-medium text-muted-foreground transition-colors hover:text-foreground"
              >
                <span>{title}</span>
                <.icon
                  name="arrow-right"
                  class="size-3.5 transition-transform duration-150 group-hover:translate-x-0.5 rtl:-scale-x-100 rtl:group-hover:-translate-x-0.5"
                />
              </.link>
            </li>
          </ul>
        </div>
      </section>
    </Layouts.app>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Wall">
      // At under half its size the wall is a picture: nothing in it takes a press or the focus.
      export default {
        mounted() {
          this.phone = matchMedia("(width < 48rem)");
          this.fit = () => this.el.toggleAttribute("inert", this.phone.matches);
          this.phone.addEventListener("change", this.fit);
          this.fit();
        },
        destroyed() {
          this.phone.removeEventListener("change", this.fit);
        },
      };
    </script>
    """
  end

  defp links(counts) do
    [
      {"/components", dgettext("pages", "%{count} components", count: counts.components)},
      {"/blocks", dgettext("pages", "%{count} blocks", count: counts.blocks)},
      {"/examples/dashboard", dgettext("pages", "Whole pages")},
      {"/charts/area", dgettext("pages", "Charts")},
      {"/colors", dgettext("pages", "Colours")}
    ]
  end
end
