defmodule MojaUI.Installer.NoGettext do
  @moduledoc """
  Builds `<path>/no_gettext.ex`, the `<Namespace>.NoGettext` module that stands
  in for Gettext in an app without it (`mix moja_ui.init --no-gettext`).

  Components call `dgettext("moja_ui", …)` and `dngettext("moja_ui", …)`. With
  `"gettext": false` in `moja_ui.json`, `mix moja_ui.add` rewrites
  `use Gettext, backend: MojaUI.Host.Gettext` in each copy to
  `import <Namespace>.NoGettext`, whose macros `dgettext/2,3` and
  `dngettext/4,5` return the English text with its `%{…}` bindings filled in.

  The module is rendered from `priv/templates/init/no_gettext.ex.eex`.
  """

  @template "priv/templates/init/no_gettext.ex.eex"

  @doc "The module name for a components namespace: `<Namespace>.NoGettext`."
  @spec module(String.t()) :: String.t()
  def module(namespace), do: namespace <> ".NoGettext"

  @doc "The relative path of the module for a component path."
  @spec file(Path.t()) :: Path.t()
  def file(path), do: Path.join(path, "no_gettext.ex")

  @doc """
  The module's source for a components namespace.

  The template's only assign is `@module`. It is filled in with a plain
  replacement rather than `EEx`, so the core package needs no `:eex`
  application at runtime.
  """
  @spec render(String.t()) :: String.t()
  def render(namespace) do
    template() |> File.read!() |> String.replace("<%= @module %>", module(namespace))
  end

  defp template do
    case :code.priv_dir(:moja_ui) do
      {:error, _} -> Path.expand("../../../" <> @template, __DIR__)
      priv -> Path.join(to_string(priv), "templates/init/no_gettext.ex.eex")
    end
  end
end
