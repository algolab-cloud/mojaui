defmodule FakePkg.MixProject do
  use Mix.Project

  # A stand-in for the moja_ui Hex package (proof M0-02): it ships prebuilt
  # JavaScript in priv/static/fake_pkg/ and a package.json whose `exports` map
  # names each widget entry. It has no Elixir code.
  def project do
    [
      app: :fake_pkg,
      version: "0.1.0",
      elixir: "~> 1.18",
      deps: [],
      description: "Proof M0-02: JavaScript shipped inside a Hex package.",
      package: [
        licenses: ["MIT"],
        links: %{},
        files: ~w(priv/static/fake_pkg mix.exs package.json)
      ]
    ]
  end

  def application, do: []
end
