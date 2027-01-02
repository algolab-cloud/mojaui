defmodule MojaUIDocsWeb.Layouts do
  @moduledoc """
  The docs site's layouts: `root` (the HTML document, with the theme script),
  `example_root` (the chrome-less document of the example routes) and `app`
  (header, navigation and content of every docs page).
  """
  use MojaUIDocsWeb, :html
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents

  alias MojaUI.Components.{Button, Icon, Kbd, Sheet}
  alias MojaUIDocs.Nav

  embed_templates "layouts/*"

  @doc """
  The frame of a page: the header (links, search, language, theme, and on a
  phone a menu with everything), the navigation (guides, components A to Z,
  blocks) and the page's content.

      <Layouts.app locale={@locale} current_path={@current_path}>
        <h1>…</h1>
      </Layouts.app>
  """
  attr :locale, :string, required: true
  attr :current_path, :string, default: "/"
  attr :sidebar, :boolean, default: true, doc: "`false`: a full-width page, no navigation."

  attr :footer, :boolean,
    default: true,
    doc: "`false`: omit the site footer (e.g. full-screen builder)."

  attr :flash, :map, default: %{}, doc: "The page's flash, shown as toasts."
  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, header: Nav.header(), sections: Nav.sections())

    ~H"""
    <div class="flex min-h-svh flex-col bg-background text-foreground">
      <a
        href="#content"
        class="fixed start-4 -top-20 z-50 inline-flex h-9 items-center rounded-md border bg-background px-3 text-sm font-medium focus:top-4"
      >
        {dgettext("docs", "Skip to content")}
      </a>
      <header class="sticky top-0 z-40 bg-background">
        <div class="mx-auto flex h-14 max-w-[90rem] items-center gap-2 px-4 lg:px-6">
          <.mobile_menu
            header={@header}
            sections={@sections}
            current_path={@current_path}
            locale={@locale}
          />
          <.link
            navigate="/"
            id="brand"
            class="inline-flex h-9 items-center gap-2 rounded-md px-1 font-semibold lg:px-2"
          >
            <.logo />
          </.link>
          <nav aria-label={dgettext("docs", "Main")} class="hidden items-center text-sm lg:flex">
            <.link
              :for={page <- @header}
              navigate={page.path}
              aria-current={Nav.within?(page.path, @current_path) && "true"}
              class="inline-flex h-8 items-center rounded-md px-2.5 font-medium text-muted-foreground transition-colors hover:text-foreground aria-[current]:text-foreground"
            >
              {page.title}
            </.link>
          </nav>
          <div class="ms-auto flex items-center gap-1">
            <button
              type="button"
              id="search-button"
              phx-click={MojaUI.JS.open("#docs-search")}
              aria-haspopup="dialog"
              class="inline-flex size-9 items-center justify-center gap-2 rounded-md text-sm text-muted-foreground transition-colors hover:bg-accent hover:text-accent-foreground sm:me-1 sm:h-8 sm:w-44 sm:justify-start sm:bg-muted sm:ps-3 sm:pe-1.5 md:w-52 xl:w-64"
            >
              <Icon.icon name="search" class="sm:hidden" />
              <span class="sr-only min-w-0 flex-1 text-start sm:not-sr-only sm:truncate">
                {dgettext("docs", "Search documentation…")}
              </span>
              <Kbd.kbd aria-hidden="true" class="hidden bg-background sm:inline-flex">
                <span class="hidden [[data-mac]_&]:inline">⌘K</span>
                <span class="[[data-mac]_&]:hidden">Ctrl K</span>
              </Kbd.kbd>
            </button>
            <span aria-hidden="true" class="mx-1 hidden h-4 w-px bg-border sm:block" />
            <Button.button
              :if={repository_url()}
              href={repository_url()}
              variant="ghost"
              size="icon-sm"
              label={dgettext("docs", "Source code")}
              title={dgettext("docs", "Source code")}
              class="hidden sm:inline-flex"
            >
              <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" class="size-4">
                <path d="M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12" />
              </svg>
            </Button.button>
            <div class="hidden sm:block">
              <.language_switch locale={@locale} path={@current_path} />
            </div>
            <.theme_toggle />
            <span aria-hidden="true" class="mx-1 hidden h-4 w-px bg-border sm:block" />
            <Button.button
              navigate="/themes"
              size="sm"
              title={dgettext("docs", "Theme builder")}
              class="hidden h-8 gap-1 px-2.5 sm:inline-flex"
            >
              <Icon.icon name="plus" class="size-3.5" />
              <span>{dgettext("docs", "New")}</span>
            </Button.button>
          </div>
        </div>
      </header>

      <main :if={!@sidebar} id="content" class="min-w-0 flex-1">
        {render_slot(@inner_block)}
      </main>
      <div :if={@sidebar} class="mx-auto flex w-full max-w-[90rem] flex-1 gap-6 px-4 lg:px-6">
        <div class="sticky top-14 hidden h-[calc(100svh-3.5rem)] w-60 shrink-0 border-e border-border/50 pe-4 lg:block">
          <nav
            id="docs-nav"
            phx-hook=".NavScroll"
            aria-label={dgettext("docs", "Documentation")}
            class="docs-fade-y h-full overflow-y-auto overscroll-contain py-10 text-sm"
          >
            <.nav_sections sections={@sections} current_path={@current_path} />
          </nav>
          <%!-- Before the first paint; the hook does it after a live navigation. --%>
          <script>
            window.mojaDocsNav && window.mojaDocsNav(true)
          </script>
          <script :type={Phoenix.LiveView.ColocatedHook} name=".NavScroll">
            // The navigation is a new element on each page: it takes the place
            // the reader left it at, and brings the current page into view.
            export default {
              mounted() {
                // Placed by the script above when the page was loaded whole: a second time
                // can move it by half a pixel.
                if (!this.el.mojaPlaced) window.mojaDocsNav?.();
                delete this.el.mojaPlaced;
                this.onScroll = () => {
                  try {
                    sessionStorage.setItem("moja-docs:nav", String(this.el.scrollTop));
                  } catch (_) {}
                };
                this.onScroll();
                this.el.addEventListener("scroll", this.onScroll, { passive: true });
              },
            };
          </script>
        </div>

        <main id="content" class="min-w-0 flex-1">
          {render_slot(@inner_block)}
        </main>
      </div>

      <MojaUIDocsWeb.SiteFooter.footer :if={@footer and !@sidebar} repository={repository_url()} />
      <footer :if={@footer and @sidebar} class="border-t py-6">
        <div class="mx-auto flex max-w-[90rem] flex-wrap items-center justify-center gap-x-1.5 gap-y-1 px-4 text-center text-sm text-muted-foreground lg:px-6">
          <span>{dgettext("docs", "Built for Phoenix LiveView.")}</span>
          <span :if={repository_url()}>
            {dgettext("docs", "The source code is available on")}
            <a
              href={repository_url()}
              class="font-medium text-foreground underline underline-offset-4"
            >GitHub</a>.
          </span>
        </div>
      </footer>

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

  @doc """
  The address of the source repository, or `nil`: then nothing links to it.
  Set with `config :moja_ui_docs, :repository_url, "https://…"`.
  """
  def repository_url, do: Application.get_env(:moja_ui_docs, :repository_url)

  attr :sections, :list, required: true
  attr :current_path, :string, default: nil

  # The classes of the links are on the list: a hundred links stay small.
  defp nav_sections(assigns) do
    ~H"""
    <div class={[
      "space-y-8 [&_a]:flex [&_a]:w-fit [&_a]:items-center [&_a]:rounded-md [&_a]:px-2 [&_a]:font-medium",
      "[&_a]:transition-colors [&_a:hover]:bg-accent [&_a[aria-current]]:bg-accent",
      "[&_a]:h-7.5 [&_a]:text-[0.8125rem] [&_a]:text-foreground"
    ]}>
      <section :for={{id, title, pages} <- @sections} data-section={id}>
        <h2 class="mb-1.5 px-2 text-xs font-medium text-muted-foreground">{title}</h2>
        <ul class="space-y-0.5">
          <li :for={page <- pages}>
            <.link navigate={page.path} aria-current={page.path == @current_path && "page"}>{page.title}</.link>
          </li>
        </ul>
      </section>
    </div>
    """
  end

  attr :header, :list, required: true
  attr :sections, :list, required: true
  attr :current_path, :string, required: true
  attr :locale, :string, required: true

  defp mobile_menu(assigns) do
    ~H"""
    <div class="lg:hidden">
      <Sheet.sheet id="site-menu" side="start">
        <Sheet.sheet_trigger
          for="site-menu"
          variant="ghost"
          size="icon"
          label={dgettext("docs", "Menu")}
          class="-ms-2"
        >
          <.lucide name="menu" class="size-5" />
        </Sheet.sheet_trigger>
        <Sheet.sheet_content
          for="site-menu"
          class="gap-0 data-[side=left]:w-80 data-[side=right]:w-80 max-w-[85vw]"
        >
          <Sheet.sheet_header class="border-b px-5">
            <Sheet.sheet_title for="site-menu">{dgettext("docs", "Menu")}</Sheet.sheet_title>
            <Sheet.sheet_description for="site-menu" class="sr-only">
              {dgettext("docs", "The pages of the site, and its language.")}
            </Sheet.sheet_description>
          </Sheet.sheet_header>
          <div class="min-h-0 flex-1 space-y-8 overflow-y-auto overscroll-contain px-3 py-5 [&_a]:h-9! [&_a]:w-full! [&_a]:text-base!">
            <nav aria-label={dgettext("docs", "Main")}>
              <.nav_sections
                sections={[
                  {"main", dgettext("docs", "Menu"),
                   [%{path: "/", title: dgettext("docs", "Home")} | @header]}
                ]}
                current_path={@current_path}
              />
            </nav>
            <nav aria-label={dgettext("docs", "Documentation")}>
              <.nav_sections sections={@sections} current_path={@current_path} />
            </nav>
          </div>
          <Sheet.sheet_footer class="flex-row items-center border-t px-5">
            <span id="menu-language" class="text-sm text-muted-foreground">
              {dgettext("docs", "Language")}
            </span>
            <nav aria-labelledby="menu-language" class="ms-auto flex gap-1">
              <Button.button
                :for={{code, name} <- languages()}
                href={@current_path <> "?locale=" <> code}
                size="sm"
                variant={if code == @locale, do: "secondary", else: "ghost"}
                lang={code}
                hreflang={code}
                aria-current={code == @locale && "true"}
              >
                {name}
              </Button.button>
            </nav>
          </Sheet.sheet_footer>
        </Sheet.sheet_content>
      </Sheet.sheet>
    </div>
    """
  end

  @doc """
  The script in the document's head. The theme is set before the first paint: the
  stored choice, else the system's. The switch dispatches
  `moja-docs:toggle-theme`.
  """
  def theme_script(assigns) do
    ~H"""
    <script>
      (() => {
        const KEY = "moja-docs:theme";
        const root = document.documentElement;
        const read = () => { try { return localStorage.getItem(KEY); } catch (_) { return null; } };
        const write = (t) => { try { localStorage.setItem(KEY, t); } catch (_) {} };
        const apply = (t) => {
          root.classList.toggle("dark", t === "dark");
          root.setAttribute("data-theme", t);
          root.style.colorScheme = t;
        };
        const system = () => matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";
        const stored = read();
        apply(stored === "dark" || stored === "light" ? stored : system());
        window.addEventListener("moja-docs:toggle-theme", () => {
          const next = root.getAttribute("data-theme") === "dark" ? "light" : "dark";
          write(next);
          apply(next);
        });
        window.addEventListener("storage", (e) => {
          if (e.key === KEY && (e.newValue === "dark" || e.newValue === "light")) apply(e.newValue);
        });
        // The code that the pages show: LiveView or Go.
        const CODE = "moja-docs:code";
        const choose = (code) => {
          root.dataset.code = code === "go" ? "go" : "liveview";
          window.dispatchEvent(new Event("moja-docs:code"));
        };
        try { choose(localStorage.getItem(CODE)); } catch (_) { choose(null); }
        window.addEventListener("moja-docs:choose-code", (e) => {
          choose(e.detail.code);
          try { localStorage.setItem(CODE, root.dataset.code); } catch (_) {}
        });
        window.addEventListener("storage", (e) => { if (e.key === CODE) choose(e.newValue); });
        // The key of a shortcut is named as the machine names it.
        if (/Mac|iPhone|iPad/.test(navigator.platform)) root.setAttribute("data-mac", "");
        // The left navigation: back to where the reader left it, with the
        // current page in view.
        window.mojaDocsNav = (first) => {
          const nav = document.getElementById("docs-nav");
          if (!nav || !nav.clientHeight) return;
          if (first) nav.mojaPlaced = true;
          try { nav.scrollTop = Number(sessionStorage.getItem("moja-docs:nav")) || 0; } catch (_) {}
          const link = nav.querySelector("[aria-current]");
          if (!link) return;
          const box = nav.getBoundingClientRect();
          const at = link.getBoundingClientRect();
          if (at.top < box.top + 40 || at.bottom > box.bottom - 40)
            nav.scrollTop += at.top - box.top - nav.clientHeight / 2;
        };
      })();
    </script>
    """
  end

  @doc "The logo of mojaui, an m over a u, and its name."
  def logo(assigns) do
    ~H"""
    <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" class="size-5 shrink-0">
      <path d="M3 7.35Q3 6.4 3.8 5.95C5.8 4.95 7.8 5.05 9.8 6.3C11.2 7.2 12.8 7.2 14.2 6.3C16.2 5.05 18.2 4.95 20.2 5.95Q21 6.4 21 7.35V9.65Q21 10.6 20.2 10.15C18.2 9.15 16.2 9.25 14.2 10.5C12.8 11.4 11.2 11.4 9.8 10.5C7.8 9.25 5.8 9.15 3.8 10.15Q3 10.6 3 9.65Z" />
      <path
        opacity="0.45"
        d="M7.5 14.65Q7.5 13.7 8.3 14.25C10.3 15.55 13.7 15.55 15.7 14.25Q16.5 13.7 16.5 14.65V16.95Q16.5 17.9 15.7 18.45C13.7 19.75 10.3 19.75 8.3 18.45Q7.5 17.9 7.5 16.95Z"
      />
    </svg>
    <span class="tracking-tight">moja<span class="text-muted-foreground">ui</span></span>
    """
  end

  @doc "What a search engine or a chat shows of a page: description, address, languages."
  attr :title, :string, default: nil
  attr :description, :string, default: nil
  attr :path, :string, required: true
  attr :locale, :string, default: "en"

  def social(assigns) do
    base = MojaUIDocsWeb.Endpoint.url()

    assigns =
      assign(assigns,
        title:
          if(assigns.title in [nil, "mojaui"], do: "mojaui", else: assigns.title <> " · mojaui"),
        description:
          assigns.description || MojaUIDocs.Nav.about(assigns.path) || site_description(),
        url: base <> canonical(assigns.path),
        image:
          base <>
            if(assigns.locale == "sw", do: "/images/social-sw.png", else: "/images/social.png"),
        markdown:
          MojaUIDocs.Markdown.page?(assigns.path) && MojaUIDocs.Markdown.path(assigns.path)
      )

    ~H"""
    <meta name="description" content={@description} />
    <link rel="canonical" href={@url} />
    <link
      :for={{code, _name} <- languages()}
      rel="alternate"
      hreflang={code}
      href={@url <> "?locale=" <> code}
    />
    <link :if={@markdown} rel="alternate" type="text/markdown" href={@markdown} />
    <meta property="og:type" content="website" />
    <meta property="og:site_name" content="mojaui" />
    <meta property="og:title" content={@title} />
    <meta property="og:description" content={@description} />
    <meta property="og:url" content={@url} />
    <meta property="og:image" content={@image} />
    <meta property="og:image:type" content="image/png" />
    <meta property="og:image:width" content="1200" />
    <meta property="og:image:height" content="630" />
    <meta property="og:image:alt" content={site_description()} />
    <meta property="og:locale" content={if @locale == "sw", do: "sw_TZ", else: "en_GB"} />
    <meta name="twitter:card" content="summary_large_image" />
    <meta name="twitter:title" content={@title} />
    <meta name="twitter:description" content={@description} />
    <meta name="twitter:image" content={@image} />
    """
  end

  # A theme in the address is still the one page.
  defp canonical("/themes/" <> _), do: "/themes"
  defp canonical(path), do: path

  defp site_description do
    dgettext(
      "docs",
      "Components for Phoenix LiveView in the look of shadcn/ui. Copy them into your app and make them your own."
    )
  end

  @doc "What a component's class means, in a few words."
  @spec class_title(String.t()) :: String.t()
  def class_title("a"), do: dgettext("docs", "Markup only, no JavaScript")
  def class_title("b"), do: dgettext("docs", "Markup and a small script")
  def class_title("c"), do: dgettext("docs", "Markup and UI SDK")
  def class_title(other), do: other
end
