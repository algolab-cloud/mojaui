defmodule MojaUIDocs.ComponentPage do
  @moduledoc """
  Everything a component page says, read once for the page and for its Markdown.

  It comes from the registry entry, the component's module (moduledoc,
  `__components__/0`), its examples, `priv/registry/docs/<name>.sw.md`
  (`MojaUIDocs.SwDoc`) and `priv/registry/docs/<name>.usage.md` (`.usage.sw.md`
  in Kiswahili, English when that is missing). What it says of the Go edition
  comes from `MojaUIDocs.GoEdition`; a part with `edition: "liveview"` or `"go"`
  is for that edition alone.
  """
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUIDocs.{Example, Examples, GoEdition, Registry, SwDoc}
  alias MojaUIDocsWeb.DocComponents

  # A component with a gallery of its own shows a few examples and leads there.
  @galleries %{
    "chart" =>
      {"/charts/area",
       ~w(area_interactive bar_multiple line_dots donut_text radar_filled radial_gauge
          bar_horizontal tooltip_formatted live)}
  }

  @doc "The page of a component, or `nil` when there is none by that name."
  @spec load(String.t(), String.t()) :: map() | nil
  def load(name, locale) do
    entry = Registry.get(name)
    {gallery, examples} = few(name, Examples.ordered(name, entry))
    module = component_module(name, entry != nil or examples != [])

    if module || entry || examples != [],
      do: name |> build(entry, examples, module, locale) |> Map.put(:gallery, gallery)
  end

  defp few(name, examples) do
    case @galleries[Examples.normalize(name)] do
      nil -> {nil, examples}
      {path, names} -> {path, for(n <- names, e = Enum.find(examples, &(&1.name == n)), do: e)}
    end
  end

  defp build(name, entry, examples, module, locale) do
    name = (entry && entry["name"]) || Examples.normalize(name)
    {intro, keyboard} = module |> moduledoc() |> DocComponents.split_keyboard()

    # On `sw` the body comes from the Kiswahili file; what it lacks stays English.
    sw = if locale == "sw", do: SwDoc.load(name)
    {intro, keyboard, functions} = localize(sw, intro, keyboard, functions(module))
    description = Registry.description(entry)
    block? = !!(entry && entry["block"])

    go = GoEdition.examples(name)
    usage = usage(name, locale)

    page = %{
      name: name,
      title: Registry.title(name),
      path: "/components/" <> name,
      entry: entry,
      block?: block?,
      install?: command(name, entry) != nil,
      command: command(name, entry),
      description: description,
      intro: String.trim(if(description, do: drop_lead(intro), else: intro)),
      usage: usage,
      usage_parts: usage_parts(usage),
      keyboard: keyboard,
      functions: functions,
      examples: Enum.map(examples, &describe(&1, name, block?, go)),
      go?: go != %{},
      go: GoEdition.reference(name, functions, locale),
      depends_on: (entry && entry["depends_on"]) || [],
      widgets: (entry && entry["js"]) || [],
      source: source(entry)
    }

    Map.put(page, :toc, toc(page))
  end

  @doc "One example as `example_frame` takes it, or `nil`."
  @spec example(String.t(), String.t()) :: map() | nil
  def example(component, name) do
    entry = Registry.get(component)

    with %{module: module} = example when module != nil <-
           Enum.find(Examples.for_component(component), &(&1.name == name)),
         do:
           describe(
             example,
             component,
             !!(entry && entry["block"]),
             GoEdition.examples(component)
           )
  end

  # A pattern has nothing of its own to install: the command adds its parts.
  defp command(name, %{"docs_only" => true} = entry) do
    case entry["depends_on"] do
      [_ | _] = parts when name != nil -> "mix moja_ui.add " <> Enum.join(parts, " ")
      _ -> nil
    end
  end

  defp command(name, _entry), do: "mix moja_ui.add " <> name

  defp describe(example, component, block?, go) do
    module = example.module

    Map.merge(example, %{
      title: if(module, do: module.title(), else: Registry.title(example.name)),
      description: module && Example.description(module),
      full?: block? or (module != nil and Example.full?(module)),
      code: Examples.host_source(component, example.source),
      go: go[example.name]
    })
  end

  @doc "The usage text of a component in `locale`, or `nil`."
  @spec usage(String.t(), String.t()) :: String.t() | nil
  def usage(name, locale) do
    files = if locale == "sw", do: [".usage.sw.md", ".usage.md"], else: [".usage.md"]

    Enum.find_value(files, fn suffix ->
      case File.read(Path.join(SwDoc.dir(), Examples.normalize(name) <> suffix)) do
        {:ok, text} -> if String.trim(text) != "", do: text
        {:error, _} -> nil
      end
    end)
  end

  # The sections of the usage text. One with code of LiveView in it, or that
  # speaks of its events, is for LiveView alone; the others are true of both.
  defp usage_parts(nil), do: []

  defp usage_parts(text) do
    text
    |> String.split(~r/^(?=\#\# )/m, trim: true)
    |> Enum.chunk_by(&(&1 =~ ~r/```|phx-|handle_event|%\{|LiveView|`on_\w/))
    |> Enum.map(fn [first | _] = sections ->
      text = Enum.join(sections)
      live? = first =~ ~r/```|phx-|handle_event|%\{|LiveView|`on_\w/
      %{edition: if(live?, do: "liveview"), text: text}
    end)
  end

  # The component's own file, as `mix moja_ui.add` reads it.
  defp source(%{"files" => [file | _]}) do
    path = Path.join(Path.dirname(Registry.path()), file)

    case File.read(path) do
      {:ok, text} -> %{file: Path.basename(file), code: Examples.host_module(text)}
      {:error, _} -> nil
    end
  end

  defp source(_entry), do: nil

  # "On this page": `[%{level: 2 | 3, id: id, title: title}]`.
  defp toc(page) do
    [
      page.install? && h2("install", dgettext("docs", "Installation")),
      for part <- page.usage_parts, entry <- DocComponents.toc(part.text) do
        Map.put(entry, :edition, if(page.go?, do: part.edition))
      end,
      case page.examples do
        [_, _ | _] = [_ | more] ->
          [
            h2("examples", dgettext("docs", "Examples"))
            | Enum.map(more, &%{level: 3, id: "example-" <> &1.name, title: &1.title})
          ]

        _ ->
          []
      end,
      about?(page) && h2("about", dgettext("docs", "About")),
      if page.functions != [] do
        [
          h2("api", dgettext("docs", "API Reference"))
          | Enum.map(page.functions, fn {fun, _} ->
              %{
                level: 3,
                id: "api-#{fun}",
                title: to_string(fun),
                edition: if(page.go?, do: "liveview")
              }
            end)
        ]
      end,
      if page.go do
        for %{name: name} <- page.go.parts ++ page.go.types ++ page.go.funcs,
            do: %{level: 3, id: "go-#{name}", title: name, edition: "go"}
      end,
      page.keyboard && h2("keyboard", dgettext("docs", "Keyboard"))
    ]
    |> List.flatten()
    |> Enum.filter(&is_map/1)
  end

  @doc "Whether the page has an About section."
  def about?(page), do: page.intro != "" or meta?(page)

  @doc "Whether the page shows the registry's facts (class, size)."
  def meta?(page), do: page.entry != nil and !page.entry["docs_only"]

  defp h2(id, title), do: %{level: 2, id: id, title: title}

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

  # The text without its first sentence, which the description has said. A text
  # that starts with something else than prose (a heading, a list, code) is left
  # as it is.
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
end
