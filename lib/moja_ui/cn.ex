defmodule MojaUI.CN do
  @moduledoc """
  Class helpers: `cn/1` and `variants/2`, the Elixir counterparts of shadcn's
  `cn()` (clsx with tailwind-merge) and `cva()`.

  `use MojaUI.Component` imports both.

  Both call `TwMerge.merge/1`, which reads a cache table owned by
  `TwMerge.Cache`. The host starts it once, in its application's supervision
  tree (`mix moja_ui.init` adds the line):

      children = [
        TwMerge.Cache,
        # ...
      ]
  """

  @typedoc "A class value: a string, `nil`, `false`, a `{class, condition}` pair, or a nested list of these."
  @type class :: String.t() | atom() | {class(), as_boolean(term())} | [class()]

  @doc """
  Joins a class list into one string and merges conflicting Tailwind classes,
  so the later class wins. `nil`, `false` and `""` are dropped, nested lists are
  flattened, and a `{class, condition}` pair keeps `class` only when `condition`
  is truthy.

      iex> MojaUI.CN.cn(["px-4 h-9", "h-8"])
      "px-4 h-8"

      iex> MojaUI.CN.cn(["rounded-md", nil, false, "", ["text-sm", ["font-medium"]]])
      "rounded-md text-sm font-medium"

      iex> MojaUI.CN.cn(["border", {"opacity-50", true}, {"hidden", false}])
      "border opacity-50"

      iex> MojaUI.CN.cn(nil)
      ""

      iex> MojaUI.CN.cn(["w-72", "w-(--anchor-width)"])
      "w-(--anchor-width)"

  In a component, the caller's `class` goes last so it wins:

      class={cn(["inline-flex h-9", @class])}
  """
  @spec cn(class()) :: String.t()
  def cn(inputs) do
    case flatten(List.wrap(inputs)) do
      [] -> ""
      classes -> merge(Enum.join(classes, " "))
    end
  end

  # `TwMerge.merge/1` puts its whole configuration together before it looks in its cache,
  # which costs far more than the answer. So the cache is read here first.
  defp merge(classes) do
    key = "merge:" <> classes

    case TwMerge.Cache.retrieve(key) do
      nil ->
        merged = classes |> mark() |> TwMerge.merge() |> unmark()
        TwMerge.Cache.insert(key, merged)
        merged

      merged ->
        merged
    end
  end

  # TwMerge does not know Tailwind 4's `w-(--name)`: it kept `w-72` beside it, and the
  # stylesheet's order chose between them. While it merges, such a value is written in the
  # brackets that it does know. The names left out take a colour as well as a length, and
  # there `(--name)` is the colour, which TwMerge gets right.
  @variable ~r/(?<![^\s:!-])((?!(?:text|bg|border|ring|shadow|fill|stroke|outline|decoration|divide|accent|caret|from|via|to)-\()[a-z][a-z-]*-)\((--[\w-]+)\)(?=!?(?:\s|$))/

  defp mark(classes) do
    if String.contains?(classes, "(--"),
      do: Regex.replace(@variable, classes, "\\1[number:moja\\2]"),
      else: classes
  end

  defp unmark(classes), do: Regex.replace(~r/\[number:moja(--[\w-]+)\]/, classes, "(\\1)")

  defp flatten(list), do: Enum.flat_map(list, &normalize/1)

  defp normalize(nil), do: []
  defp normalize(false), do: []
  defp normalize(true), do: []
  defp normalize(""), do: []
  defp normalize(value) when is_binary(value), do: [value]
  defp normalize(value) when is_atom(value), do: [Atom.to_string(value)]
  defp normalize({class, condition}), do: if(condition, do: normalize(class), else: [])
  defp normalize(list) when is_list(list), do: flatten(list)

  defp normalize(other) do
    raise ArgumentError,
          "cn/1 expects strings, nil, false, {class, condition} pairs or lists of them, got: " <>
            inspect(other)
  end

  @doc """
  Resolves a variant spec and the component's assigns into one merged class
  string.

  The spec is a keyword list:

      [
        base: "inline-flex items-center rounded-md",
        variants: [
          variant: %{"default" => "bg-primary", "outline" => "border"},
          size: %{"default" => "h-9 px-4", "sm" => "h-8 px-3"}
        ],
        defaults: [variant: "default", size: "default"]
      ]

  For each key under `variants`, the value is taken from `assigns` (a map, such
  as a component's assigns, or a keyword list), or from `defaults` when it is
  `nil` or absent. Values are strings; an atom is read as its string. A key with
  no value and no default adds nothing.

      iex> spec = [
      ...>   base: "inline-flex rounded-md",
      ...>   variants: [
      ...>     variant: %{"default" => "bg-primary", "outline" => "border"},
      ...>     size: %{"default" => "h-9 px-4", "sm" => "h-8 px-3"}
      ...>   ],
      ...>   defaults: [variant: "default", size: "default"]
      ...> ]
      iex> MojaUI.CN.variants(spec, %{size: "sm"})
      "inline-flex rounded-md bg-primary h-8 px-3"
      iex> MojaUI.CN.variants(spec, variant: :outline)
      "inline-flex rounded-md border h-9 px-4"

  A value that the spec does not list raises `ArgumentError` naming the
  attribute, the value and the allowed values:

      iex> MojaUI.CN.variants([variants: [size: %{"sm" => "h-8"}]], %{size: "huge"})
      ** (ArgumentError) invalid value "huge" for attribute size. Allowed values: "sm"
  """
  @spec variants(keyword(), map() | keyword()) :: String.t()
  def variants(spec, assigns) when is_list(spec) do
    assigns = Map.new(assigns)
    defaults = Map.new(Keyword.get(spec, :defaults, []))

    chosen =
      for {key, options} <- Keyword.get(spec, :variants, []) do
        case Map.get(assigns, key) || Map.get(defaults, key) do
          nil -> nil
          value -> lookup!(options, key, value)
        end
      end

    cn([Keyword.get(spec, :base) | chosen])
  end

  defp lookup!(options, key, value) do
    string = if is_atom(value), do: Atom.to_string(value), else: value

    case Map.fetch(options, string) do
      {:ok, classes} ->
        classes

      :error ->
        allowed = options |> Map.keys() |> Enum.sort() |> Enum.map_join(", ", &inspect/1)

        raise ArgumentError,
              "invalid value #{inspect(value)} for attribute #{key}. Allowed values: #{allowed}"
    end
  end
end
