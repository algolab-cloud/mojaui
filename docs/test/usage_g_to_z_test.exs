defmodule MojaUIDocs.UsageGToZTest do
  @moduledoc """
  For the components from hover_card to typography: every example renders in
  both languages with a title and a description, and every HEEx sample of the
  usage pages compiles when pasted.
  """
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  @root Path.expand("../../priv/registry", __DIR__)

  @components @root
              |> Path.join("components/*.json")
              |> Path.wildcard()
              |> Enum.map(&Path.basename(&1, ".json"))
              |> Enum.filter(&(&1 >= "hover_card"))
              |> Enum.sort()

  # Components still waiting for their examples and usage pages.
  @pending @components --
             ~w(hover_card icon input input_group input_otp item kbd label list_state marker menubar message message_scroller meter native_select navigation_menu number_input pagination panel phone_input popover progress questionnaire radio_group resizable scroll_area segmented select separator sheet sidebar skeleton slider sonner spinner stat switch table tabs textarea time_chart time_input)

  for name <- @components -- @pending do
    test "#{name}: examples render, described, in both languages" do
      json = File.read!(Path.join(@root, "components/#{unquote(name)}.json"))
      [_, list] = Regex.run(~r/"examples":\s*\[([^\]]*)\]/, json)
      listed = ~r/"([a-z0-9_]+)"/ |> Regex.scan(list) |> Enum.map(&List.last/1)

      files =
        @root
        |> Path.join("examples/#{unquote(name)}/*.ex")
        |> Path.wildcard()
        |> Enum.map(&Path.basename(&1, ".ex"))

      assert Enum.sort(listed) == Enum.sort(files)

      for example <- listed do
        module = MojaUIDocs.Examples.module_for(unquote(name), example)
        assert function_exported?(module, :description, 0), "#{example} has no description"

        for locale <- ~w(en sw) do
          assert {:ok, _view, _html} =
                   live(build_conn(), "/examples/#{unquote(name)}/#{example}?locale=#{locale}")
        end
      end
    end

    test "#{name}: the usage samples compile, in both languages" do
      for suffix <- ["usage.md", "usage.sw.md"] do
        text = File.read!(Path.join(@root, "docs/#{unquote(name)}.#{suffix}"))
        assert text =~ ~r/\A## (Usage|Matumizi)/
        samples = Regex.scan(~r/```heex\n(.*?)```/s, text)
        assert samples != []

        for [_, sample] <- samples, do: compile_sample(sample)
      end
    end
  end

  defp compile_sample(sample) do
    imports =
      @root
      |> Path.join("components/*.ex")
      |> Path.wildcard()
      |> Enum.map(&Path.basename(&1, ".ex"))
      |> Enum.map(&Module.concat(MojaUI.Components, Macro.camelize(&1)))
      |> Enum.filter(&Code.ensure_loaded?/1)
      |> Enum.filter(&used?(&1, sample))
      |> Enum.map_join("\n", &"import #{inspect(&1)}")

    name = "MojaUIDocs.UsageSample#{System.unique_integer([:positive])}"

    Code.compile_string("""
    defmodule #{name} do
      use Phoenix.Component
      #{imports}

      def sample(assigns) do
        ~H\"\"\"
        #{String.replace(sample, "\n", "\n    ")}
        \"\"\"
      end
    end
    """)
  end

  defp used?(module, sample) do
    Enum.any?(module.__info__(:functions), fn {function, _} ->
      sample =~ ~r/<\.#{function}[\s\/>]/
    end)
  end
end
