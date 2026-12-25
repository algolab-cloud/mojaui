defmodule MojaUI.Installer.Init do
  @moduledoc """
  The pure parts of `mix moja_ui.init`: patching the host's `app.css`, `app.js`
  and application module, and reading its `CoreComponents` for names that
  collide with MojaUI's.

  Every patch function takes the file's current content and returns
  `{:ok, new_content}` (the same content when the line is already there), or
  `{:manual, line}` when the file has no safe place for the line, so the task
  prints the line for the developer to add.
  """

  @css_line ~s(@import "./moja_ui.css";)
  @js_line ~s(import "./moja_ui")
  @child "TwMerge.Cache"

  @browser_floor "Chrome 114, Safari 17, Firefox 125 (Popover API, ElementInternals)"

  # Function names MojaUI defines or will define (plan 4.1 and 4.2, in snake
  # case). The registry's own names are added to these at run time, so the
  # collision list also covers components the installed version does not ship
  # yet: a host that adds them later needs no second `except:` edit.
  @names ~w(
    accordion alert alert_dialog aspect_ratio avatar badge bar_list breadcrumb
    button button_group calendar card carousel chart checkbox collapsible
    combobox command context_menu data_list data_table date_picker
    date_range_filter dialog drawer dropdown_menu empty field filter_chip
    funnel_chart hover_card icon input input_group input_otp item kbd label
    menubar meter native_select navigation_menu number_input pagination panel
    popover progress radio_group resizable scroll_area segmented select
    separator sheet sidebar skeleton slider spinner stat switch table tabs
    textarea time_chart toast toggle toggle_group toolbar tooltip
  )

  @doc "The line `init` adds to `app.css`."
  @spec css_line() :: String.t()
  def css_line, do: @css_line

  @doc "The line `init` adds to `app.js`."
  @spec js_line() :: String.t()
  def js_line, do: @js_line

  @doc "The child `init` adds to the application's supervision tree."
  @spec child() :: String.t()
  def child, do: @child

  @doc "The browser floor that MojaUI's widgets need (plan 5.4)."
  @spec browser_floor() :: String.t()
  def browser_floor, do: @browser_floor

  @doc """
  Adds `@import "./moja_ui.css";` to `app.css`, on the line after the
  `@import "tailwindcss"` line. Tailwind must come first: the theme's
  `@theme inline` and `@layer base` blocks extend it.

  It also turns the app's own one-line `@custom-variant dark …;` into a
  comment. Tailwind keeps the last definition of a variant, and `mix phx.new`
  declares `dark` after the imports for `[data-theme=dark]` only, so
  without this a `.dark` class would switch MojaUI's tokens but not its
  `dark:` utilities. MojaUI's variant (in `moja_ui.css`) matches both `.dark`
  and `[data-theme=dark]`, so the app's own theme switch keeps working.
  """
  @spec patch_css(String.t()) :: {:ok, String.t()} | {:manual, String.t()}
  def patch_css(content) do
    cond do
      content =~ ~r/^\s*@import\s+["']\.\/moja_ui(\.css)?["']/m ->
        {:ok, comment_dark_variant(content)}

      content =~ ~r/^[ \t]*@import\s+["']tailwindcss["'][^\n]*\n/m ->
        {:ok,
         ~r/^([ \t]*@import\s+["']tailwindcss["'][^\n]*\n)/m
         |> Regex.replace(content, "\\1#{@css_line}\n", global: false)
         |> comment_dark_variant()}

      true ->
        {:manual, @css_line}
    end
  end

  # Only an active, single-line declaration: a commented one starts with `/*`.
  defp comment_dark_variant(content) do
    Regex.replace(
      ~r/^([ \t]*)(@custom-variant[ \t]+dark\b[^\n]*;)[ \t]*$/m,
      content,
      "\\1/* \\2 (replaced by MojaUI's dark variant in moja_ui.css, which also matches .dark) */"
    )
  end

  @doc """
  Adds `import "./moja_ui"` to `app.js`, after its last top-level `import`
  line, so the UI SDK widgets are defined when LiveView connects.
  """
  @spec patch_js(String.t()) :: {:ok, String.t()} | {:manual, String.t()}
  def patch_js(content) do
    lines = String.split(content, "\n")

    cond do
      Enum.any?(lines, &(&1 =~ ~r/^\s*import\s+["']\.\/moja_ui(\.js)?["']/)) ->
        {:ok, content}

      # A multi-line import (`import {\n a,\n b\n} from "x"`) has its last line
      # starting with `}`; only single-line imports are anchors.
      last = last_index(lines, &(&1 =~ ~r/^import\s.*["'][^"']+["'];?\s*$/)) ->
        {before, rest} = Enum.split(lines, last + 1)
        {:ok, Enum.join(before ++ [@js_line] ++ rest, "\n")}

      true ->
        {:manual, @js_line}
    end
  end

  @doc """
  Adds `TwMerge.Cache` as the first child in the application's
  `children = [` list, which `cn/1` needs (see `MojaUI.CN`).
  """
  @spec patch_application(String.t()) :: {:ok, String.t()} | {:manual, String.t()}
  def patch_application(content) do
    cond do
      content =~ ~r/\bTwMerge\.Cache\b/ ->
        {:ok, content}

      match = Regex.run(~r/^([ \t]*)children\s*=\s*\[[ \t]*\n/m, content, return: :index) ->
        [{start, len}, {indent_at, indent_len}] = match
        indent = binary_part(content, indent_at, indent_len) <> "  "
        cut = start + len

        {:ok,
         binary_part(content, 0, cut) <>
           "#{indent}# Class merging for MojaUI components (MojaUI.CN.cn/1)\n" <>
           "#{indent}#{@child},\n" <>
           binary_part(content, cut, byte_size(content) - cut)}

      true ->
        {:manual, @child}
    end
  end

  @doc """
  The function names the host's `CoreComponents` source defines that MojaUI
  also defines, sorted. `extra` adds names (the registry's components).
  """
  @spec collisions(String.t(), [String.t()]) :: [String.t()]
  def collisions(core_components_source, extra \\ []) do
    ours = MapSet.new(@names ++ Enum.map(extra, &String.replace(&1, "-", "_")))

    ~r/^\s*def\s+([a-z_][a-zA-Z0-9_]*[?!]?)\s*\(/m
    |> Regex.scan(core_components_source, capture: :all_but_first)
    |> List.flatten()
    |> Enum.uniq()
    |> Enum.filter(&MapSet.member?(ours, &1))
    |> Enum.sort()
  end

  @doc """
  The `import` line for `html_helpers` that keeps the host's `CoreComponents`
  but leaves the colliding names to MojaUI.
  """
  @spec except_line(String.t(), [String.t()]) :: String.t()
  def except_line(core_module, names) do
    except = Enum.map_join(names, ", ", &"#{&1}: 1")
    "import #{core_module}, except: [#{except}]"
  end

  @doc """
  The module name defined in a source file, or `nil`.
  """
  @spec module_name(String.t()) :: String.t() | nil
  def module_name(source) do
    case Regex.run(~r/^\s*defmodule\s+([A-Z][\w.]*)\s+do/m, source) do
      [_, module] -> module
      nil -> nil
    end
  end

  @doc """
  The path given to a `{:moja_ui, path: "…"}` dependency in a host's
  `mix.exs`, or `nil` when the dependency is not a path dependency.
  """
  @spec path_dep(String.t()) :: String.t() | nil
  def path_dep(mix_exs) do
    case Regex.run(~r/\{\s*:moja_ui\s*,[^}]*\bpath:\s*"([^"]+)"/, mix_exs) do
      [_, path] -> path
      nil -> nil
    end
  end

  @doc """
  The host's deps folder, relative to its root: `deps_path:` in `mix.exs` (an app
  in an umbrella has `"../../deps"`), or `"deps"`.
  """
  @spec deps_path(String.t()) :: String.t()
  def deps_path(mix_exs) do
    case Regex.run(~r/^\s*deps_path:\s*"([^"]+)"/m, mix_exs) do
      [_, path] -> path
      nil -> "deps"
    end
  end

  defp last_index(list, fun) do
    list
    |> Enum.with_index()
    |> Enum.reduce(nil, fn {item, i}, acc -> if fun.(item), do: i, else: acc end)
  end
end
