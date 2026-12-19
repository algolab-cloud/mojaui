defmodule MojaUI.MixProject do
  use Mix.Project

  @version "0.1.0-alpha.1"
  @source_url "https://github.com/algolab-cloud/mojaui"

  def project do
    [
      app: :moja_ui,
      version: @version,
      elixir: "~> 1.18",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      package: package(),
      description: "shadcn/ui-style components for Phoenix LiveView, copied into your app.",
      source_url: @source_url,
      docs: [main: "readme", extras: ["README.md", "CHANGELOG.md"]]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  def cli do
    [preferred_envs: [check: :test]]
  end

  # `dev_lib` holds development-only Mix tasks. It is never shipped.
  defp elixirc_paths(:prod), do: ["lib"]
  defp elixirc_paths(_), do: ["lib", "dev_lib"]

  defp deps do
    [
      {:phoenix_live_view, "~> 1.1"},
      {:tw_merge, "~> 0.1.1"},
      {:gettext, "~> 0.26 or ~> 1.0", optional: true},
      {:igniter, "~> 0.9.0", optional: true},
      {:ex_doc, "~> 0.40", only: [:dev, :test], runtime: false},
      # Not dev/test-only: igniter (via ex_ast) needs jason in every env.
      {:jason, "~> 1.4", optional: true}
    ]
  end

  defp aliases do
    [
      check: [
        "format --check-formatted",
        "compile --warnings-as-errors",
        "test",
        "moja_ui.lint --registry",
        "moja_ui.registry.build --check"
      ]
    ]
  end

  defp package do
    [
      files:
        ~w(lib priv/registry priv/static/moja_ui priv/templates mix.exs package.json README.md LICENSE NOTICE THIRD_PARTY_NOTICES.md CHANGELOG.md),
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url}
    ]
  end
end
