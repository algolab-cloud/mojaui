defmodule MojaUIDocsWeb.HomeLive do
  @moduledoc """
  The home page of the docs site: what mojaui is, tiles to play with
  (`MojaUIDocsWeb.HomeTiles`), the large components (`HomeShowcase`), a theme to try
  (`HomeTheme`), what is special about it, and the first questions.
  """
  # Not `MojaUIDocsWeb, :live_view`: its core components have a `button` too.
  use Phoenix.LiveView
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Accordion
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUIDocsWeb.PageComponents
  import MojaUIDocsWeb.PageIcons

  alias MojaUIDocs.Registry
  alias MojaUIDocsWeb.Layouts

  @command "mix moja_ui.add button dialog data_table"

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, dgettext("pages", "Components for Phoenix LiveView"))
     |> assign(:command, @command)
     |> assign(:copied, copied("kanban"))
     |> assign(:counts, Registry.counts())}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <div class="mx-auto max-w-6xl px-4 sm:px-6">
        <section
          id="home"
          aria-labelledby="home-title"
          class="grid gap-x-16 gap-y-8 pt-12 pb-16 sm:pt-20 sm:pb-24 lg:grid-cols-[1.6fr_1fr] lg:items-end"
        >
          <div class="grid justify-items-start gap-5">
            <span class="inline-flex rounded-md border bg-card px-2.5 py-1 text-xs font-medium">
              <.announcement />
            </span>
            <h1
              id="home-title"
              class="max-w-2xl text-4xl leading-[1.05] font-medium tracking-tight text-balance sm:text-5xl lg:text-6xl"
            >
              {dgettext("pages", "Your own component library for LiveView")}
            </h1>
            <ul class="flex flex-wrap gap-2">
              <li :for={{path, icon, title} <- links(@counts)}>
                <.link
                  navigate={path}
                  class="inline-flex h-8 items-center gap-1.5 rounded-md border px-2.5 text-xs font-medium text-muted-foreground transition-colors hover:border-ring/60 hover:text-foreground"
                >
                  <.page_icon name={icon} class="size-3.5" />{title}
                </.link>
              </li>
            </ul>
          </div>
          <div class="grid gap-5">
            <p id="tagline" class="text-pretty text-muted-foreground">
              {dgettext(
                "docs",
                "Components for Phoenix LiveView in the look of shadcn/ui. Copy them into your app and make them your own."
              )}
            </p>
            <div class="flex flex-wrap gap-2">
              <.button navigate="/docs/installation">
                {dgettext("docs", "Get started")}
                <.icon name="arrow-right" class="rtl:-scale-x-100" />
              </.button>
              <.button variant="outline" navigate="/components">
                {dgettext("pages", "See the components")}
              </.button>
            </div>
            <div class="flex items-center justify-between gap-2 rounded-lg border bg-card py-1 ps-3 pe-1 font-mono text-xs">
              <code
                tabindex="0"
                dir="ltr"
                class="min-w-0 overflow-x-auto rounded-sm py-1 whitespace-nowrap"
              >{@command}</code>
              <.copy_button
                id="copy-add"
                text={@command}
                label={dgettext("pages", "Copy the command")}
              />
            </div>
          </div>
        </section>

        <section id="play" aria-labelledby="play-title" class="pb-20 sm:pb-28">
          <.section_head
            id="play-title"
            title={dgettext("pages", "Play with it.")}
            more={dgettext("pages", "Every tile is the real component, running live.")}
          >
            <.button navigate="/components" variant="outline" size="sm">
              {dgettext("pages", "All components")}
              <.icon name="arrow-right" class="rtl:-scale-x-100" />
            </.button>
          </.section_head>
          <div class="mt-6">
            <.live_component module={MojaUIDocsWeb.HomeTiles} id="tiles" />
          </div>
        </section>

        <section id="new" aria-labelledby="new-title" class="pb-20 sm:pb-28">
          <.section_head
            id="new-title"
            title={dgettext("pages", "The big pieces, too.")}
            more={
              dgettext("pages", "A calendar, a project plan, a board, a long table, a spreadsheet.")
            }
          />
          <div class="mt-6">
            <.live_component module={MojaUIDocsWeb.HomeShowcase} id="showcase" />
          </div>
        </section>

        <section id="yours" aria-labelledby="yours-title" class="pb-20 sm:pb-28">
          <.section_head
            id="yours-title"
            title={dgettext("pages", "Make it yours.")}
            more={dgettext("pages", "Choose a colour and corners, and the parts follow.")}
          />
          <div class="mt-6">
            <.live_component module={MojaUIDocsWeb.HomeTheme} id="theme" />
          </div>
        </section>

        <section id="own" aria-labelledby="own-title" class="pb-20 sm:pb-28">
          <.section_head
            id="own-title"
            title={dgettext("pages", "Made for Phoenix.")}
            more={dgettext("pages", "Your server decides, and the code lives in your app.")}
          />
          <div class="mt-6 grid gap-4 lg:grid-cols-3">
            <.point
              title={dgettext("pages", "The server has the last word")}
              class="lg:col-span-2"
            >
              {dgettext(
                "pages",
                "What somebody presses, moves or chooses is an event of your LiveView. Say no, and it goes back."
              )}
              <:sample>
                <pre
                  tabindex="0"
                  dir="ltr"
                  class="overflow-x-auto p-4 font-mono text-xs/6"
                  phx-no-format
                ><code>{sample()}</code></pre>
              </:sample>
            </.point>
            <.point title={dgettext("pages", "One command")}>
              {dgettext(
                "pages",
                "It copies the component and what it needs. From then on the files are yours."
              )}
              <:sample>
                <div dir="ltr" class="p-4 font-mono text-xs/6">
                  <p><span class="text-muted-foreground">$</span> mix moja_ui.add kanban</p>
                  <p
                    :for={file <- @copied}
                    class="flex items-center gap-1.5 text-muted-foreground"
                  >
                    <.icon name="check" class="size-3.5 text-success" />{file}
                  </p>
                </div>
              </:sample>
            </.point>
            <.point title={dgettext("pages", "In your language")}>
              {dgettext(
                "pages",
                "English and Kiswahili come with it, and every part works from right to left."
              )}
              <:sample>
                <ul class="grid gap-2 p-4 text-sm">
                  <li
                    :for={
                      {lang, dir, text} <- [
                        {"en", "ltr", "Your order is on its way"},
                        {"sw", "ltr", "Oda yako iko njiani"},
                        {"ar", "rtl", "طلبك في الطريق"}
                      ]
                    }
                    lang={lang}
                    dir={dir}
                    class="flex items-center justify-between gap-3 rounded-md border bg-background px-3 py-2"
                  >
                    {text}<.icon name="arrow-right" class="text-muted-foreground rtl:-scale-x-100" />
                  </li>
                </ul>
              </:sample>
            </.point>
            <.point title={dgettext("pages", "Your AI tool can read it")} class="lg:col-span-2">
              {dgettext(
                "pages",
                "The code is in your project, and every page of this site is there as Markdown."
              )}
              <:sample>
                <pre
                  tabindex="0"
                  dir="ltr"
                  class="overflow-x-auto border-b px-5 py-4 font-mono text-xs/6 text-muted-foreground"
                  phx-no-format
                ><code>{rules()}</code></pre>
                <ul class="grid gap-x-6 p-2 text-sm sm:grid-cols-2">
                  <li :for={{path, text} <- readable()}>
                    <.link
                      href={path}
                      class="flex items-center justify-between gap-3 rounded-md px-3 py-2 transition-colors hover:bg-accent"
                    >
                      <span class="font-mono text-xs" dir="ltr">{path}</span>
                      <span class="text-xs text-muted-foreground">{text}</span>
                    </.link>
                  </li>
                </ul>
              </:sample>
              <:link navigate="/docs/ai">{dgettext("pages", "Guide for AI tools")}</:link>
            </.point>
          </div>
        </section>

        <section
          id="questions"
          aria-labelledby="questions-title"
          class="grid items-start gap-6 pb-20 sm:pb-28 lg:grid-cols-[1fr_2fr] lg:gap-16"
        >
          <.section_head
            id="questions-title"
            title={dgettext("pages", "Good to know.")}
            more={dgettext("pages", "Short answers to what people ask first.")}
          />
          <div>
            <.accordion :let={a} id="faq" type="single" value="ready">
              <.accordion_item :for={{value, question, answer} <- questions()} {a} value={value}>
                <.accordion_trigger>{question}</.accordion_trigger>
                <.accordion_content>{answer}</.accordion_content>
              </.accordion_item>
            </.accordion>
            <.button navigate="/docs/faq" variant="link" size="sm" class="mt-2 px-0">
              {dgettext("pages", "All questions and answers")}
            </.button>
          </div>
        </section>

        <section id="sponsor" class="grid justify-items-center gap-4 border-t py-14">
          <h2 class="text-sm font-normal text-muted-foreground">
            {dgettext("pages", "Sponsored by")}
          </h2>
          <a
            href="https://github.com/algolab-cloud"
            class="rounded-md p-2 text-foreground transition-opacity hover:opacity-70"
          >
            <.algolab class="h-8 w-auto" />
          </a>
        </section>
      </div>
    </Layouts.app>
    """
  end

  attr :id, :string, required: true
  attr :title, :string, required: true
  attr :more, :string, required: true, doc: "The rest of the heading, in the quieter colour."
  slot :inner_block, doc: "A button at the end of the line."

  defp section_head(assigns) do
    ~H"""
    <div class="flex flex-wrap items-end justify-between gap-4">
      <h2
        id={@id}
        class="max-w-xl text-2xl leading-tight font-medium tracking-tight text-balance sm:text-3xl"
      >
        {@title} <span class="text-muted-foreground">{@more}</span>
      </h2>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :title, :string, required: true
  attr :class, :any, default: nil
  slot :inner_block, required: true
  slot :sample, required: true

  slot :link do
    attr :navigate, :string
  end

  defp point(assigns) do
    ~H"""
    <div class={["flex min-w-0 flex-col rounded-2xl border border-border/70 bg-card p-1.5", @class]}>
      <div class="grid gap-1 px-3.5 pt-3.5 pb-5">
        <h3 class="font-medium">{@title}</h3>
        <p class="max-w-prose text-sm text-pretty text-muted-foreground">
          {render_slot(@inner_block)}
        </p>
        <.link
          :for={link <- @link}
          navigate={link.navigate}
          class="mt-1 w-fit text-sm font-medium underline underline-offset-4"
        >
          {render_slot(link)}
        </.link>
      </div>
      <div class="mt-auto min-w-0 overflow-hidden rounded-xl bg-muted/50">{render_slot(@sample)}</div>
    </div>
    """
  end

  attr :class, :string, default: nil

  # The sponsor's name as they write it.
  defp algolab(assigns) do
    ~H"""
    <svg viewBox="0 0 1003 251" fill="currentColor" role="img" aria-label="Algolab" class={@class}>
      <path
        transform="translate(0 251) scale(.1 -.1)"
        d="M1887 2502 c-26 -5 -27 -27 -27 -952 0 -804 2 -908 16 -928 20 -29 332 -35 372 -6 22 15 36 1836 14 1871 -7 11 -330 24 -375 15z M8655 2502 c-120 -2 -171 -6 -177 -15 -4 -6 -8 -427 -8 -934 0 -1087 -27 -953 191 -953 157 0 161 1 174 53 4 15 11 29 15 32 11 7 97 -24 111 -41 6 -8 19 -14 29 -14 9 0 28 -8 41 -18 103 -78 386 -69 566 18 46 22 88 40 94 40 34 0 214 206 244 278 16 40 35 78 42 84 7 6 13 18 13 27 0 9 7 44 16 76 36 139 14 346 -52 475 -18 36 -39 81 -47 100 -20 47 -142 172 -194 199 -24 12 -43 25 -43 29 0 5 -21 18 -47 30 -194 85 -483 83 -659 -5 -76 -38 -74 -46 -74 251 0 325 26 293 -235 288z m746 -865 c152 -67 237 -296 174 -467 -9 -25 -21 -59 -26 -76 -44 -145 -375 -229 -493 -126 -12 10 -37 29 -57 42 -100 66 -167 313 -109 408 11 18 20 38 20 44 0 20 70 116 100 138 104 74 273 90 391 37z M6002 2483 c-14 -35 -8 -1851 6 -1865 17 -17 385 -19 402 -2 11 11 15 1857 4 1875 -11 19 -404 11 -412 -8z M600 2019 c-126 -29 -160 -39 -202 -58 -27 -12 -48 -26 -48 -31 0 -5 -24 -22 -54 -39 -30 -17 -67 -48 -82 -68 -16 -21 -46 -55 -66 -77 -21 -21 -38 -45 -38 -53 0 -14 -37 -102 -65 -154 -58 -107 -50 -377 15 -514 15 -33 40 -85 54 -116 46 -99 258 -279 328 -279 5 0 22 -8 36 -19 85 -59 441 -64 512 -7 13 11 44 26 158 79 25 12 42 -2 42 -35 0 -46 314 -77 349 -34 8 9 10 199 9 692 l-3 679 -175 0 c-175 0 -175 0 -178 -32 -6 -61 -20 -61 -113 1 -23 16 -68 35 -98 43 -31 8 -72 18 -91 23 -42 11 -241 11 -290 -1z m365 -390 c73 -35 89 -52 157 -169 41 -69 48 -260 12 -303 -10 -12 -30 -43 -43 -69 -118 -236 -537 -210 -625 39 -83 234 -10 444 179 517 101 38 221 33 320 -15z M3020 2008 c-125 -30 -270 -109 -325 -178 -11 -14 -38 -45 -61 -70 -23 -25 -45 -60 -49 -77 -3 -18 -10 -35 -15 -38 -85 -53 -119 -512 -45 -605 7 -8 25 -44 41 -80 66 -152 210 -278 371 -326 29 -8 67 -22 84 -31 52 -26 282 -22 334 6 22 11 47 21 55 21 8 1 33 9 55 20 22 11 46 19 53 20 8 0 25 9 39 20 63 49 79 12 42 -99 -43 -126 -92 -181 -209 -232 -41 -17 -214 -8 -237 13 -11 10 -27 18 -35 18 -24 0 -128 89 -128 109 0 45 -25 51 -218 51 -112 0 -183 -4 -187 -10 -12 -19 15 -153 38 -191 44 -73 100 -154 109 -158 6 -2 34 -23 62 -46 81 -66 182 -104 311 -119 33 -4 83 -12 111 -18 137 -29 450 54 554 147 25 22 56 49 70 60 32 26 73 86 101 150 12 27 27 55 34 62 45 44 50 132 50 863 l0 695 -165 3 c-179 3 -190 0 -190 -54 0 -13 -5 -26 -11 -29 -12 -8 -69 13 -69 25 0 23 -106 63 -235 91 -73 15 -244 9 -335 -13z m384 -363 c70 -24 124 -66 151 -115 98 -179 104 -266 28 -409 -33 -62 -57 -95 -82 -112 -20 -12 -45 -31 -57 -41 -83 -73 -298 -59 -395 26 -84 72 -89 78 -95 105 -4 14 -14 37 -23 51 -29 45 -22 260 12 332 75 161 270 231 461 163z M4860 2020 c-19 -4 -64 -15 -100 -23 -80 -19 -214 -90 -273 -144 -39 -36 -137 -151 -137 -160 0 -7 -17 -45 -38 -85 -88 -168 -102 -472 -26 -570 6 -7 28 -48 48 -92 49 -105 171 -229 272 -276 38 -17 92 -42 119 -55 148 -70 420 -70 570 -1 84 39 123 56 129 56 45 0 231 194 265 276 13 33 32 68 41 79 80 98 70 432 -18 581 -16 27 -35 67 -41 87 -7 20 -24 45 -39 56 -15 10 -40 38 -57 60 -16 23 -47 51 -67 62 -21 10 -52 32 -70 47 -96 81 -424 139 -578 102z m311 -383 c164 -74 251 -357 155 -510 -7 -12 -16 -33 -19 -47 -16 -69 -182 -160 -292 -160 -112 0 -285 97 -301 169 -4 14 -13 36 -20 48 -55 87 -34 290 42 410 70 111 288 156 435 90z M7220 2019 c-176 -41 -203 -51 -284 -109 -82 -59 -190 -175 -214 -230 -8 -19 -23 -53 -33 -76 -11 -23 -19 -51 -19 -64 0 -12 -10 -38 -22 -58 -32 -52 -32 -296 0 -359 12 -23 22 -50 22 -59 0 -92 227 -394 296 -394 4 0 43 -17 88 -39 177 -84 451 -95 566 -22 114 72 163 83 185 41 23 -45 43 -50 189 -50 198 0 176 -89 176 703 0 502 -3 666 -12 675 -8 8 -60 12 -169 12 -168 0 -189 -6 -189 -51 0 -26 -26 -35 -48 -17 -35 30 -99 61 -152 75 -30 8 -71 18 -90 23 -42 11 -241 11 -290 -1z m305 -365 c22 -9 50 -18 63 -21 54 -13 148 -134 172 -222 44 -158 13 -266 -111 -391 -226 -226 -598 -56 -599 275 0 123 26 195 102 277 79 85 261 125 373 82z"
      />
    </svg>
    """
  end

  defp sample do
    """
    <.hold_button id="delete" on_confirm="delete">Hold to delete</.hold_button>

    def handle_event("delete", _params, socket) do
      {:noreply, assign(socket, :orders, Orders.clear())}
    end
    """
  end

  # From the guide "AI tools".
  defp rules do
    """
    ## User interface

    - See what exists with `mix moja_ui.list`, add with `mix moja_ui.add <name>`.
    - Colours are tokens: bg-primary, text-muted-foreground, border-border.
    """
  end

  # The files of a component and of those it is made of.
  defp copied(name) do
    entry = Registry.get(name)
    [name | entry["depends_on"] || []] |> Enum.uniq() |> Enum.take(4) |> Enum.map(&"ui/#{&1}.ex")
  end

  defp readable do
    [
      {"/llms.txt", dgettext("pages", "every page, a line each")},
      {"/components/kanban.md", dgettext("pages", "a component")},
      {"/docs/forms.md", dgettext("pages", "a guide")},
      {"/r/registry.json", dgettext("pages", "the list as data")}
    ]
  end

  defp questions do
    [
      {"ready", dgettext("pages", "Is it ready for use?"),
       dgettext(
         "pages",
         "It is young. You install it from GitHub, and names may change before the first release on Hex. The components are tested in Chromium, WebKit and Firefox."
       )},
      {"cost", dgettext("pages", "What does it cost?"),
       dgettext(
         "pages",
         "Nothing. The licence is MIT, for the library and for the copies in your app."
       )},
      {"node", dgettext("pages", "Do I need Node?"),
       dgettext(
         "pages",
         "No. Phoenix's own esbuild and Tailwind are enough. Only the optional chart library comes from npm."
       )},
      {"go", dgettext("pages", "Does it work without Phoenix?"),
       dgettext(
         "pages",
         "With Go, yes. Every component is there for templ and htmx as well, and looks the same. Choose Go on its page to see the code."
       )},
      {"edit", dgettext("pages", "May I edit the files?"),
       dgettext(
         "pages",
         "Yes, that is the idea. The installer sees your edits and never overwrites them unless you say so."
       )},
      {"beside", dgettext("pages", "Can I use it beside daisyUI or CoreComponents?"),
       dgettext(
         "pages",
         "Yes. Both can stay on one page, so you can move an app over screen by screen."
       )}
    ]
  end

  defp links(counts) do
    [
      {"/components", "component",
       dgettext("pages", "%{count} components", count: counts.components)},
      {"/blocks", "blocks", dgettext("pages", "%{count} blocks", count: counts.blocks)},
      {"/examples/dashboard", "monitor", dgettext("pages", "Whole pages")},
      {"/charts/area", "chart-area", dgettext("pages", "Charts")},
      {"/docs/ai-chat", "sparkles", dgettext("pages", "AI chat")},
      {"/themes", "palette", dgettext("pages", "Themes")}
    ]
  end
end
