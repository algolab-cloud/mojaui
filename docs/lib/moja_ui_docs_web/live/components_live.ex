defmodule MojaUIDocsWeb.ComponentsLive do
  @moduledoc "The index of the components and blocks, `/components`."
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents

  alias MojaUIDocs.{Markdown, Nav}

  @impl true
  def mount(_params, _session, socket) do
    groups = [
      {"all-components", dgettext("docs", "All components"), Nav.components()},
      {"all-ai", dgettext("docs", "AI"), Nav.ai()},
      {"all-blocks", dgettext("docs", "Blocks"), Nav.blocks()}
    ]

    {:ok,
     socket
     |> assign(:page_title, dgettext("docs", "Components"))
     |> assign(:page_description, Markdown.index_description())
     |> assign(:groups, Enum.reject(groups, fn {_, _, pages} -> pages == [] end))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash}>
      <.doc_page
        id="components"
        title={dgettext("docs", "Components")}
        description={@page_description}
        path="/components"
        toc={for {id, title, _} <- @groups, do: %{level: 2, id: id, title: title}}
      >
        <div class="space-y-12">
          <section :for={{id, title, pages} <- @groups} id={id} class="scroll-m-20">
            <.section_heading to={id}>{title}</.section_heading>
            <p :if={id == "all-ai"} class="mt-2 leading-7 text-muted-foreground">
              {dgettext("docs", "Pieces for a chat with an assistant, made of the components above.")}
              <.link
                navigate="/docs/ai-chat"
                class="font-medium text-foreground underline underline-offset-4"
              >
                {dgettext("docs", "How they work together")}
              </.link>
            </p>
            <ul class="mt-6 grid grid-cols-2 gap-x-6 gap-y-5 sm:grid-cols-3">
              <li :for={page <- pages}>
                <.link navigate={page.path} class="font-medium underline-offset-4 hover:underline">
                  {page.title}
                </.link>
              </li>
            </ul>
          </section>
          <p :if={@groups == []} class="text-muted-foreground">
            {dgettext("docs", "No components yet.")}
          </p>
        </div>
      </.doc_page>
    </Layouts.app>
    """
  end
end
