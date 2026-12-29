defmodule MojaUI.Examples.DocsFixture.Described do
  @moduledoc false
  use MojaUIDocs.Example

  def title, do: "Described"
  def description, do: "One sentence."
  def full?, do: true

  @impl true
  def render(assigns), do: ~H""
end

defmodule MojaUI.Examples.DocsFixture.Plain do
  @moduledoc false
  use MojaUIDocs.Example

  def title, do: "Plain"

  @impl true
  def render(assigns), do: ~H""
end

defmodule MojaUIDocs.ExamplesTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]

  @registry Path.expand("../../../priv/registry/registry.json", __DIR__)

  test "a component name has a readable title" do
    alias MojaUIDocs.Registry
    assert Registry.title("alert_dialog") == "Alert Dialog"
    assert Registry.title("input_otp") == "Input OTP"
    assert Registry.title("button-group") == "Button Group"
    assert Registry.title("button") == "Button"
  end

  test "description/0 and full?/0 are optional" do
    alias MojaUI.Examples.DocsFixture
    assert MojaUIDocs.Example.description(DocsFixture.Described) == "One sentence."
    assert MojaUIDocs.Example.full?(DocsFixture.Described)
    assert MojaUIDocs.Example.description(DocsFixture.Plain) == nil
    refute MojaUIDocs.Example.full?(DocsFixture.Plain)
  end

  test "code that the site colours is copied without the site's highlighter, and says so" do
    alias MojaUIDocs.Examples

    for {component, name} <- [
          {"stack_trace", "demo"},
          {"file_tree", "demo"},
          {"confirmation", "details"},
          {"tool", "input_output"}
        ] do
      example = Enum.find(Examples.for_component(component), &(&1.name == name))
      assert render_example(example.module) =~ ~s(class="hl-)
      code = Examples.host_source(component, example.source)
      assert code =~ "# The colours in the preview come from this site's own highlighter."
      refute code =~ "highlight={"
    end
  end

  defp render_example(module), do: render_component(module, id: "x")

  # It goes through all of them, so it grows with the library.
  @tag timeout: 180_000
  test "every example reads as a module of the host, and still parses" do
    alias MojaUIDocs.{Examples, Highlight, Registry}

    for %{"name" => component} <- Registry.components(),
        %{name: name, source: source} <- Examples.for_component(component) do
      code = Examples.host_source(component, source)
      where = "#{component}/#{name}"
      assert {:ok, _} = Code.string_to_quoted(code), where
      assert code =~ ~r/^defmodule MyAppWeb\.\w+ do\n  use MyAppWeb, :live_component\n/m, where
      refute code =~ ~r/MojaUI\.(Examples|Components)|MojaUIDocs|"examples"/, where
      refute code =~ ~r/def (title|description|full\?|tick\?)\b/, where

      # The colours change nothing that is read or copied.
      lines = Highlight.lines(code, "elixir")
      text = Enum.map_join(lines, "\n", fn line -> Enum.map_join(line, &elem(&1, 1)) end)
      assert text == code, where
    end
  end

  test "an example that shows @tick starts it itself" do
    source = MojaUIDocs.Examples.source("textarea", "with_field") || ""
    refute MojaUIDocs.Examples.host_source("textarea", source) =~ ":tick, 0"

    source = """
    defmodule MojaUI.Examples.Clock.Basic do
      use MojaUIDocs.Example

      def title, do: dgettext("examples", "Basic")
      def tick?, do: true

      @impl true
      def render(assigns), do: ~H"{@tick}"
    end
    """

    assert MojaUIDocs.Examples.host_source("clock", source) == """
           defmodule MyAppWeb.ClockBasic do
             use MyAppWeb, :live_component

             @impl true
             def mount(socket), do: {:ok, assign(socket, :tick, 0)}

             @impl true
             def render(assigns), do: ~H"{@tick}"
           end
           """
  end

  # The docs page hands its examples a path and a query. Whoever copies one has neither.
  # It goes through all of them, so it grows with the library.
  @tag timeout: 180_000
  test "every example renders without what only this site gives it" do
    broken =
      for %{"name" => name} <-
            @registry |> File.read!() |> JSON.decode!() |> Map.fetch!("components"),
          %{name: example, module: module} <- MojaUIDocs.Examples.for_component(name),
          reason = crash(module),
          do: {name, example, reason}

    assert broken == []
  end

  defp crash(module) do
    render_component(module, id: "x")
    nil
  rescue
    error -> Exception.message(error) |> String.slice(0, 80)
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
