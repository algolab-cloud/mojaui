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

  alias MojaUI.Components.Button
  import MojaUIDocsWeb.DocComponents
  import MojaUIDocsWeb.ExampleFrame

  alias MojaUIDocs.{ComponentPage, Guides}

  @sections [
    start: ~w(introduction installation go cli blocks),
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
  defp title("go"), do: dgettext("docs", "Go and htmx")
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
    all_toc = toc(assigns.guide.body)
    h2_toc = Enum.filter(all_toc, &(&1.level == 2))

    assigns =
      assign(assigns,
        page_toc: if(assigns.page == "installation", do: h2_toc, else: all_toc),
        new_app_id: Enum.at(h2_toc, 1) && Enum.at(h2_toc, 1).id,
        existing_app_id: Enum.at(h2_toc, 2) && Enum.at(h2_toc, 2).id
      )

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash}>
      <.doc_page
        id="guide"
        data-page={@page}
        title={@guide.title}
        description={@guide.description}
        path={"/docs/" <> @page}
        toc={@page_toc}
      >
        <.install_intro
          :if={@page == "installation"}
          new_app_id={@new_app_id}
          existing_app_id={@existing_app_id}
        />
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

  attr :new_app_id, :string, default: nil
  attr :existing_app_id, :string, default: nil

  defp install_intro(assigns) do
    ~H"""
    <div class="mb-10 space-y-6">
      <div class="rounded-xl border border-emerald-500/35 bg-emerald-500/10 px-4 py-3 text-sm leading-6 text-foreground dark:border-emerald-500/30 dark:bg-emerald-500/10">
        <strong class="font-semibold">{dgettext("docs", "Recommended for new projects:")}</strong>
        {dgettext("docs", "Use")}
        <.link navigate="/themes" class="font-medium underline underline-offset-4">
          {dgettext("docs", "Theme builder")}
        </.link>
        {dgettext(
          "docs",
          "to pick your preset visually and generate the right setup command for your app."
        )}
      </div>

      <p class="text-sm text-foreground">
        {dgettext("docs", "Choose the setup that matches your starting point.")}
      </p>

      <div class="grid gap-3 sm:grid-cols-3">
        <.link
          navigate="/themes"
          class="flex flex-col gap-1.5 rounded-xl bg-muted/60 p-4 transition-colors hover:bg-muted"
        >
          <span class="text-sm font-semibold text-foreground">
            {dgettext("docs", "Use Theme builder")}
          </span>
          <span class="text-xs leading-5 text-muted-foreground">
            {dgettext("docs", "Build your preset visually and generate a setup command.")}
          </span>
        </.link>
        <a
          :if={@new_app_id}
          href={"#" <> @new_app_id}
          class="flex flex-col gap-1.5 rounded-xl bg-muted/60 p-4 transition-colors hover:bg-muted"
        >
          <span class="text-sm font-semibold text-foreground">
            {dgettext("docs", "Use the CLI")}
          </span>
          <span class="text-xs leading-5 text-muted-foreground">
            {dgettext("docs", "Create a new Phoenix 1.8 app and install mojaui from the terminal.")}
          </span>
        </a>
        <a
          :if={@existing_app_id}
          href={"#" <> @existing_app_id}
          class="flex flex-col gap-1.5 rounded-xl bg-muted/60 p-4 transition-colors hover:bg-muted"
        >
          <span class="text-sm font-semibold text-foreground">
            {dgettext("docs", "Existing project")}
          </span>
          <span class="text-xs leading-5 text-muted-foreground">
            {dgettext("docs", "Add mojaui to a Phoenix LiveView app you already created.")}
          </span>
        </a>
      </div>

      <div class="space-y-3 pt-2">
        <h2 class="scroll-m-20 text-xl font-semibold tracking-tight">
          {dgettext("docs", "Use Theme builder")}
        </h2>
        <p class="leading-7 text-foreground">
          {dgettext(
            "docs",
            "Build your preset visually, preview your choices in light and dark mode, and copy one command into your Phoenix app."
          )}
        </p>
        <div>
          <Button.button navigate="/themes">{dgettext("docs", "Open Theme builder")}</Button.button>
        </div>
      </div>
    </div>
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
