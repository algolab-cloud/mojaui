defmodule MojaUITest do
  use ExUnit.Case, async: true

  test "version/0 returns the package version from mix.exs" do
    assert MojaUI.version() == Mix.Project.config()[:version]
    assert MojaUI.version() == "0.0.0-dev"
  end
end
