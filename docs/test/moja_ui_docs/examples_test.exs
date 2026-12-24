defmodule MojaUI.Examples.DocsFixture.Described do
  @moduledoc false
  use MojaUIDocs.Example

  def title, do: "Described"
  def description, do: "One sentence."
  def full?, do: true

  @impl true
  def render(assigns), do: ~H""
end

defmodule MojaUIDocs.ExamplesTest do
  use ExUnit.Case, async: true

  @registry Path.expand("../../../priv/registry/registry.json", __DIR__)

  test "a component name has a readable title" do
    alias MojaUIDocs.Registry
    assert Registry.title("alert_dialog") == "Alert Dialog"
    assert Registry.title("input_otp") == "Input OTP"
    assert Registry.title("button-group") == "Button Group"
    assert Registry.title("button") == "Button"
  end

  test "description/0 and full?/0 are optional" do
    alias MojaUI.Examples.{DocsFixture, Icon}
    assert MojaUIDocs.Example.description(DocsFixture.Described) == "One sentence."
    assert MojaUIDocs.Example.full?(DocsFixture.Described)
    assert MojaUIDocs.Example.description(Icon.Basic) == nil
    refute MojaUIDocs.Example.full?(Icon.Basic)
  end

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
