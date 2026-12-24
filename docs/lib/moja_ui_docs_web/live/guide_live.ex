defmodule MojaUIDocsWeb.GuideLive do
  @moduledoc """
  A guide page, `/docs/:page`, rendered from
  `priv/guides/<locale>/<page>.md`. A page missing in the current locale falls
  back to English. Only the pages listed in `pages/0` exist.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents

  @slugs ~w(installation theming dark-mode forms languages testing ui-sdk browser-support)

  @doc "The guide pages, in navigation order: `[{slug, title}]`, titles translated."
  @spec pages() :: [{String.t(), String.t()}]
  def pages, do: Enum.map(@slugs, &{&1, title(&1)})

  defp title("installation"), do: dgettext("docs", "Installation")
  defp title("theming"), do: dgettext("docs", "Theming")
  defp title("dark-mode"), do: dgettext("docs", "Dark mode")
  defp title("forms"), do: dgettext("docs", "Forms")
  defp title("languages"), do: dgettext("docs", "Languages")
  defp title("testing"), do: dgettext("docs", "Testing")
  defp title("ui-sdk"), do: dgettext("docs", "UI SDK")
  defp title("browser-support"), do: dgettext("docs", "Browser support")

  @impl true
  def mount(%{"page" => page}, _session, socket) do
    unless page in @slugs, do: raise(MojaUIDocs.NotFoundError, "no guide page #{inspect(page)}")

    guide = MojaUIDocs.Guides.load(page, socket.assigns.locale)

    {:ok,
     socket
     |> assign(:page, page)
     |> assign(:guide, guide)
     |> assign(:page_title, guide.title)
     |> assign(:page_description, guide.description)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash}>
      <.doc_page
        id="guide"
        data-page={@page}
        title={@guide.title}
        description={@guide.description}
        path={"/docs/" <> @page}
        toc={toc(@guide.body)}
      >
        <.markdown text={@guide.body} id="guide" />
      </.doc_page>
    </Layouts.app>
    """
  end
end
