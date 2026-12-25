defmodule MojaUI.Theme.Stylesheet do
  @moduledoc """
  Reads and changes the token values of a `moja_ui.css`, and nothing else in it.

  Only declarations inside the first `:root { … }` and the first
  `.dark, [data-theme="dark"] { … }` count. Comments, order, spacing and every
  other rule stay byte for byte.
  """

  alias MojaUI.Theme

  @type values :: %{root: %{String.t() => String.t()}, dark: %{String.t() => String.t()}}

  @root ~S"(?:^|[\s}]):root\s*\{"
  @dark ~S'(?:^|[\s}])(?:\.dark|\[data-theme="?dark"?\])\s*(?:,[^{;]*)?\{'

  @doc "The token values of a style sheet, names without `--`."
  @spec read(String.t()) :: {:ok, values()} | {:error, :root | :dark}
  def read(css) do
    with {:ok, spans} <- spans(css) do
      {:ok, Map.new(spans, fn {block, found} -> {block, Map.new(found, &text(css, &1))} end)}
    end
  end

  defp text(css, {name, start, length}),
    do: {name, css |> binary_part(start, length) |> squeeze()}

  @doc """
  Writes values into a style sheet. Returns it with the tokens that it does not
  declare (`[{:root | :dark, token}]`), which were left out.
  """
  @spec put(String.t(), values()) ::
          {:ok, String.t(), [{:root | :dark, String.t()}]} | {:error, :root | :dark}
  def put(css, wanted) do
    with {:ok, spans} <- spans(css) do
      edits =
        for {block, found} <- spans,
            {name, start, length} <- found,
            value = wanted[block][name],
            squeeze(binary_part(css, start, length)) != value,
            do: {start, length, value}

      missing =
        for {block, tokens} <- Enum.sort(wanted),
            {name, _} <- Enum.sort(tokens),
            not List.keymember?(spans[block], name, 0),
            do: {block, name}

      {:ok, edits |> Enum.sort(:desc) |> Enum.reduce(css, &splice/2), missing}
    end
  end

  defp splice({start, length, value}, css) do
    <<before::binary-size(^start), _::binary-size(^length), rest::binary>> = css
    before <> value <> rest
  end

  @doc "A theme's values by block, as `put/2` takes them."
  @spec values(Theme.t()) :: values()
  def values(theme) do
    %{shared: shared, light: light, dark: dark} = Theme.values(theme)
    %{root: Map.merge(shared, light), dark: dark}
  end

  # `%{root: [{name, start, length}], dark: […]}`: where each value stands.
  defp spans(css) do
    masked = mask(css)

    with {:ok, root} <- block(masked, @root, :root),
         {:ok, dark} <- block(masked, @dark, :dark),
         do: {:ok, %{root: root, dark: dark}}
  end

  # Comments as spaces of the same length, so a rule in a comment is not a rule.
  defp mask(css) do
    Regex.replace(~r{/\*.*?\*/}s, css, &String.duplicate(" ", byte_size(&1)))
  end

  defp block(masked, pattern, name) do
    with [{start, length}] <- Regex.run(Regex.compile!(pattern, "m"), masked, return: :index),
         from = start + length,
         {size, _} <- :binary.match(masked, "}", scope: {from, byte_size(masked) - from}) do
      body = binary_part(masked, from, size - from)

      found =
        for [_, {n, n_length}, {v, v_length}] <-
              Regex.scan(~r/(?<![\w-])--([\w-]+)\s*:\s*([^;}]*[^;}\s])/, body, return: :index),
            do: {binary_part(body, n, n_length), from + v, v_length}

      {:ok, found}
    else
      _ -> {:error, name}
    end
  end

  @doc "A value on one line with single spaces, to compare two spellings."
  @spec squeeze(String.t()) :: String.t()
  def squeeze(value), do: value |> String.trim() |> String.replace(~r/\s+/, " ")
end
