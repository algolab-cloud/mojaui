defmodule MojaUIDocsWeb.GuideLive do
  @moduledoc """
  A guide page, `/docs/:page`, rendered from
  `priv/guides/<locale>/<page>.md`. A page missing in the current locale falls
  back to English. Only the pages listed in `sections/0` exist.

  ## A live example in a guide

  A line of its own such as

      <!-- example: data_table/basic -->

  becomes that example of the registry (`priv/registry/examples/data_table/basic.ex`),
  running on the page, with its source under it and a link to the component's page.
  An unknown example is left out; a test keeps the guides free of them.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents

  import MojaUIDocsWeb.ExampleFrame

  alias MojaUIDocs.{ComponentPage, Guides}

  @sections [
    start: ~w(introduction installation cli blocks),
    look: ~w(theming dark-mode rtl languages),
    build: ~w(forms data-table charts ai-chat javascript),
    keep: ~w(testing accessibility browser-support updating registry ai),
    more: ~w(faq changelog)
  ]
  @slugs Enum.flat_map(@sections, &elem(&1, 1))

  @doc "The guide pages, in navigation order: `[{slug, title}]`, titles translated."
  @spec pages() :: [{String.t(), String.t()}]
  def pages, do: Enum.map(@slugs, &{&1, title(&1)})

  @doc "The guide pages by section, in navigation order: `[{id, heading, [{slug, title}]}]`."
  @spec sections() :: [{atom(), String.t(), [{String.t(), String.t()}]}]
  def sections do
    for {section, slugs} <- @sections,
        do: {section, section_title(section), Enum.map(slugs, &{&1, title(&1)})}
  end

  defp section_title(:start), do: dgettext("docs", "Getting started")
  defp section_title(:look), do: dgettext("docs", "Look and language")
  defp section_title(:build), do: dgettext("docs", "Building screens")
  defp section_title(:keep), do: dgettext("docs", "Quality and upkeep")
  defp section_title(:more), do: dgettext("docs", "More")

  defp title("introduction"), do: dgettext("docs", "Introduction")
  defp title("installation"), do: dgettext("docs", "Installation")
  defp title("cli"), do: dgettext("docs", "Commands")
  defp title("blocks"), do: dgettext("docs", "Blocks")
  defp title("theming"), do: dgettext("docs", "Theming")
  defp title("dark-mode"), do: dgettext("docs", "Dark mode")
  defp title("rtl"), do: dgettext("docs", "Right to left")
  defp title("languages"), do: dgettext("docs", "Languages")
  defp title("forms"), do: dgettext("docs", "Forms")
  defp title("data-table"), do: dgettext("docs", "Data table")
  defp title("charts"), do: dgettext("docs", "Charts")
  defp title("ai-chat"), do: dgettext("docs", "AI chat")
  defp title("javascript"), do: dgettext("docs", "JavaScript and hooks")
  defp title("testing"), do: dgettext("docs", "Testing")
  defp title("accessibility"), do: dgettext("docs", "Accessibility")
  defp title("browser-support"), do: dgettext("docs", "Browser support")
  defp title("updating"), do: dgettext("docs", "Updating")
  defp title("registry"), do: dgettext("docs", "The registry")
  defp title("ai"), do: dgettext("docs", "AI tools")
  defp title("faq"), do: dgettext("docs", "Questions and answers")
  defp title("changelog"), do: dgettext("docs", "Changelog")

  @doc "The Markdown of a guide in a locale, or in English when it is not translated."
  @spec body(String.t(), String.t()) :: String.t()
  def body(locale, page) when page in @slugs, do: Guides.read(page, locale)

  @doc """
  Splits a guide into its text and its live examples, in order:
  `{:markdown, text}` and `{:example, component, name}`. A marker inside a code
  fence is text.
  """
  @spec segments(String.t()) :: [{:markdown, String.t()} | {:example, String.t(), String.t()}]
  def segments(body) do
    {segments, text, _fenced?} =
      body
      |> String.split(~r/\r?\n/)
      |> Enum.reduce({[], [], false}, fn line, {segments, text, fenced?} ->
        marker = Regex.run(~r/\A<!-- example: ([a-z0-9_]+)\/([a-z0-9_]+) -->\s*\z/, line)

        cond do
          String.starts_with?(String.trim(line), "```") ->
            {segments, [line | text], not fenced?}

          marker && not fenced? ->
            [_, component, name] = marker
            {[{:example, component, name} | markdown(segments, text)], [], false}

          true ->
            {segments, [line | text], fenced?}
        end
      end)

    segments |> markdown(text) |> Enum.reverse()
  end

  defp markdown(segments, lines) do
    text = lines |> Enum.reverse() |> Enum.join("\n") |> String.trim()
    if text == "", do: segments, else: [{:markdown, text} | segments]
  end

  @impl true
  def mount(%{"page" => page}, _session, socket) do
    unless page in @slugs, do: raise(MojaUIDocs.NotFoundError, "no guide page #{inspect(page)}")

    guide = Guides.load(page, socket.assigns.locale)

    {:ok,
     socket
     |> assign(:page, page)
     |> assign(:guide, guide)
     |> assign(:page_title, guide.title)
     |> assign(:page_description, guide.description)
     |> assign(:segments, guide.body |> segments() |> Enum.with_index())
     |> assign(:query, %{})}
  end

  # An example may patch the page's URL (`?page=2`); it receives the query as an
  # assign and keeps its state there.
  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply, assign(socket, :query, URI.decode_query(URI.parse(uri).query || ""))}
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
        <%= for {segment, i} <- @segments do %>
          <%= case segment do %>
            <% {:markdown, text} -> %>
              <.markdown text={text} id={"guide-#{i}"} class={i > 0 && "mt-8"} />
            <% {:example, component, name} -> %>
              <.live_example component={component} name={name} query={@query} path={@current_path} />
          <% end %>
        <% end %>
      </.doc_page>
    </Layouts.app>
    """
  end

  attr :component, :string, required: true
  attr :name, :string, required: true
  attr :query, :map, required: true
  attr :path, :string, required: true

  defp live_example(assigns) do
    assigns = assign(assigns, :example, ComponentPage.example(assigns.component, assigns.name))

    ~H"""
    <figure
      :if={@example}
      id={"guide-example-#{@component}-#{@name}"}
      data-example={"#{@component}/#{@name}"}
      class="mt-8"
    >
      <.example_frame example={@example} query={@query} page={@path} prefix={"guide-#{@component}-"} />
      <figcaption class="mt-2 flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
        <span>{@example.title}</span>
        <.link
          navigate={"/components/" <> @component}
          class="font-medium text-link underline underline-offset-4"
        >
          {dgettext("docs", "More examples")}
        </.link>
      </figcaption>
    </figure>
    """
  end
end
