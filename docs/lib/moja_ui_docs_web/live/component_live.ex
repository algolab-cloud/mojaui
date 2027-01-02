defmodule MojaUIDocsWeb.ComponentLive do
  @moduledoc """
  A component page, `/components/:name`, built from the registry so nothing is
  typed twice (`MojaUIDocs.ComponentPage`). In order: the title and the one-line
  description, the main example (the first of the entry's `examples`), the
  installation, the usage text, the other examples, the moduledoc with the class
  and gzipped size, the attribute and slot tables, and the keyboard table.

  Above the first example the reader chooses LiveView or Go (`code_switch/1`).
  Both are in the page; what has `data-edition` shows for that one alone.

  A name with no module, no registry entry and no example is a 404.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents
  import MojaUIDocsWeb.ExampleFrame

  alias MojaUI.Components.Tabs
  alias MojaUIDocs.{ComponentPage, GoEdition, Registry}

  @impl true
  def mount(%{"name" => name}, _session, socket) do
    page =
      ComponentPage.load(name, socket.assigns.locale) ||
        raise(MojaUIDocs.NotFoundError, "no component #{inspect(name)}")

    {:ok,
     socket
     |> assign(:page, page)
     |> assign(:page_title, page.title)
     |> assign(:page_description, page.description)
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
    assigns =
      assign(assigns,
        main: List.first(assigns.page.examples),
        more: Enum.drop(assigns.page.examples, 1)
      )

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash}>
      <.doc_page
        id="component"
        data-component={@page.name}
        title={@page.title}
        description={@page.description}
        path={@page.path}
        toc={@page.toc}
        wide={@page.block?}
      >
        <div class="space-y-12">
          <section :if={@main} id="preview" aria-label={dgettext("docs", "Preview")}>
            <.code_switch :if={@page.go?} id="edition-switch" class="mb-4" />
            <div id={"example-" <> @main.name}>
              <.example_frame example={@main} query={@query} page={@current_path} go={@page.go?} />
            </div>
          </section>

          <section :if={@page.install?} id="install" class="scroll-m-20">
            <.section_heading to="install">{dgettext("docs", "Installation")}</.section_heading>
            <div data-edition={@page.go? && "liveview"}>
              <.installation page={@page} />
            </div>
            <div :if={@page.go?} id="install-go" data-edition="go" class="mt-4 grid grid-cols-1 gap-4">
              <.source id="install-go-command" code={GoEdition.command()} lang="bash" />
              <p class="leading-7">
                {dgettext(
                  "docs",
                  "Once for all components. What else an app needs, and how it answers events, is in the guide:"
                )}
                <.link navigate="/docs/go" class="font-medium underline underline-offset-4">
                  {dgettext("docs", "Go and htmx")}
                </.link>
              </p>
              <.source id="install-go-import" code={GoEdition.import()} lang="go" />
            </div>
          </section>

          <section :if={@page.usage} id="usage-text" class="space-y-10">
            <div
              :for={{part, i} <- Enum.with_index(@page.usage_parts)}
              data-edition={@page.go? && part.edition}
            >
              <.markdown text={part.text} id={"usage-part-#{i}"} />
            </div>
          </section>

          <section :if={@more != []} id="examples" class="scroll-m-20 space-y-10">
            <.section_heading to="examples">{dgettext("docs", "Examples")}</.section_heading>
            <div :for={ex <- @more} id={"example-" <> ex.name} class="scroll-m-20">
              <.section_heading level={3} to={"example-" <> ex.name}>{ex.title}</.section_heading>
              <p :if={ex.description} class="mt-2 leading-7">{inline_markdown(ex.description)}</p>
              <.example_frame
                example={ex}
                query={@query}
                page={@current_path}
                go={@page.go?}
                class="mt-4"
              />
            </div>
            <p :if={@page.gallery} id="gallery-link" class="leading-7">
              <.link navigate={@page.gallery} class="font-medium underline underline-offset-4">
                {dgettext("docs", "See all the charts, by kind")}
              </.link>
            </p>
          </section>

          <section :if={ComponentPage.about?(@page)} id="about" class="scroll-m-20 space-y-4">
            <.section_heading to="about">{dgettext("docs", "About")}</.section_heading>
            <.markdown
              :if={@page.intro != ""}
              text={@page.intro}
              id="about-text"
              prefix="about-"
              demote
            />
            <dl
              :if={ComponentPage.meta?(@page)}
              id="component-meta"
              class="flex flex-wrap gap-x-6 gap-y-1 text-sm text-muted-foreground"
            >
              <div class="flex gap-1">
                <dt>{dgettext("docs", "Built with")}:</dt>
                <dd data-class={@page.entry["class"]}>
                  {Layouts.class_title(@page.entry["class"] || "")}
                </dd>
              </div>
              <div :if={@page.entry["js_gz_kb"]} class="flex gap-1">
                <dt>{dgettext("docs", "JavaScript, gzipped")}:</dt>
                <dd>{@page.entry["js_gz_kb"]} KB</dd>
              </div>
            </dl>
          </section>

          <section
            :if={@page.functions != [] or @page.go != nil}
            id="api"
            class="scroll-m-20 space-y-8"
          >
            <.section_heading to="api">{dgettext("docs", "API Reference")}</.section_heading>
            <div
              :for={{fun, info} <- @page.functions}
              id={"api-#{fun}"}
              data-edition={@page.go? && "liveview"}
              class="scroll-m-20 space-y-3"
            >
              <.section_heading level={3} to={"api-#{fun}"} class="font-mono text-[0.9375rem]">
                &lt;.{fun}&gt;
              </.section_heading>
              <.attr_table :if={info.attrs != []} id={"attrs-#{fun}"} attrs={info.attrs} />
              <.slot_table :if={info.slots != []} id={"slots-#{fun}"} slots={info.slots} />
            </div>
            <.go_reference :if={@page.go} go={@page.go} />
          </section>

          <section :if={@page.keyboard} id="keyboard" class="scroll-m-20 space-y-4">
            <.section_heading to="keyboard">{dgettext("docs", "Keyboard")}</.section_heading>
            <.keyboard_table keyboard={@page.keyboard} />
          </section>
        </div>
      </.doc_page>
    </Layouts.app>
    """
  end

  attr :page, :map, required: true

  # The command, or the same by hand: what it needs, its scripts and its source.
  defp installation(assigns) do
    ~H"""
    <div>
      <Tabs.tabs :if={@page.source} id="install-tabs" value="command" class="mt-4 gap-4">
        <Tabs.tabs_list
          for="install-tabs"
          variant="line"
          label={dgettext("docs", "Installation")}
          class="gap-5 p-0"
        >
          <Tabs.tabs_trigger for="install-tabs" value="command" class="px-0">
            {dgettext("docs", "Command")}
          </Tabs.tabs_trigger>
          <Tabs.tabs_trigger for="install-tabs" value="manual" class="px-0">
            {dgettext("docs", "Manual")}
          </Tabs.tabs_trigger>
        </Tabs.tabs_list>
        <Tabs.tabs_content for="install-tabs" value="command" selected>
          <.command command={@page.command} />
        </Tabs.tabs_content>
        <Tabs.tabs_content for="install-tabs" value="manual">
          <.manual page={@page} />
        </Tabs.tabs_content>
      </Tabs.tabs>
      <.command :if={!@page.source} command={@page.command} class="mt-4" />
      <p :if={!@page.source and @page.depends_on != []} id="made-of" class="mt-4 leading-7">
        {dgettext("docs", "A pattern, not a component: copy the code below. It is made of")}
        <span :for={{name, i} <- Enum.with_index(@page.depends_on)}><%= if i > 0 do %>, <% end %><.link
            navigate={"/components/" <> name}
            class="font-medium underline underline-offset-4"
          >{Registry.title(name)}</.link></span>.
      </p>
    </div>
    """
  end

  attr :go, :map, required: true

  # The components, the types of their fields and the functions that help.
  defp go_reference(assigns) do
    ~H"""
    <div
      :for={part <- @go.parts ++ @go.types ++ @go.funcs}
      id={"go-#{part.name}"}
      data-edition="go"
      class="scroll-m-20 space-y-3"
    >
      <.section_heading level={3} to={"go-#{part.name}"} class="font-mono text-[0.9375rem]">
        ui.{part.name}
      </.section_heading>
      <p :if={part[:call]} class="font-mono text-xs leading-5 wrap-anywhere text-muted-foreground">
        {part.call}
      </p>
      <p :if={part.doc != ""} class="text-sm leading-6">{inline_markdown(part.doc)}</p>
      <.field_table
        :if={part[:fields] not in [nil, []]}
        id={"fields-#{part.name}"}
        fields={part.fields}
      />
    </div>
    """
  end

  attr :command, :string, required: true
  attr :class, :any, default: nil

  defp command(assigns) do
    ~H"""
    <div class={@class}>
      <.source id="install-command" code={@command} lang="bash" />
    </div>
    """
  end

  attr :page, :map, required: true

  defp manual(assigns) do
    ~H"""
    <ol
      id="install-manual"
      class="[counter-reset:step] space-y-8 [&>li]:relative [&>li]:ps-10 [&>li]:[counter-increment:step] [&>li]:before:absolute [&>li]:before:start-0 [&>li]:before:top-0 [&>li]:before:flex [&>li]:before:size-6 [&>li]:before:items-center [&>li]:before:justify-center [&>li]:before:rounded-md [&>li]:before:bg-muted [&>li]:before:text-xs [&>li]:before:font-medium [&>li]:before:content-[counter(step)]"
    >
      <li>
        <p class="leading-6">
          {dgettext("docs", "Set up the library once, as the installation guide shows.")}
          <.link navigate="/docs/installation" class="font-medium underline underline-offset-4">
            {dgettext("docs", "Installation")}
          </.link>
        </p>
      </li>
      <li :if={@page.depends_on != []}>
        <p class="leading-6">{dgettext("docs", "Add the components it is built from:")}</p>
        <ul class="mt-2 flex flex-wrap gap-x-4 gap-y-1">
          <li :for={name <- @page.depends_on}>
            <.link
              navigate={"/components/" <> name}
              class="font-medium underline underline-offset-4"
            >{Registry.title(name)}</.link>
          </li>
        </ul>
      </li>
      <li :if={@page.widgets != []}>
        <p class="leading-6">
          {inline_markdown(dgettext("docs", "Import its script in `assets/js/moja_ui.js`:"))}
        </p>
        <.source
          id="install-scripts"
          code={Enum.map_join(@page.widgets, "\n", &~s(import "moja_ui/#{&1}"))}
          lang="js"
          class="mt-3"
        />
      </li>
      <li>
        <p class="leading-6">
          {inline_markdown(
            dgettext(
              "docs",
              "Copy the source into `lib/my_app_web/components/ui/%{file}`, and put your app's name in place of `MyAppWeb`:",
              file: @page.source.file
            )
          )}
        </p>
        <div class="mt-3 [&_[data-source-fold]]:rounded-xl">
          <.live_component
            module={MojaUIDocsWeb.SourceFold}
            id="install-source"
            code={@page.source.code}
            name={@page.source.file}
            file={@page.source.file}
          />
        </div>
      </li>
      <li>
        <p class="leading-6">
          {inline_markdown(
            dgettext(
              "docs",
              "Import it where you use it, or in `html_helpers` for the whole app:"
            )
          )}
        </p>
        <.source
          id="install-import"
          code={"import MyAppWeb.Components.UI." <> Macro.camelize(@page.name)}
          lang="elixir"
          class="mt-3"
        />
      </li>
    </ol>
    """
  end
end
