defmodule MojaUIDocs.Registry do
  @moduledoc """
  The docs site's view of `priv/registry/registry.json`: navigation, a
  component's class and size, and the raw file served at `/r/registry.json`.

  The file is read on each call (it is small), so a rebuilt registry shows up
  without recompiling the docs app. The path can be changed with
  `config :moja_ui_docs, :registry_path, "…"` (tests use it).
  """

  @default_path Path.expand("../../../priv/registry/registry.json", __DIR__)

  @class_order ["a", "b", "c"]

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
    case MojaUI.Registry.load(path()) do
      {:ok, %{"components" => list}} -> Enum.sort_by(list, & &1["name"])
      {:error, _} -> []
    end
  end

  @doc "One component entry by name (`-` and `_` are the same), or `nil`."
  @spec get(String.t()) :: map() | nil
  def get(name) do
    key = MojaUIDocs.Examples.normalize(name)
    Enum.find(components(), &(MojaUIDocs.Examples.normalize(&1["name"] || "") == key))
  end

  # Words of a name that are not simply capitalised.
  @words %{"otp" => "OTP", "ui" => "UI", "sdk" => "SDK", "rtl" => "RTL"}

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

  @doc """
  The components grouped by class, in the order A, B, C, then the blocks:
  `[{"a", [entry]}, {"b", [entry]}, {"c", [entry]}, {"blocks", [entry]}]`,
  empty groups left out. A block is in `"blocks"` only, whatever its class.
  """
  @spec groups() :: [{String.t(), [map()]}]
  def groups do
    {blocks, plain} = Enum.split_with(components(), & &1["block"])
    by_class = Enum.group_by(plain, &(&1["class"] || "a"))

    classes =
      for class <- @class_order ++ (Map.keys(by_class) -- @class_order),
          entries = Map.get(by_class, class, []),
          entries != [],
          do: {class, entries}

    if blocks == [], do: classes, else: classes ++ [{"blocks", blocks}]
  end
end
