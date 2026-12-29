defmodule MojaUI.LintTest do
  use ExUnit.Case, async: true

  alias MojaUI.Lint

  @fixtures Path.expand("../fixtures/lint", __DIR__)

  defp fixtures(rule, name) do
    Path.wildcard(Path.join([@fixtures, rule, "**", name]))
  end

  defp messages do
    receive do
      {:mix_shell, :info, [msg]} -> [msg | messages()]
    after
      0 -> []
    end
  end

  defp ids(path), do: path |> Lint.lint_file() |> Enum.map(& &1.id) |> Enum.uniq()

  describe "one failing and one passing fixture per rule" do
    for rule <- Lint.rule_ids() do
      test "#{rule}: every failing fixture is flagged with this rule only" do
        rule = unquote(rule)
        files = fixtures(rule, "fail.ex")
        assert files != [], "no failing fixture for #{rule}"

        for file <- files do
          assert ids(file) == [rule], "#{file} should give only [#{rule}]"
        end
      end

      test "#{rule}: every passing fixture is clean" do
        rule = unquote(rule)
        files = fixtures(rule, "pass.ex")
        assert files != [], "no passing fixture for #{rule}"

        for file <- files do
          assert Lint.lint_file(file) == [], "#{file} should be clean"
        end
      end
    end
  end

  describe "hits" do
    test "carry the path, the line and the rule id" do
      file = Path.join(@fixtures, "palette/fail.ex")
      [hit] = Lint.lint_file(file)

      assert hit.id == "palette"
      assert hit.line == 6
      assert Path.basename(hit.path) == "fail.ex"
      assert Lint.format_hit(hit) =~ ~r{fail\.ex:6: \[palette\] }
    end

    test "bare-text reports the line of the text, not the line of the template" do
      [hit] = Lint.lint_file(Path.join(@fixtures, "bare-text/fail.ex"))
      assert hit.line == 7
    end

    test "the examples fixture and the host fixture both trip ui-tag-outside-components" do
      for file <- fixtures("ui-tag-outside-components", "fail.ex") do
        assert [%{id: "ui-tag-outside-components", line: 7}] = Lint.lint_file(file)
      end
    end

    test "a file of parts that sit inside another component's wrapper may say so" do
      source = ~S'''
      defmodule X do
        use Phoenix.Component
        @moja_ui_parts_of "dropdown_menu"

        def part(assigns) do
          ~H"""
          <ui-menu-sub></ui-menu-sub>
          """
        end
      end
      '''

      assert Lint.lint_source(source, "priv/registry/components/x.ex") == []

      refute Lint.lint_source(
               String.replace(source, "@moja_ui_parts_of", "@other"),
               "priv/registry/components/x.ex"
             ) == []
    end

    test "a second hit on one line with the same rule is reported once" do
      file = Path.join(@fixtures, "radius-arbitrary/fail.ex")
      assert [%{id: "radius-arbitrary"}] = Lint.lint_file(file)
    end
  end

  describe "lint_source/2" do
    test "every rule can fire from plain source text" do
      source = ~S'''
      defmodule X do
        use Phoenix.Component

        def box(assigns) do
          ~H"""
          <ui-select phx-hook="Tabs" class="bg-red-500 rounded rounded-[2px] rounded-full px-2 ring-ring/50 outline-none ring-1 #fff">
            Hello
            <.link navigate={~p"/x"} />
          </ui-select>
          """
        end
      end
      '''

      found = source |> Lint.lint_source("lib/x.ex") |> Enum.map(& &1.id) |> Enum.sort()

      assert found ==
               Enum.sort(
                 ~w(palette hex radius-arbitrary radius-bare radius-pill ring-opacity focus-pair
                            ui-tag-outside-sdk-root ui-tag-outside-components verified-route
                            hook-name bare-text)
               )
    end

    test "a dgettext string is prose, not a class string" do
      source = ~S'''
      defmodule X do
        use Gettext, backend: MojaUI.Host.Gettext

        def label, do: dgettext("moja_ui", "A rounded corner")
        def plural(n), do: dngettext("moja_ui", "1 rounded item", "%{count} rounded items", n)
      end
      '''

      assert Lint.lint_source(source, "lib/x.ex") == []
    end

    test "a class string in a module attribute is checked" do
      source = ~S'''
      defmodule X do
        @base "rounded border"
      end
      '''

      assert [%{id: "radius-bare", line: 2}] = Lint.lint_source(source, "lib/x.ex")
    end

    test "a heex file is a template from its first line" do
      source = "<div class=\"bg-red-500\">Hello</div>\n"
      found = source |> Lint.lint_source("lib/x.html.heex") |> Enum.map(& &1.id) |> Enum.sort()
      assert found == ["bare-text", "palette"]
    end

    test "an inline ~H string is read as a template" do
      source = ~S'''
      defmodule X do
        def a(assigns), do: ~H"<p>Hello</p>"
      end
      '''

      assert [%{id: "bare-text", line: 2}] = Lint.lint_source(source, "lib/x.ex")
    end
  end

  describe "files/1 and lint_paths/1" do
    test "walks a directory and reads only .ex and .heex files" do
      {:ok, found} = Lint.files([Path.join(@fixtures, "palette")])
      assert Enum.map(found, &Path.basename/1) == ["fail.ex", "pass.ex"]
    end

    test "reports a path that does not exist" do
      assert {:error, "no/such/dir"} = Lint.lint_paths(["no/such/dir"])
    end

    test "returns the hits of every file" do
      {:ok, hits} = Lint.lint_paths([Path.join(@fixtures, "palette")])
      assert [%{id: "palette"}] = hits
    end
  end

  describe "mix moja_ui.lint" do
    setup do
      Mix.shell(Mix.Shell.Process)
      on_exit(fn -> Mix.shell(Mix.Shell.IO) end)
    end

    test "exits 1 and prints path:line: [id] message for a failing file" do
      file = Path.join(@fixtures, "palette/fail.ex")

      assert catch_exit(Mix.Tasks.MojaUi.Lint.run([file])) == {:shutdown, 1}
      [line, summary] = messages()

      assert line =~ ~r{fail\.ex:6: \[palette\] }
      assert summary =~ "1 problem(s)"
    end

    test "exits normally on a clean file" do
      file = Path.join(@fixtures, "palette/pass.ex")

      Mix.Tasks.MojaUi.Lint.run([file])
      assert [summary] = messages()
      assert summary =~ "no problems in 1 file(s)"
    end

    test "prints JSON with --format json" do
      file = Path.join(@fixtures, "palette/fail.ex")

      assert catch_exit(Mix.Tasks.MojaUi.Lint.run([file, "--format", "json"])) == {:shutdown, 1}
      assert [json] = messages()

      assert [%{"id" => "palette", "line" => 6, "path" => path, "message" => _}] =
               JSON.decode!(json)

      assert path =~ "fail.ex"
    end

    test "prints an empty JSON array when clean" do
      file = Path.join(@fixtures, "palette/pass.ex")

      Mix.Tasks.MojaUi.Lint.run([file, "--format", "json"])
      assert ["[]"] = messages()
    end

    test "raises for a path that does not exist" do
      assert_raise Mix.Error, ~r/no such file or directory: no\/such\/dir/, fn ->
        Mix.Tasks.MojaUi.Lint.run(["no/such/dir"])
      end
    end

    test "raises for an unknown format" do
      assert_raise Mix.Error, ~r/--format must be text or json/, fn ->
        Mix.Tasks.MojaUi.Lint.run(["--format", "xml"])
      end
    end

    # It reads every file, so it grows with the library.
    @tag timeout: 180_000
    test "--registry lints the registry of this repository and finds nothing" do
      Mix.Tasks.MojaUi.Lint.run(["--registry"])
      assert [summary] = messages()
      assert summary =~ "no problems"
    end
  end
end
