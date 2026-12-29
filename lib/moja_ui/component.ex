defmodule MojaUI.Component do
  @moduledoc """
  The first line of every mojaui component module.

      use MojaUI.Component
      use MojaUI.Component, sdk: "0.1.0-beta.26"

  It does four things:

    * `use Phoenix.Component` (other options, such as `:global_prefixes`, are
      passed on to it);
    * `import MojaUI.CN`, for `cn/1` and `variants/2`;
    * `alias Phoenix.LiveView.JS`;
    * `require MojaUI`, so `@default_size MojaUI.default(:size, "default")`
      works in the module body.

  ## The UI SDK stamp

  A class C component (one that renders UI SDK elements) passes `sdk:`, the UI
  SDK version it was copied for. When that version is neither
  `MojaUI.sdk_version/0` nor in `MojaUI.compatible_sdk_versions/0`, compiling the
  module prints one warning that names the module, both versions and the
  command that copies the matching source:

      mix moja_ui.update <name>

  `<name>` is the component's registry name, which the module sets with
  `@moja_ui_name "select"` (without it, the name is taken from the module).
  There is no warning when the installed package has no UI SDK manifest, as
  while the registry itself is developed.

  The `manifest:` option points the check at another manifest file. It exists
  for the tests of the core; components never pass it.
  """

  @doc false
  defmacro __using__(opts) do
    {sdk, opts} = Keyword.pop(opts, :sdk)
    {manifest, opts} = Keyword.pop(opts, :manifest)

    sdk = expand_literal(sdk, __CALLER__)
    manifest = expand_literal(manifest, __CALLER__)

    unless is_nil(sdk) or is_binary(sdk) do
      raise ArgumentError,
            "use MojaUI.Component expects sdk: to be a version string, got: #{inspect(sdk)}"
    end

    unless is_nil(manifest) or is_binary(manifest) do
      raise ArgumentError,
            "use MojaUI.Component expects manifest: to be a path, got: #{inspect(manifest)}"
    end

    quote do
      use Phoenix.Component, unquote(opts)
      import MojaUI.CN
      alias Phoenix.LiveView.JS
      require MojaUI

      Module.register_attribute(__MODULE__, :moja_ui_name, persist: false)
      Module.register_attribute(__MODULE__, :moja_ui_sdk, persist: false)
      Module.register_attribute(__MODULE__, :moja_ui_manifest, persist: false)
      @moja_ui_sdk unquote(sdk)
      @moja_ui_manifest unquote(manifest)
      @before_compile MojaUI.Component
    end
  end

  @doc false
  defmacro __before_compile__(env) do
    sdk = Module.get_attribute(env.module, :moja_ui_sdk)
    manifest_path = Module.get_attribute(env.module, :moja_ui_manifest)
    name = Module.get_attribute(env.module, :moja_ui_name)

    if sdk do
      manifest =
        if manifest_path,
          do: MojaUI.Manifest.read(manifest_path),
          else: %{sdk_version: MojaUI.sdk_version(), compatible: MojaUI.compatible_sdk_versions()}

      if message = sdk_warning(env.module, name, sdk, manifest) do
        IO.warn(message, env)
      end
    end

    :ok
  end

  @doc false
  # Returns the warning text, or nil when the stamp is fine or there is no
  # manifest to check against.
  @spec sdk_warning(module(), String.t() | nil, String.t(), map()) :: String.t() | nil
  def sdk_warning(_module, _name, _sdk, %{sdk_version: nil}), do: nil

  def sdk_warning(module, name, sdk, %{sdk_version: current, compatible: compatible}) do
    if sdk == current or sdk in compatible do
      nil
    else
      name = name || default_name(module)

      "#{inspect(module)} was copied for UI SDK #{sdk}, but the installed moja_ui " <>
        "carries UI SDK #{current} (compatible: #{Enum.join(compatible, ", ")}). " <>
        "Run `mix moja_ui.update #{name}` to copy the matching source."
    end
  end

  defp default_name(module) do
    module |> Module.split() |> List.last() |> Macro.underscore()
  end

  defp expand_literal(nil, _env), do: nil
  defp expand_literal(value, _env) when is_binary(value), do: value

  defp expand_literal(ast, env) do
    case Macro.expand(ast, env) do
      value when is_binary(value) -> value
      other -> other
    end
  end
end
