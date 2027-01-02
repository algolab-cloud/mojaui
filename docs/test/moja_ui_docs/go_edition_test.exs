defmodule MojaUIDocs.GoEditionTest do
  use ExUnit.Case, async: true

  alias MojaUIDocs.{ComponentPage, Examples, GoEdition, Markdown}

  test "every example has its Go code, without what only this site has" do
    for {component, _} <- Enum.uniq_by(Examples.names(), &elem(&1, 0)) do
      here = for {^component, example} <- Examples.names(), do: example
      go = GoEdition.examples(component)
      assert {component, Enum.sort(Map.keys(go))} == {component, Enum.sort(here)}

      for {example, code} <- go do
        name = "#{component}/#{example}"
        assert {name, "package main" <> _} = {name, code}
        refute {name, code =~ ~r/\btrn?\(ctx|static\("|live\("|place\(ctx\)/} == {name, true}
      end
    end
  end

  test "the reference tells the fields, and takes from LiveView what the Go code leaves out" do
    %{go: go} = ComponentPage.load("slider", "en")
    slider = Enum.find(go.parts, &(&1.name == "Slider"))
    assert slider.call == "Slider(p SliderProps)"

    fields = Map.new(slider.fields, &{&1.name, &1})
    assert fields["Size"] == %{name: "Size", type: "string", doc: "sm, default or lg."}
    assert fields["Control.Name"].doc == "The name of the field in the form."
    assert [%{name: "SliderMark", fields: [_, _]}] = go.types
  end

  test "what speaks of LiveView stays out of the Go reference" do
    max = fn doc ->
      functions = [slider: %{attrs: [%{name: :max, doc: doc}], slots: []}]
      %{parts: [slider]} = GoEdition.reference("slider", functions, "en")
      Enum.find(slider.fields, &(&1.name == "Max")).doc
    end

    assert max.("The highest number.") == "The highest number."
    assert max.("The most. With `field`, it comes from it.") == ""
    assert max.("Sent with `phx-change`.") == ""
    assert max.("`nil` for none.") == ""
  end

  test "a pattern has Go code and no reference" do
    page = ComponentPage.load("chat", "en")
    assert page.go?
    assert page.go == nil
    assert ComponentPage.load("nothing_of_that_name", "en") == nil
  end

  test "the Markdown of a page has both" do
    text = Markdown.page("/components/slider", "en")
    assert text =~ "```elixir\ndefmodule MyAppWeb.Slider"
    assert text =~ "```templ\npackage main"
    assert text =~ "go get github.com/algolab-cloud/mojaui/go@main"
    assert text =~ "## API Reference (Go)"
    assert text =~ "| `MinDistance` | `float64` |"
  end
end
