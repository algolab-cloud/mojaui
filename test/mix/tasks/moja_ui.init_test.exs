Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.InitTest do
  # Not async: the task prints through Mix.shell/0 and changes directory.
  use ExUnit.Case, async: false

  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias Mix.Tasks.MojaUi.{Add, Init}
  alias MojaUI.HostFixture
  alias MojaUI.Installer.Init, as: Patch

  @ui "lib/my_app_web/components/ui"
  @no_gettext_host Path.expand("../../fixtures/host_app_no_gettext", __DIR__)
  @theme Path.expand("../../../priv/registry/theme/moja_ui.css", __DIR__)

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    fixture = HostFixture.setup!()

    # The shared host fixture has no application module and no CoreComponents;
    # take both from the no-Gettext fixture, which is shaped like `mix phx.new`.
    for rel <- [
          "lib/my_app/application.ex",
          "lib/my_app_web/components/core_components.ex"
        ] do
      File.mkdir_p!(Path.dirname(Path.join(fixture.root, rel)))
      File.cp!(Path.join(@no_gettext_host, rel), Path.join(fixture.root, rel))
    end

    on_exit(fn ->
      Mix.shell(shell)
      HostFixture.cleanup!(fixture)
    end)

    fixture
  end

  defp init!(%{root: root, registry: registry}, args),
    do: HostFixture.run!(root, Init, ["--registry", registry | args])

  defp init(%{root: root, registry: registry}, args),
    do: HostFixture.run(root, Init, ["--registry", registry | args])

  defp add!(%{root: root, registry: registry}, args),
    do: HostFixture.run!(root, Add, ["--registry", registry | args])

  defp read!(%{root: root}, rel), do: HostFixture.read!(root, rel)

  defp exists?(%{root: root}, rel), do: File.exists?(Path.join(root, rel))

  defp manifest!(fixture), do: fixture |> read!("moja_ui.json") |> JSON.decode!()

  defp catch_exit_of(fun) do
    fun.()
  catch
    :exit, reason -> {:exit, reason}
  end

  defp count(haystack, needle), do: length(String.split(haystack, needle)) - 1

  # Replaces the host with the no-Gettext fixture.
  defp no_gettext_host!(%{root: root} = fixture) do
    File.rm_rf!(root)
    File.cp_r!(@no_gettext_host, root)
    fixture
  end

  describe "in the web app of an umbrella" do
    # `apps/my_app_web` is an app called `my_app_web`; its module is `MyAppWeb`.
    setup %{root: root} do
      mix_exs = Path.join(root, "mix.exs")
      source = File.read!(mix_exs)
      assert source =~ "app: :my_app,"
      File.write!(mix_exs, String.replace(source, "app: :my_app,", "app: :my_app_web,"))
    end

    test "uses the app's own folder and module", fixture do
      output = Enum.join(init!(fixture, ["--yes"]), "\n")

      assert %{"namespace" => "MyAppWeb.Components.UI", "path" => @ui} = manifest!(fixture)
      assert exists?(fixture, "#{@ui}/icon.ex")
      refute exists?(fixture, "lib/my_app_web_web")
      assert output =~ "In lib/my_app_web.ex, add this line"
      assert output =~ "import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1]"
    end

    test "the lint reads the folder the components are in", fixture do
      init!(fixture, ["--yes"])
      File.write!(Path.join(fixture.root, "#{@ui}/bad.ex"), ~S|"bg-zinc-900"|)

      assert {:exit, _} =
               catch_exit_of(fn ->
                 HostFixture.run!(fixture.root, Mix.Tasks.MojaUi.Lint, [])
               end)

      assert_received {:mix_shell, :info,
                       ["lib/my_app_web/components/ui/bad.ex:1: [palette]" <> _]}
    end
  end

  describe "a path dependency" do
    setup %{root: root} do
      mix_exs = Path.join(root, "mix.exs")
      source = File.read!(mix_exs)
      assert source =~ ~s(path: "../mojaui")
      File.write!(mix_exs, String.replace(source, ~s(path: "../mojaui"), ~s(path: "../moja_ui")))
    end

    test "is linked into deps, where esbuild looks, also when its folder is moja_ui", fixture do
      output = Enum.join(init!(fixture, ["--yes"]), "\n")
      assert output =~ ~r{ln -s \S+/moja_ui deps/moja_ui}

      File.mkdir_p!(Path.join(fixture.root, "deps/moja_ui"))
      refute Enum.join(init!(fixture, ["--yes"]), "\n") =~ "ln -s"
    end
  end

  describe "on the fixture host" do
    test "creates every file and installs icon", fixture do
      output = init!(fixture, ["--yes"])

      manifest = manifest!(fixture)
      assert manifest["namespace"] == "MyAppWeb.Components.UI"
      assert manifest["path"] == @ui
      assert manifest["gettext"] == "MyAppWeb.Gettext"
      assert Map.keys(manifest["components"]) == ["icon"]

      assert read!(fixture, "assets/css/moja_ui.css") == File.read!(@theme)
      assert read!(fixture, "assets/js/moja_ui.js") =~ "Managed by mix moja_ui.add"
      refute read!(fixture, "assets/js/moja_ui.js") =~ "import "

      ui = read!(fixture, "#{@ui}/ui.ex")
      assert ui =~ "defmodule MyAppWeb.Components.UI do"
      assert ui =~ ~r/^\s+import MyAppWeb\.Components\.UI\.Icon$/m

      icon = read!(fixture, "#{@ui}/icon.ex")
      assert icon =~ "defmodule MyAppWeb.Components.UI.Icon do"

      application = read!(fixture, "lib/my_app/application.ex")
      assert application =~ ~r/children = \[\n.*\n\s+TwMerge\.Cache,\n\s+MyAppWeb\.Telemetry,/

      refute exists?(fixture, "#{@ui}/no_gettext.ex")

      assert "* creating assets/css/moja_ui.css" in output
      assert "* updating lib/my_app/application.ex" in output
      assert Enum.any?(output, &(&1 =~ "use MyAppWeb.Components.UI"))
      assert Enum.any?(output, &(&1 =~ "Chrome 114, Safari 17, Firefox 125"))
    end

    test "adds the app.css and app.js lines once, after two runs", fixture do
      init!(fixture, ["--yes"])
      snapshot = HostFixture.snapshot(fixture.root)
      output = init!(fixture, ["--yes"])

      css = read!(fixture, "assets/css/app.css")
      js = read!(fixture, "assets/js/app.js")

      assert count(css, ~s(@import "./moja_ui.css";)) == 1
      assert count(js, ~s(import "./moja_ui")) == 1
      assert count(read!(fixture, "lib/my_app/application.ex"), "TwMerge.Cache") == 1

      assert css =~ ~s(@import "tailwindcss" source\(none\);\n@import "./moja_ui.css";\n)

      assert js =~
               ~s(import {LiveSocket} from "phoenix_live_view"\nimport "./moja_ui"\n\nlet csrfToken)

      # The second run changes nothing at all.
      assert HostFixture.snapshot(fixture.root) == snapshot
      refute Enum.any?(output, &(&1 =~ ~r/^\* (creating|updating)/))
      assert "* kept icon (already installed)" in output
    end

    test "names the CoreComponents collisions and prints the except: line", fixture do
      output = Enum.join(init!(fixture, ["--yes"]), "\n")

      assert output =~
               "lib/my_app_web/components/core_components.ex defines button, icon, input, as MojaUI does."

      assert output =~ "import MyAppWeb.CoreComponents\n"

      assert output =~
               "import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1]"

      refute output =~ "header: 1"
      refute output =~ "flash: 1"
    end

    test "stops printing the html_helpers lines once they are in the web module", fixture do
      init!(fixture, ["--yes"])

      web = read!(fixture, "lib/my_app_web.ex")

      web =
        String.replace(
          web,
          "import MyAppWeb.CoreComponents\n",
          "import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1]\n" <>
            "      use MyAppWeb.Components.UI\n"
        )

      File.write!(Path.join(fixture.root, "lib/my_app_web.ex"), web)

      output = Enum.join(init!(fixture, ["--yes"]), "\n")
      refute output =~ "Next steps"
      assert output =~ "Browser floor"
    end

    test "--dry-run writes nothing", fixture do
      snapshot = HostFixture.snapshot(fixture.root)
      output = init!(fixture, ["--dry-run"])

      assert HostFixture.snapshot(fixture.root) == snapshot
      assert "Dry run: nothing is written." in output
      assert "* would create moja_ui.json" in output
      assert "* would update assets/css/app.css" in output
      assert "* would install icon (mix moja_ui.add icon)" in output
    end

    test "keeps a moja_ui.css the host has edited", fixture do
      init!(fixture, ["--yes"])
      path = Path.join(fixture.root, "assets/css/moja_ui.css")
      File.write!(path, ":root { --radius: 0; }\n")

      output = init!(fixture, ["--yes"])

      assert File.read!(path) == ":root { --radius: 0; }\n"
      assert "* kept assets/css/moja_ui.css (it exists)" in output
    end

    test "writes nothing when the developer says no", fixture do
      snapshot = HostFixture.snapshot(fixture.root)
      send(self(), {:mix_shell_input, :yes?, false})

      assert {:raised, message, _output} = init(fixture, [])
      assert message =~ "cancelled, nothing was written"
      assert HostFixture.snapshot(fixture.root) == snapshot
    end

    test "prints the line to add when a file has no safe place for it", fixture do
      File.write!(Path.join(fixture.root, "assets/js/app.js"), "console.log(1)\n")

      File.write!(
        Path.join(fixture.root, "lib/my_app/application.ex"),
        "defmodule MyApp.Application do\n  def start(_, _), do: Supervisor.start_link([], [])\nend\n"
      )

      output = Enum.join(init!(fixture, ["--yes"]), "\n")

      assert read!(fixture, "assets/js/app.js") == "console.log(1)\n"
      refute read!(fixture, "lib/my_app/application.ex") =~ "TwMerge"
      assert output =~ ~s(Add this line to assets/js/app.js:\n\n        import "./moja_ui")
      assert output =~ "Add TwMerge.Cache to the children list in lib/my_app/application.ex"
    end
  end

  describe "--no-gettext" do
    setup :no_gettext_host!

    test "writes the shim, and a component added afterwards compiles and renders English",
         fixture do
      # A unique namespace, so the modules this test compiles do not clash with
      # other runs in the same VM.
      namespace = "NoGettextHost#{System.unique_integer([:positive])}.UI"

      output = init!(fixture, ["--no-gettext", "--yes", "--namespace", namespace])

      assert manifest!(fixture)["gettext"] == false
      shim = read!(fixture, "#{@ui}/no_gettext.ex")
      assert shim =~ "defmodule #{namespace}.NoGettext do"
      refute shim =~ "<%="
      refute Enum.any?(output, &(&1 =~ "No Gettext backend found"))

      add!(fixture, ["select", "--yes"])

      select = read!(fixture, "#{@ui}/select.ex")
      icon = read!(fixture, "#{@ui}/icon.ex")
      assert select =~ "import #{namespace}.NoGettext"
      refute select =~ "Gettext, backend"
      refute exists?(fixture, "priv/gettext/en/LC_MESSAGES/moja_ui.po")

      # The fixture has no deps fetched, so `mix compile` cannot run in it.
      # Compile the copies in this VM instead (Phoenix.Component is loaded here).
      for source <- [shim, icon, select], do: Code.compile_string(source)

      select_module = Module.concat([namespace, "Select"])

      html = render_component(&select_module.select/1, id: "s", count: 2)
      assert html =~ "Select an option"
      assert html =~ ~s(<span class="chevron-down")

      shim_module = Module.concat([namespace, "NoGettext"])

      assert shim_module.lngettext("moja_ui", "%{count} item", "%{count} items", 1, []) ==
               "1 item"

      assert shim_module.lngettext("moja_ui", "%{count} item", "%{count} items", 3, []) ==
               "3 items"

      assert shim_module.lgettext("moja_ui", "Hello %{name}", name: "Asha") == "Hello Asha"
      assert shim_module.lgettext("moja_ui", "Hello %{name}", %{}) == "Hello %{name}"
    end

    test "field errors show in English, interpolated, on a host without Gettext", fixture do
      namespace = "NoGettextField#{System.unique_integer([:positive])}.UI"
      init!(fixture, ["--no-gettext", "--yes", "--namespace", namespace])

      # field and label come from the library's own registry.
      registry = Path.expand("../../../priv/registry", __DIR__)
      HostFixture.run!(fixture.root, Add, ["--registry", registry, "field", "--yes"])

      shim = read!(fixture, "#{@ui}/no_gettext.ex")
      label = read!(fixture, "#{@ui}/label.ex")
      field = read!(fixture, "#{@ui}/field.ex")
      refute field =~ "Gettext, backend"
      for source <- [shim, label, field], do: Code.compile_string(source)

      field_module = Module.concat([namespace, "Field"])

      # cn/1 reads TwMerge's cache table, which a host starts in its tree.
      case GenServer.start(TwMerge.Cache, [], name: :moja_ui_test_tw_merge_cache) do
        {:ok, _pid} -> :ok
        {:error, {:already_started, pid}} -> :sys.get_state(pid)
      end

      html =
        render_component(&field_module.field/1,
          id: "pw",
          label: "Password",
          errors: [
            {"should be at least %{count} character(s)", [count: 12, validation: :length]},
            {"must match %{other}", [other: "the email"]},
            {"keeps %{unknown}", []}
          ],
          inner_block: [%{__slot__: :inner_block, inner_block: fn _, _ -> "" end}]
        )

      assert html =~ "should be at least 12 character(s)"
      assert html =~ "must match the email"
      assert html =~ "keeps %{unknown}"
      assert html =~ ~s(id="pw-label")
    end

    test "a host with no Gettext backend gets the shim without the flag", fixture do
      output = Enum.join(init!(fixture, ["--yes"]), "\n")

      assert manifest!(fixture)["gettext"] == false
      assert exists?(fixture, "#{@ui}/no_gettext.ex")
      assert output =~ "No Gettext backend found"
      assert read!(fixture, "#{@ui}/icon.ex") =~ "defmodule MyAppWeb.Components.UI.Icon do"
    end

    test "running it twice changes nothing", fixture do
      init!(fixture, ["--no-gettext", "--yes"])
      snapshot = HostFixture.snapshot(fixture.root)
      init!(fixture, ["--no-gettext", "--yes"])

      assert HostFixture.snapshot(fixture.root) == snapshot
    end
  end

  test "refuses --no-gettext when components are installed with a backend", fixture do
    init!(fixture, ["--yes"])

    assert {:raised, message, _} = init(fixture, ["--no-gettext", "--yes"])
    assert message =~ ~s("gettext": "MyAppWeb.Gettext")
  end

  describe "MojaUI.Installer.Init" do
    test "patch_js anchors on the last single-line import, not inside a multi-line one" do
      js = ~s|import "a"\nimport {\n  b\n} from "b"\nimport c from "c"\n\nrun()\n|

      assert {:ok, patched} = Patch.patch_js(js)

      assert patched ==
               ~s|import "a"\nimport {\n  b\n} from "b"\nimport c from "c"\nimport "./moja_ui"\n\nrun()\n|

      assert Patch.patch_js(patched) == {:ok, patched}
    end

    test "patch_css comments out the app's own dark variant, once" do
      # The shape of `mix phx.new` 1.8's app.css.
      css =
        ~s|@import "tailwindcss" source(none);\n@source "../js";\n\n| <>
          ~s|@custom-variant phx-click-loading (.phx-click-loading&, .phx-click-loading &);\n| <>
          ~s|@custom-variant dark (&:where([data-theme=dark], [data-theme=dark] *));\n\n| <>
          ~s|[data-phx-session] { display: contents }\n|

      assert {:ok, patched} = Patch.patch_css(css)

      assert patched =~
               ~s|@import "tailwindcss" source(none);\n@import "./moja_ui.css";\n|

      assert patched =~
               ~s|\n/* @custom-variant dark (&:where([data-theme=dark], [data-theme=dark] *)); | <>
                 ~s|(replaced by MojaUI's dark variant in moja_ui.css, which also matches .dark) */\n|

      refute patched =~ ~r/^@custom-variant dark/m
      assert patched =~ ~r/^@custom-variant phx-click-loading/m
      assert Patch.patch_css(patched) == {:ok, patched}

      # An app that already imports moja_ui.css still gets the variant fixed.
      already =
        String.replace(css, ~s|source(none);\n|, ~s|source(none);\n@import "./moja_ui.css";\n|)

      assert Patch.patch_css(already) == {:ok, patched}
    end

    test "patch_css needs the tailwindcss import" do
      assert Patch.patch_css("body {}\n") == {:manual, ~s(@import "./moja_ui.css";)}
    end

    test "collisions include registry names, with dashes as underscores" do
      source =
        "def kbd(assigns), do: nil\ndef date_picker(assigns), do: nil\ndef header(a), do: a\n"

      assert Patch.collisions(source, ["kbd"]) == ["date_picker", "kbd"]
    end

    test "path_dep reads a path dependency" do
      assert Patch.path_dep(~s({:moja_ui, path: "../mojaui"})) == "../mojaui"
      assert Patch.path_dep(~s({:moja_ui, "~> 0.1"})) == nil
    end

    test "deps_path reads an umbrella app's deps folder" do
      assert Patch.deps_path(~s(      deps_path: "../../deps",\n)) == "../../deps"
      assert Patch.deps_path(~s(      app: :my_app,\n)) == "deps"
    end
  end
end
