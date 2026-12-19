Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.DoctorTest do
  # Not async: the tasks print through Mix.shell/0 and change directory.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.{Add, Doctor}
  alias MojaUI.HostFixture
  alias MojaUI.Installer.Doctor, as: Checks

  @ui "lib/my_app_web/components/ui"

  @theme """
  :root {
    --radius: 0.625rem;
    --background: oklch(1 0 0);
    --primary: oklch(0.205 0 0);
  }

  .dark {
    --background: oklch(0.145 0 0);
    --primary: oklch(0.922 0 0);
  }

  @theme inline {
    --color-primary: var(--primary);
  }
  """

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    fixture = HostFixture.setup!()

    # What `init` leaves: the theme in the registry and in the host, a UI SDK
    # manifest for the core, and a stamp on the class C copy.
    File.mkdir_p!(Path.join(fixture.registry, "theme"))
    File.write!(Path.join(fixture.registry, "theme/moja_ui.css"), @theme)
    File.write!(Path.join(fixture.root, "assets/css/moja_ui.css"), @theme)

    app_js = Path.join(fixture.root, "assets/js/app.js")
    File.write!(app_js, File.read!(app_js) <> ~s(import "./moja_ui"\n))

    sdk_manifest = Path.join(fixture.base, "sdk-manifest.json")
    write_sdk_manifest!(sdk_manifest, "0.1.0-beta.26", ["0.1.0-beta.25"])

    on_exit(fn ->
      Mix.shell(shell)
      HostFixture.cleanup!(fixture)
    end)

    Map.put(fixture, :sdk_manifest, sdk_manifest)
  end

  defp write_sdk_manifest!(path, sdk, compatible),
    do: File.write!(path, JSON.encode!(%{"sdk_version" => sdk, "compatible" => compatible}))

  defp add!(%{root: root, registry: registry}, args),
    do: HostFixture.run!(root, Add, ["--registry", registry | args])

  # Installs select (and icon) and stamps the class C copy.
  defp install!(fixture, stamp \\ "0.1.0-beta.26") do
    add!(fixture, ["select", "--yes"])
    stamp!(fixture, stamp)
  end

  defp stamp!(%{root: root}, stamp) do
    path = Path.join(root, "#{@ui}/select.ex")

    File.write!(
      path,
      String.replace(File.read!(path), "use Phoenix.Component\n", """
      use MojaUI.Component, sdk: "#{stamp}"
      """)
    )
  end

  # Runs doctor and returns `{exit_reason | :ok, output}`.
  defp doctor(%{root: root, registry: registry, sdk_manifest: sdk}) do
    flush()

    result =
      File.cd!(root, fn ->
        try do
          Doctor.run(["--registry", registry, "--sdk-manifest", sdk])
          :ok
        catch
          :exit, reason -> reason
        end
      end)

    {result, collect() |> Enum.join("\n")}
  end

  defp flush do
    receive do
      {:mix_shell, _, _} -> flush()
    after
      0 -> :ok
    end
  end

  defp collect do
    receive do
      {:mix_shell, kind, [message]} when kind in [:info, :error] ->
        [IO.iodata_to_binary(message) | collect()]

      {:mix_shell, _, _} ->
        collect()
    after
      0 -> []
    end
  end

  defp count(text, needle), do: text |> String.split(needle) |> length() |> Kernel.-(1)

  test "a healthy install passes every check and prints the browser floor", fixture do
    install!(fixture)

    assert {:ok, output} = doctor(fixture)

    for section <- [
          "Copies",
          "UI SDK stamps",
          "JavaScript imports",
          "Theme tokens",
          "Translations"
        ] do
      assert output =~ "#{section}: ok"
    end

    assert output =~ "installed: icon, select"
    assert output =~ "UI SDK 0.1.0-beta.26"
    assert output =~ "Browser floor: Chrome 114, Safari 17, Firefox 125"
    assert output =~ "0 errors, 0 warnings"
  end

  test "a wrong stamp is reported once and exits 1", fixture do
    install!(fixture, "0.1.0-beta.1")

    assert {{:shutdown, 1}, output} = doctor(fixture)

    assert count(output, "error:") == 1
    assert output =~ "UI SDK stamps:"
    assert output =~ "select: copied for UI SDK 0.1.0-beta.1"
    assert output =~ "carries UI SDK 0.1.0-beta.26 (compatible: 0.1.0-beta.26, 0.1.0-beta.25)"
    assert output =~ "mix moja_ui.update select"
    assert output =~ "1 error, 0 warnings"
  end

  test "a stamp on the compatible list is accepted", fixture do
    install!(fixture, "0.1.0-beta.25")
    assert {:ok, output} = doctor(fixture)
    assert output =~ "UI SDK stamps: ok"
  end

  test "a missing stamp is a warning, and a core without a UI SDK build too", fixture do
    add!(fixture, ["select", "--yes"])
    assert {:ok, output} = doctor(fixture)
    assert output =~ "warning: select: no `use MojaUI.Component, sdk:"
    assert output =~ "0 errors, 1 warning"

    stamp!(fixture, "0.1.0-beta.26")
    File.rm!(fixture.sdk_manifest)
    assert {:ok, output} = doctor(fixture)
    assert output =~ "the installed moja_ui carries no UI SDK build"
    assert output =~ "UI SDK none"
  end

  test "a missing JS import is reported once and exits 1", fixture do
    install!(fixture)
    js = Path.join(fixture.root, "assets/js/moja_ui.js")
    File.write!(js, File.read!(js) |> String.replace(~s(import "moja_ui/select"\n), ""))

    assert {{:shutdown, 1}, output} = doctor(fixture)

    assert count(output, "error:") == 1
    assert output =~ ~s(select: assets/js/moja_ui.js has no `import "moja_ui/select"` line)
  end

  test "a missing moja_ui.js is one error; an unneeded import is a warning", fixture do
    install!(fixture)
    js = Path.join(fixture.root, "assets/js/moja_ui.js")

    File.write!(js, File.read!(js) <> ~s(import "moja_ui/dialog"\n))
    assert {:ok, output} = doctor(fixture)
    assert output =~ ~s(warning: assets/js/moja_ui.js imports "moja_ui/dialog")
    assert output =~ "0 errors, 1 warning"

    File.rm!(js)
    assert {{:shutdown, 1}, output} = doctor(fixture)
    assert count(output, "error:") == 1
    assert output =~ "assets/js/moja_ui.js is missing"
  end

  test "app.js without the moja_ui import is a warning", fixture do
    install!(fixture)
    app_js = Path.join(fixture.root, "assets/js/app.js")
    File.write!(app_js, String.replace(File.read!(app_js), ~s(import "./moja_ui"\n), ""))

    assert {:ok, output} = doctor(fixture)
    assert output =~ ~s(warning: assets/js/app.js does not `import "./moja_ui"`)
  end

  test "a renamed token is reported once and exits 1", fixture do
    install!(fixture)
    css = Path.join(fixture.root, "assets/css/moja_ui.css")
    File.write!(css, File.read!(css) |> String.replace("--primary:", "--brand:"))

    assert {{:shutdown, 1}, output} = doctor(fixture)

    assert count(output, "error:") == 1
    assert output =~ "does not define 1 token the components use: --primary."
    assert output =~ "never its name"
  end

  test "a changed token value, a comment and extra tokens are fine", fixture do
    install!(fixture)
    css = Path.join(fixture.root, "assets/css/moja_ui.css")

    File.write!(
      css,
      File.read!(css)
      |> String.replace("oklch(0.205 0 0)", "oklch(0.5 0.2 150)")
      |> Kernel.<>("/* --radius: not a declaration */\n:root { --brand-accent: red; }\n")
    )

    assert {:ok, output} = doctor(fixture)
    assert output =~ "Theme tokens: ok"
  end

  test "tokens are found in minified CSS too, and a var() is not a declaration", fixture do
    install!(fixture)
    css = Path.join(fixture.root, "assets/css/moja_ui.css")

    File.write!(
      css,
      ":root{--radius:.5rem;--background:#fff;--primary:#000}.dark{--background:#000}" <>
        "@theme inline{--color-primary:var(--primary)}"
    )

    assert {:ok, output} = doctor(fixture)
    assert output =~ "Theme tokens: ok"

    File.write!(
      css,
      ":root{--radius:.5rem;--background:#fff;--color-primary:#000;--x:var(--primary)}"
    )

    assert {{:shutdown, 1}, output} = doctor(fixture)
    assert output =~ "does not define 1 token the components use: --primary."
  end

  test "a missing sw entry is reported once and exits 1", fixture do
    install!(fixture)
    path = Path.join(fixture.root, "priv/gettext/sw/LC_MESSAGES/moja_ui.po")
    po = Expo.PO.parse_file!(path)

    messages = Enum.reject(po.messages, &(IO.iodata_to_binary(&1.msgid) == "Select an option"))
    File.write!(path, %{po | messages: messages} |> Expo.PO.compose() |> IO.iodata_to_binary())

    assert {{:shutdown, 1}, output} = doctor(fixture)

    assert count(output, "error:") == 1
    assert output =~ ~s(sw: 1 message missing from priv/gettext/sw/LC_MESSAGES/moja_ui.po)
    assert output =~ ~s{"Select an option" (select)}
  end

  test "an empty msgstr is 'to translate' (a warning), except in en", fixture do
    File.mkdir_p!(Path.join(fixture.root, "priv/gettext/fr/LC_MESSAGES"))
    install!(fixture)

    assert {:ok, output} = doctor(fixture)

    assert count(output, "warning:") == 1
    assert output =~ "fr: 2 messages to translate in priv/gettext/fr/LC_MESSAGES/moja_ui.po"
    refute output =~ "en:"
    assert output =~ "0 errors, 1 warning"
  end

  test "a locale without moja_ui.po is an error", fixture do
    install!(fixture)
    File.rm!(Path.join(fixture.root, "priv/gettext/sw/LC_MESSAGES/moja_ui.po"))

    assert {{:shutdown, 1}, output} = doctor(fixture)
    assert output =~ "sw: priv/gettext/sw/LC_MESSAGES/moja_ui.po is missing"
  end

  test "a deleted copy is an error", fixture do
    install!(fixture)
    File.rm!(Path.join(fixture.root, "#{@ui}/icon.ex"))

    assert {{:shutdown, 1}, output} = doctor(fixture)
    assert output =~ "icon: #{@ui}/icon.ex is missing"
  end

  test "a host without Gettext skips the translation check", fixture do
    add!(fixture, ["kbd"])
    manifest = Path.join(fixture.root, "moja_ui.json")

    File.write!(
      manifest,
      File.read!(manifest)
      |> String.replace(~s("gettext": "MyAppWeb.Gettext"), ~s("gettext": false))
    )

    assert {:ok, output} = doctor(fixture)
    assert output =~ "Translations: ok"
  end

  test "doctor writes nothing", fixture do
    install!(fixture, "0.1.0-beta.1")
    before = HostFixture.snapshot(fixture.root)
    doctor(fixture)
    assert HostFixture.snapshot(fixture.root) == before
  end

  test "without moja_ui.json there is nothing to check", fixture do
    assert_raise Mix.Error, ~r/no moja_ui.json here/, fn ->
      HostFixture.run!(fixture.root, Doctor, ["--registry", fixture.registry])
    end
  end

  describe "MojaUI.Installer.Doctor.run/1" do
    test "returns sections and counts", fixture do
      install!(fixture, "0.1.0-beta.1")
      {:ok, project} = MojaUI.Installer.Project.detect(fixture.root)
      {:ok, manifest, true} = MojaUI.Installer.Manifest.load(project)
      {:ok, registry} = MojaUI.Registry.load(Path.join(fixture.registry, "registry.json"))

      sections =
        Checks.run(
          root: fixture.root,
          manifest: manifest,
          registry: registry,
          registry_dir: fixture.registry,
          sdk: %{sdk_version: "0.1.0-beta.26", compatible: []}
        )

      assert Enum.map(sections, & &1.title) ==
               ["Copies", "UI SDK stamps", "JavaScript imports", "Theme tokens", "Translations"]

      assert Checks.counts(sections) == {1, 0}
    end
  end
end
