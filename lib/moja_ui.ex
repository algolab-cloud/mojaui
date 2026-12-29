defmodule MojaUI.Manifest do
  @moduledoc false
  # Reads `priv/static/moja_ui/manifest.json`. Kept in its own module, defined
  # before `MojaUI`, so `MojaUI` can call it while it compiles. Also used by
  # `MojaUI.Component`'s `manifest:` option in tests of the core.

  @doc false
  @spec read(Path.t()) :: %{sdk_version: String.t() | nil, compatible: [String.t()]}
  def read(path) do
    case File.read(path) do
      {:ok, body} ->
        manifest = JSON.decode!(body)
        sdk = manifest["sdk_version"]
        compatible = List.wrap(manifest["compatible"])
        %{sdk_version: sdk, compatible: Enum.uniq(Enum.reject([sdk | compatible], &is_nil/1))}

      {:error, :enoent} ->
        %{sdk_version: nil, compatible: []}

      {:error, reason} ->
        raise File.Error, reason: reason, action: "read", path: path
    end
  end
end

defmodule MojaUI do
  @moduledoc """
  mojaui: shadcn/ui-style components for Phoenix LiveView.

  This module carries the facts the copied components check against at compile
  time: the package version, the UI SDK build shipped in
  `priv/static/moja_ui/`, and the host's default sizes.

  The UI SDK facts come from `priv/static/moja_ui/manifest.json`, read when this
  module compiles. Its format:

      {"version": "<moja_ui version>",
       "sdk_version": "<pinned @ui-sdk/web version>",
       "compatible": ["<UI SDK versions the registry sources work with>"],
       "widgets": {"<widget>": {"file": "<widget>.js", "gz_kb": <number>}}}

  When the file is missing (while the registry itself is being developed),
  `sdk_version/0` is `nil` and `compatible_sdk_versions/0` is `[]`.
  """

  @version Mix.Project.config()[:version]

  @manifest_path Path.expand("../priv/static/moja_ui/manifest.json", __DIR__)
  @external_resource @manifest_path

  @manifest MojaUI.Manifest.read(@manifest_path)

  @doc "The version of the `moja_ui` package."
  @spec version() :: String.t()
  def version, do: @version

  @doc """
  The UI SDK (`@ui-sdk/web`) version this package's JavaScript was built with,
  or `nil` when `priv/static/moja_ui/manifest.json` is missing.
  """
  @spec sdk_version() :: String.t() | nil
  def sdk_version, do: @manifest.sdk_version

  @doc """
  The UI SDK versions the registry's component sources work with. It always
  includes `sdk_version/0` when there is one; `[]` when the manifest is missing.
  """
  @spec compatible_sdk_versions() :: [String.t()]
  def compatible_sdk_versions, do: @manifest.compatible

  @doc """
  A default the host sets once in its config, read at compile time.

  Use it in a module body, as a component does for its default size:

      @default_size MojaUI.default(:size, "default")

  It expands to `Application.compile_env(:moja_ui, [:defaults, key], fallback)`,
  so with `config :moja_ui, defaults: [size: "sm"]` the attribute is `"sm"`.
  Changing the config recompiles the modules that read it.
  """
  defmacro default(key, fallback) do
    quote do
      Application.compile_env(:moja_ui, [:defaults, unquote(key)], unquote(fallback))
    end
  end
end
