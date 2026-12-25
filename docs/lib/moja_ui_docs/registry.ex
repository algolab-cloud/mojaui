defmodule MojaUIDocs.Registry do
  @moduledoc """
  The docs site's view of `priv/registry/registry.json`: navigation, a
  component's class and size, and the raw file served at `/r/registry.json`.

  The parsed file is kept until the file changes, so a rebuilt registry shows up
  without recompiling the docs app. The path can be changed with
  `config :moja_ui_docs, :registry_path, "…"` (tests use it).
  """

  @default_path Path.expand("../../../priv/registry/registry.json", __DIR__)

  @doc "The path of the registry file in use."
  @spec path() :: Path.t()
  def path, do: Application.get_env(:moja_ui_docs, :registry_path, @default_path)

  @doc "The raw JSON text of the registry, or `{\"components\": []}` when it is missing."
  @spec raw() :: String.t()
  def raw do
    case File.read(path()) do
      {:ok, body} -> body
      {:error, _} -> ~s({"components": []})
    end
  end

  @doc "Every component entry (string keys, as in the file), sorted by name."
  @spec components() :: [map()]
  def components do
    path = path()
    stamp = stamp(path)

    case :persistent_term.get({__MODULE__, path}, nil) do
      {^stamp, list} when stamp != nil ->
        list

      _ ->
        list = read(path)
        :persistent_term.put({__MODULE__, path}, {stamp, list})
        list
    end
  end

  defp stamp(path) do
    case File.stat(path) do
      {:ok, %{mtime: mtime, size: size, inode: inode}} -> {mtime, size, inode}
      {:error, _} -> nil
    end
  end

  defp read(path) do
    case MojaUI.Registry.load(path) do
      {:ok, %{"components" => list}} -> Enum.sort_by(list, & &1["name"])
      {:error, _} -> []
    end
  end

  @doc """
  How many there are of each: components and blocks (what `mix moja_ui.add`
  copies), patterns, other pages, widgets and examples.
  """
  @spec counts() :: %{atom() => non_neg_integer()}
  def counts do
    all = components()
    {pages, copied} = Enum.split_with(all, & &1["docs_only"])
    {patterns, pages} = Enum.split_with(pages, &(&1["group"] == "ai"))
    {blocks, components} = Enum.split_with(copied, & &1["block"])

    %{
      entries: length(all),
      components: length(components),
      blocks: length(blocks),
      patterns: length(patterns),
      pages: length(pages),
      widgets: all |> Enum.flat_map(&(&1["js"] || [])) |> Enum.uniq() |> length(),
      examples: all |> Enum.map(&length(&1["examples"] || [])) |> Enum.sum()
    }
  end

  @doc "One component entry by name (`-` and `_` are the same), or `nil`."
  @spec get(String.t()) :: map() | nil
  def get(name) do
    key = MojaUIDocs.Examples.normalize(name)
    Enum.find(components(), &(MojaUIDocs.Examples.normalize(&1["name"] || "") == key))
  end

  # Words of a name that are not simply capitalised.
  @words %{"otp" => "OTP", "ui" => "UI", "sdk" => "SDK", "rtl" => "RTL", "of" => "of"}

  @doc """
  The readable title of a component name: `"alert_dialog"` is `"Alert Dialog"`,
  `"input_otp"` is `"Input OTP"`. The same in every language, as the name is.
  """
  @spec title(String.t()) :: String.t()
  def title(name) when is_binary(name) do
    name
    |> String.split(["_", "-"], trim: true)
    |> Enum.map_join(" ", &(@words[&1] || String.capitalize(&1)))
  end

  @doc """
  The entry's description in the current locale, or `nil`.

  The English text is the `description` of the component's JSON part. Its
  translation lives in the component's own examples part
  (`priv/registry/gettext/parts/examples/<name>.<locale>.po`, domain
  `examples`, msgid = the English description), so parallel component cards
  never share a file. A missing translation falls back to English.
  """
  @spec description(map() | nil) :: String.t() | nil
  def description(%{"description" => text}) when is_binary(text) and text != "",
    do: Gettext.dgettext(MojaUI.Host.Gettext, "examples", text)

  def description(_entry), do: nil
end
