defmodule MojaUIDocsWeb.ComponentLive do
  @moduledoc """
  A component page, `/components/:name`, built from the registry so nothing is
  typed twice (plan 9). In order: the name and the one-line description, the
  first example (rendered live, with its source), the install command, the other
  examples, the moduledoc with the class and gzipped size from `registry.json`,
  the attribute and slot tables from `__components__/0` and the keyboard table
  from the moduledoc's `## Keyboard` section.

  The moduledoc's first sentence says what the description says, so the page
  leaves it out when there is a description.

  The module is `MojaUI.Components.<Name>` (`dropdown_menu` is
  `MojaUI.Components.DropdownMenu`). A name with no module, no registry entry
  and no example is a 404.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUIDocsWeb.DocComponents

  alias MojaUIDocs.{Examples, Registry, SwDoc}

  # The example shown under the description: the first of these that the
  # component has, or else its first by name.
  @main_examples ~w(basic variants inline static horizontal image states keys values open
                    single settings bar)

  @impl true
  def mount(%{"name" => name}, _session, socket) do
    entry = Registry.get(name)
    examples = name |> Examples.for_component() |> main_first()
    module = component_module(name, entry != nil or examples != [])

    if is_nil(module) and is_nil(entry) and examples == [] do
      raise MojaUIDocs.NotFoundError, "no component #{inspect(name)}"
    end

    {intro, keyboard} = module |> moduledoc() |> split_keyboard()
    functions = functions(module)

    # On `sw` the body comes from `priv/registry/docs/<name>.sw.md` (`SwDoc`);
    # whatever the file lacks stays English.
    sw = if socket.assigns[:locale] == "sw", do: SwDoc.load(name)
    {intro, keyboard, functions} = localize(sw, intro, keyboard, functions)

    description = Registry.description(entry)
    intro = if description, do: drop_lead(intro), else: intro

    {:ok,
     socket
     |> assign(:page_title, name)
     |> assign(:name, (entry && entry["name"]) || name)
     |> assign(:entry, entry)
     |> assign(:description, description)
     |> assign(:intro, intro)
     |> assign(:keyboard, keyboard)
     |> assign(:functions, functions)
     |> assign(:examples, examples)
     |> assign(:query, %{})}
  end

  # An example may patch the page's URL (`?page=2`); it receives the query as an
  # assign and keeps its state there.
  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply, assign(socket, :query, URI.decode_query(URI.parse(uri).query || ""))}
  end

  @doc """
  The component module for a registry name, or `nil`. With `known?` (the name
  is in the registry or has examples) the module name is built; otherwise it
  is only found when its atom already exists, so a URL cannot create atoms.
  """
  @spec component_module(String.t(), boolean()) :: module() | nil
  def component_module(name, known?) do
    name = Examples.normalize(name)

    with true <- name =~ ~r/\A[a-z][a-z0-9_]*\z/,
         {:ok, module} <- concat(Macro.camelize(name), known?),
         true <- Code.ensure_loaded?(module),
         true <- function_exported?(module, :__components__, 0) do
      module
    else
      _ -> nil
    end
  end

  defp concat(camel, true), do: {:ok, Module.concat(MojaUI.Components, camel)}

  defp concat(camel, false) do
    {:ok, Module.safe_concat(MojaUI.Components, camel)}
  rescue
    ArgumentError -> :error
  end

  defp main_first(examples) do
    case Enum.find_value(@main_examples, fn name -> Enum.find(examples, &(&1.name == name)) end) do
      nil -> examples
      main -> [main | List.delete(examples, main)]
    end
  end

  # The text without its first sentence. A text that starts with something else
  # than prose (a heading, a list, code) is left as it is.
  @doc false
  def drop_lead(intro) do
    [first | rest] = String.split(String.trim_leading(intro, "\n"), ~r/\n[ \t]*\n/, parts: 2)

    if first =~ ~r/\A(?![ \t]{4}|```|[#|]|[-*] )/ do
      first =
        String.replace(first, ~r/\A.*?(?<!e\.g|i\.e)[.!?](?=\s+[\p{Lu}`\[]|\s*\z)\s*/su, "")

      Enum.join(Enum.reject([first | rest], &(&1 == "")), "\n\n")
    else
      intro
    end
  end

  defp moduledoc(nil), do: nil

  defp moduledoc(module) do
    case Code.fetch_docs(module) do
      {:docs_v1, _, _, _, %{"en" => doc}, _, _} -> doc
      _ -> nil
    end
  end

  defp localize(nil, intro, keyboard, functions), do: {intro, keyboard, functions}

  defp localize(sw, intro, keyboard, functions) do
    functions =
      for {fun, %{attrs: attrs, slots: slots} = info} <- functions do
        {fun,
         %{info | attrs: translate_docs(sw, fun, attrs), slots: translate_docs(sw, fun, slots)}}
      end

    {if(sw.intro == "", do: intro, else: sw.intro), sw.keyboard || keyboard, functions}
  end

  defp translate_docs(sw, fun, entries) do
    Enum.map(entries, fn entry ->
      case SwDoc.attr_doc(sw, fun, entry.name) do
        nil -> entry
        text -> Map.put(entry, :doc, text)
      end
    end)
  end

  # [{function_name, %{attrs: [...], slots: [...]}}], in source order.
  defp functions(nil), do: []

  defp functions(module) do
    module.__components__()
    |> Enum.filter(fn {fun, _info} -> function_exported?(module, fun, 1) end)
    |> Enum.sort_by(fn {_name, info} -> info[:line] || 0 end)
    |> Enum.map(fn {fun, info} ->
      {fun,
       %{
         attrs: Enum.sort_by(info[:attrs] || [], & &1[:line]),
         slots: Enum.sort_by(info[:slots] || [], & &1[:line])
       }}
    end)
  end

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign(:main, List.first(assigns.examples))
      |> assign(:more, Enum.drop(assigns.examples, 1))
      |> assign(:meta?, assigns.entry != nil and !assigns.entry["docs_only"])

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash}>
      <article id="component" data-component={@name} class="max-w-4xl space-y-10">
        <header class="space-y-3">
          <h1 class="text-3xl font-semibold tracking-tight">{@name}</h1>
          <p :if={@description} id="component-description" class="text-lg text-muted-foreground">
            {@description}
          </p>
        </header>

        <section :if={@main} id="preview" class="!mt-6">
          <.example example={@main} entry={@entry} query={@query} />
        </section>

        <section :if={!@entry || !@entry["docs_only"]} id="install" class="space-y-3">
          <h2 class="text-xl font-semibold tracking-tight">{dgettext("docs", "Installation")}</h2>
          <.code_block code={"mix moja_ui.add " <> @name} />
        </section>

        <section :if={@more != []} id="examples" class="space-y-6">
          <h2 class="text-xl font-semibold tracking-tight">{dgettext("docs", "Examples")}</h2>
          <.example :for={ex <- @more} example={ex} entry={@entry} query={@query} titled />
        </section>

        <section :if={@meta? || String.trim(@intro) != ""} id="about" class="space-y-4">
          <h2 class="text-xl font-semibold tracking-tight">{dgettext("docs", "About")}</h2>
          <.markdown
            :if={String.trim(@intro) != ""}
            text={@intro}
            demote
            class="text-muted-foreground"
          />
          <dl
            :if={@meta?}
            id="component-meta"
            class="flex flex-wrap gap-x-6 gap-y-1 text-xs text-muted-foreground"
          >
            <div class="flex gap-1">
              <dt>{dgettext("docs", "Class")}:</dt>
              <dd data-class={@entry["class"]}>
                {String.upcase(@entry["class"] || "")} · {Layouts.class_title(@entry["class"] || "")}
              </dd>
            </div>
            <div :if={@entry["js_gz_kb"]} class="flex gap-1">
              <dt>{dgettext("docs", "JavaScript, gzipped")}:</dt>
              <dd>{@entry["js_gz_kb"]} KB</dd>
            </div>
          </dl>
        </section>

        <section :if={@functions != []} id="api" class="space-y-6">
          <h2 class="text-xl font-semibold tracking-tight">{dgettext("docs", "API")}</h2>
          <div :for={{fun, info} <- @functions} id={"api-#{fun}"} class="space-y-3">
            <h3 class="font-mono text-base font-semibold">&lt;.{fun}&gt;</h3>
            <.attr_table :if={info.attrs != []} id={"attrs-#{fun}"} attrs={info.attrs} />
            <.slot_table :if={info.slots != []} id={"slots-#{fun}"} slots={info.slots} />
          </div>
        </section>

        <section :if={@keyboard} class="space-y-3">
          <h2 class="text-xl font-semibold tracking-tight">{dgettext("docs", "Keyboard")}</h2>
          <.keyboard_table keyboard={@keyboard} />
        </section>
      </article>
    </Layouts.app>
    """
  end

  attr :example, :map, required: true
  attr :entry, :map, default: nil
  attr :query, :map, required: true
  attr :titled, :boolean, default: false

  # One example: the live preview and its source.
  defp example(assigns) do
    ~H"""
    <div id={"example-" <> @example.name} class="space-y-3">
      <h3 :if={@titled && @example.module} class="text-lg font-medium">{@example.module.title()}</h3>
      <%!-- A block is a screen's width: no padding that would squeeze it. --%>
      <div class={[
        "flex min-h-40 items-center justify-center-safe rounded-xl border max-sm:overflow-x-auto",
        if(@entry && @entry["block"], do: "overflow-hidden p-0", else: "p-4 sm:p-10")
      ]}>
        <.live_component
          :if={@example.module}
          module={@example.module}
          id={"example-live-" <> @example.name}
          query={@query}
        />
      </div>
      <details class="rounded-lg border">
        <summary class="cursor-pointer px-4 py-2 text-sm font-medium">
          {dgettext("docs", "Source")}
        </summary>
        <pre class="overflow-x-auto border-t bg-muted p-4 text-sm leading-6"><code>{@example.source}</code></pre>
      </details>
    </div>
    """
  end
end
