defmodule MojaUIDocs.NotFoundError do
  @moduledoc """
  Raised by a docs page whose component, example or guide does not exist.
  Phoenix answers it with a 404.
  """
  defexception message: "not found", plug_status: 404
end

defmodule MojaUIDocs.Examples do
  @moduledoc """
  Finds the registry examples and their source.

  An example lives in `priv/registry/examples/<component>/<example>.ex` and is
  the module `MojaUI.Examples.<Component>.<Example>` (see `MojaUIDocs.Example`).
  `module_for/2` resolves a URL to the module by that rule alone, without
  `registry.json`, so a component card can test its examples before the
  registry is rebuilt.

  The sources are read when this module compiles. Adding or removing an example
  file recompiles it (`__mix_recompile__?/0`).
  """

  @dir Path.expand("../../../priv/registry/examples", __DIR__)
  @files @dir |> Path.join("*/*.ex") |> Path.wildcard() |> Enum.sort()

  for file <- @files, do: @external_resource(file)

  @sources Map.new(@files, fn file ->
             {{file |> Path.dirname() |> Path.basename(), Path.basename(file, ".ex")},
              File.read!(file)}
           end)

  # Module names of the example files, made here so that resolving a URL never
  # depends on whether the module's atom exists yet (modules load lazily).
  @known Map.new(Map.keys(@sources), fn {c, e} ->
           {{c, e}, Module.concat([MojaUI.Examples, Macro.camelize(c), Macro.camelize(e)])}
         end)

  @doc false
  def __mix_recompile__? do
    @dir |> Path.join("*/*.ex") |> Path.wildcard() |> Enum.sort() != @files
  end

  @typedoc "One example of a component page."
  @type example :: %{name: String.t(), module: module() | nil, source: String.t()}

  @doc """
  The example module for a component name and an example name from a URL, or
  `nil` when there is none. Names may use `-` or `_` (`dropdown-menu`,
  `dropdown_menu`). No atom is created for an unknown name.
  """
  @spec module_for(String.t(), String.t()) :: module() | nil
  def module_for(component, example) when is_binary(component) and is_binary(example) do
    with {:ok, c} <- segment(component),
         {:ok, e} <- segment(example),
         {:ok, module} <- lookup(component, example, c, e),
         true <- Code.ensure_loaded?(module),
         true <- function_exported?(module, :__moja_example__, 0) do
      module
    else
      _ -> nil
    end
  end

  @doc """
  The examples of a component, in file-name order (`basic` first), each with
  its module and its source.
  """
  @spec for_component(String.t()) :: [example()]
  def for_component(component) do
    name = normalize(component)

    @sources
    |> Enum.filter(fn {{c, _e}, _src} -> c == name end)
    |> Enum.map(fn {{c, e}, src} -> %{name: e, module: module_for(c, e), source: src} end)
    |> Enum.sort_by(fn %{name: e} -> {e != "basic", e} end)
  end

  @doc "What the examples of a component are called: `[{title, name}]`."
  def titles(component),
    do: for(example <- for_component(component), do: {example.module.title(), example.name})

  @doc """
  The examples of a component in the order of its registry entry (the first is
  the page's main one). A file that the entry does not list comes last.
  """
  @spec ordered(String.t(), map() | nil) :: [example()]
  def ordered(component, entry) do
    listed = (entry && entry["examples"]) || []

    component
    |> for_component()
    |> Enum.sort_by(fn %{name: name} -> Enum.find_index(listed, &(&1 == name)) || 1000 end)
  end

  @doc """
  An example's source as it reads in a host app: the host's module names, plain
  text in place of the site's translations, and without the parts only this
  site uses (`title/0`, `description/0`, `full?/0`, `tick?/0`).
  """
  @spec host_source(String.t(), String.t()) :: String.t()
  def host_source(component, source) do
    {use_line, mount} = host_use(source)
    use_line = use_line <> colours_note(source)
    prefix = "MojaUI.Examples." <> Macro.camelize(normalize(component)) <> "."

    source
    |> String.replace(prefix, "MyAppWeb." <> Macro.camelize(normalize(component)))
    |> String.replace(~r/^  @moduledoc (?:false|"""[\s\S]*?^  """|"[^"\n]*")\n/m, "")
    |> String.replace("  use MojaUIDocs.Example\n", use_line)
    |> String.replace(site_highlight(), "")
    |> String.replace(
      ~r/(?:^  #[^\n]*\n)*(?:^  @impl [^\n]*\n)?^  def (?:title|description|full\?|tick\?)(?:\(\))?,\s+do:(?:.|\n)*?\n(?=\n|  def |  @|end)/m,
      ""
    )
    |> String.replace(
      ~r/(?:^  #[^\n]*\n)*(?:^  @impl [^\n]*\n)?^  def (?:title|description|full\?|tick\?)(?:\(\))? do\n[\s\S]*?^  end\n/m,
      ""
    )
    |> String.replace(~r/(?=\n  @impl true\n  def (?!mount))/, mount, global: false)
    |> plain_text()
    |> host_module()
    |> String.replace(~r/\n{3,}/, "\n\n")
    |> String.replace(~r/(defmodule [^\n]+ do\n)\n+/, "\\1")
  end

  # The site colours code with a module that a host does not have. The code to copy
  # works without it, and says why it has no colours.
  defp colours_note(source) do
    if source =~ site_highlight(),
      do: """

        # The colours in the preview come from this site's own highlighter. For
        # colours in your app, give code_block a `highlight` function.
      """,
      else: ""
  end

  defp site_highlight, do: ~r/\s+highlight=\{&MojaUIDocs\.Highlight\.lines\/2\}/

  # `use MojaUIDocs.Example` brings `cn/1` and `variants/2` too.
  defp host_use(source) do
    helpers = if source =~ ~r/\b(?:cn|variants)\(/, do: "  import MojaUI.CN\n", else: ""

    # The site gives every example a `@tick`; a host has to start it itself.
    mount =
      if source =~ "@tick" and not (source =~ "def mount("),
        do: "\n  @impl true\n  def mount(socket), do: {:ok, assign(socket, :tick, 0)}\n",
        else: ""

    {"  use MyAppWeb, :live_component\n" <> helpers, mount}
  end

  @string ~S'"((?:\\.|[^"\\])*)"'

  defp plain_text(source) do
    call = ~S'dgettext\(\s*"examples",\s*' <> @string <> ~S'\s*\)'

    source
    # An attribute, `label={dgettext("examples", "Name")}`, and a text of its own.
    |> replace("=\\{" <> call <> "\\}", fn text -> "=" <> quoted(text) end)
    |> replace("(?<![=\\w])\\{" <> call <> "\\}", fn text ->
      if text =~ ~r/[\\{}<>]/, do: ~s({"#{text}"}), else: text
    end)
    |> replace(call, fn text -> ~s("#{text}") end)
    |> String.replace(~r/\bd(n?gettext)\(\s*"examples",\s*/, "\\1(")
    |> String.replace(
      ~r/\bGettext\.d(n?gettext\(\s*MojaUI\.Host\.Gettext,)\s*"examples",/,
      "Gettext.\\1"
    )
  end

  defp quoted(text), do: if(text =~ "\\", do: ~s({"#{text}"}), else: ~s("#{text}"))

  defp replace(source, pattern, fun),
    do: Regex.replace(Regex.compile!(pattern), source, fn _, text -> fun.(text) end)

  @doc "Source with the module names that `mix moja_ui.add` writes."
  @spec host_module(String.t()) :: String.t()
  def host_module(source) do
    source
    |> String.replace("MojaUI.Components.", "MyAppWeb.Components.UI.")
    |> String.replace("MojaUI.Host.Gettext", "MyAppWeb.Gettext")
  end

  @doc "The source of one example, or `nil`."
  @spec source(String.t(), String.t()) :: String.t() | nil
  def source(component, example),
    do: Map.get(@sources, {normalize(component), normalize(example)})

  @components Path.expand("../../../priv/registry/components", __DIR__)

  @doc "Whether the registry has a component file of this name."
  @spec component_source?(String.t()) :: boolean()
  def component_source?(name), do: File.exists?(Path.join(@components, name <> ".ex"))

  @doc "The source of a component, as the registry has it."
  @spec component_source(String.t()) :: String.t()
  def component_source(name), do: File.read!(Path.join(@components, name <> ".ex"))

  @doc "Every example, as `{component, example}`."
  @spec names() :: [{String.t(), String.t()}]
  def names, do: @sources |> Map.keys() |> Enum.sort()

  @doc false
  def normalize(name), do: String.replace(name, "-", "_")

  defp segment(name) do
    name = normalize(name)

    if name =~ ~r/\A[a-z][a-z0-9_]*\z/,
      do: {:ok, Macro.camelize(name)},
      else: :error
  end

  defp lookup(component, example, c, e) do
    case Map.fetch(@known, {normalize(component), normalize(example)}) do
      {:ok, module} -> {:ok, module}
      :error -> safe_concat([MojaUI.Examples, c, e])
    end
  end

  defp safe_concat(parts) do
    {:ok, Module.safe_concat(parts)}
  rescue
    ArgumentError -> :error
  end
end
