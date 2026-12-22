defmodule MojaUIDocs.ExamplesTest do
  use ExUnit.Case, async: true

  @registry Path.expand("../../../priv/registry/registry.json", __DIR__)

  # The browser tests open what the registry lists, and the docs show the
  # files, so a name in only one of them is an example nobody checks.
  test "the registry lists every example file, and no other" do
    for %{"name" => name, "examples" => listed} <-
          @registry |> File.read!() |> JSON.decode!() |> Map.fetch!("components") do
      files = for %{name: example} <- MojaUIDocs.Examples.for_component(name), do: example
      assert {name, Enum.sort(listed)} == {name, Enum.sort(files)}
    end
  end
end
