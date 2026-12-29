defmodule MojaUIDocsWeb.SiteFooter do
  @moduledoc "The foot of the full-width pages: where everything is, and the name, large."
  use Phoenix.Component
  use Gettext, backend: MojaUIDocs.Gettext

  attr :repository, :string, default: nil

  def footer(assigns) do
    assigns = assign(assigns, :groups, groups())

    ~H"""
    <footer class="overflow-hidden border-t">
      <div class="mx-auto max-w-6xl px-4 pt-12 sm:px-6">
        <div class="grid grid-cols-2 gap-x-6 gap-y-10 md:grid-cols-[1.6fr_1fr_1fr_1fr]">
          <div class="col-span-2 grid content-start gap-3 text-sm md:col-span-1">
            <p class="flex items-center gap-2 text-base font-semibold">
              <MojaUIDocsWeb.Layouts.logo />
            </p>
            <p class="max-w-64 text-pretty text-muted-foreground">
              {dgettext(
                "pages",
                "Components for Phoenix LiveView. Copy them, change them, keep them."
              )}
            </p>
            <p :if={@repository} class="text-muted-foreground">
              {dgettext("docs", "The source code is available on")}
              <a
                href={@repository}
                class="font-medium text-foreground underline underline-offset-4"
              >GitHub</a>.
            </p>
          </div>
          <nav :for={{id, title, links} <- @groups} aria-labelledby={"foot-#{id}"}>
            <h2 id={"foot-#{id}"} class="text-sm font-medium">{title}</h2>
            <ul class="mt-3 grid gap-1 text-sm">
              <li :for={{path, text} <- links}>
                <.link
                  navigate={path}
                  class="inline-block py-1 text-muted-foreground transition-colors hover:text-foreground"
                >
                  {text}
                </.link>
              </li>
            </ul>
          </nav>
        </div>
        <%!-- The name, as wide as the page. A drawing, not a text. --%>
        <svg
          viewBox="0 0 330 104"
          fill="currentColor"
          aria-hidden="true"
          class="mt-8 w-full font-semibold tracking-tighter select-none"
        >
          <text x="165" y="76" text-anchor="middle" font-size="92" fill-opacity=".1">
            moja<tspan fill-opacity=".05">ui</tspan>
          </text>
        </svg>
      </div>
    </footer>
    """
  end

  defp groups do
    [
      {"library", dgettext("pages", "Library"),
       [
         {"/components", dgettext("pages", "Components")},
         {"/blocks", dgettext("pages", "Blocks")},
         {"/charts/area", dgettext("pages", "Charts")},
         {"/examples/dashboard", dgettext("pages", "Whole pages")},
         {"/docs/ai-chat", dgettext("pages", "AI chat")}
       ]},
      {"learn", dgettext("pages", "Learn"),
       [
         {"/docs/installation", dgettext("pages", "Installation")},
         {"/docs/theming", dgettext("pages", "Theming")},
         {"/docs/forms", dgettext("pages", "Forms")},
         {"/docs/accessibility", dgettext("pages", "Accessibility")},
         {"/docs/changelog", dgettext("pages", "Changelog")}
       ]},
      {"make", dgettext("pages", "Make it yours"),
       [
         {"/themes", dgettext("pages", "Theme builder")},
         {"/colors", dgettext("pages", "Colours")},
         {"/docs/languages", dgettext("pages", "Languages")},
         {"/docs/ai", dgettext("pages", "Guide for AI tools")},
         {"/docs/faq", dgettext("pages", "Questions and answers")}
       ]}
    ]
  end
end
