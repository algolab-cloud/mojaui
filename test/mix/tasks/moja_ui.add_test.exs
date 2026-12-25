Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.AddTest do
  # Not async: the task prints through Mix.shell/0 and changes directory.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.Add
  alias MojaUI.HostFixture

  @ui "lib/my_app_web/components/ui"

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    fixture = HostFixture.setup!()

    on_exit(fn ->
      Mix.shell(shell)
      HostFixture.cleanup!(fixture)
    end)

    fixture
  end

  defp add!(%{root: root, registry: registry}, args),
    do: HostFixture.run!(root, Add, ["--registry", registry | args])

  defp add(%{root: root, registry: registry}, args),
    do: HostFixture.run(root, Add, ["--registry", registry | args])

  defp read!(%{root: root}, rel), do: HostFixture.read!(root, rel)

  defp manifest!(fixture), do: fixture |> read!("moja_ui.json") |> JSON.decode!()

  test "add select also installs icon, rewritten into the host's namespace", fixture do
    add!(fixture, ["select", "--yes"])

    select = read!(fixture, "#{@ui}/select.ex")
    icon = read!(fixture, "#{@ui}/icon.ex")

    assert select =~ "defmodule MyAppWeb.Components.UI.Select do"
    assert select =~ "use Gettext, backend: MyAppWeb.Gettext"
    assert select =~ "import MyAppWeb.Components.UI.Icon"
    refute select =~ "MojaUI.Components"
    refute select =~ "MojaUI.Host.Gettext"
    assert icon =~ "defmodule MyAppWeb.Components.UI.Icon do"

    manifest = manifest!(fixture)
    assert manifest["namespace"] == "MyAppWeb.Components.UI"
    assert manifest["path"] == @ui
    assert manifest["gettext"] == "MyAppWeb.Gettext"
    assert Map.keys(manifest["components"]) == ["icon", "select"]
    assert manifest["components"]["select"]["files"] == ["#{@ui}/select.ex"]
    assert manifest["components"]["select"]["sha256"] == MojaUI.Registry.hash(select)
  end

  test "ui.ex imports both components, sorted", fixture do
    add!(fixture, ["select", "--yes"])

    ui = read!(fixture, "#{@ui}/ui.ex")
    assert ui =~ "defmodule MyAppWeb.Components.UI do"
    assert ui =~ "defmacro __using__(_) do"

    imports = Regex.scan(~r/^\s*import (\S+)$/m, ui, capture: :all_but_first)

    assert imports == [["MyAppWeb.Components.UI.Icon"], ["MyAppWeb.Components.UI.Select"]]

    add!(fixture, ["kbd"])
    imports = Regex.scan(~r/^\s*import (\S+)$/m, read!(fixture, "#{@ui}/ui.ex"))
    assert length(imports) == 3

    assert read!(fixture, "#{@ui}/ui.ex") =~
             ~r/UI\.Icon\n\s+import MyAppWeb\.Components\.UI\.Kbd\n/
  end

  test "moja_ui.js has one select line after adding select twice", fixture do
    add!(fixture, ["select", "--yes"])
    first = read!(fixture, "assets/js/moja_ui.js")
    output = add!(fixture, ["select", "--yes"])

    js = read!(fixture, "assets/js/moja_ui.js")
    assert js == first
    assert length(Regex.scan(~r{import "moja_ui/select"}, js)) == 1
    assert output |> Enum.join("\n") =~ "* unchanged assets/js/moja_ui.js"
    refute Enum.any?(output, &(&1 =~ ~r/\* (creating|updating)/))
  end

  test "class A components write no moja_ui.js", fixture do
    add!(fixture, ["kbd"])
    refute File.exists?(Path.join(fixture.root, "assets/js/moja_ui.js"))
  end

  test "the sw .po gets the library's Kiswahili; fr gets empty msgstr", fixture do
    File.mkdir_p!(Path.join(fixture.root, "priv/gettext/fr/LC_MESSAGES"))
    add!(fixture, ["select", "--yes"])

    {:ok, sw} =
      Expo.PO.parse_file(Path.join(fixture.root, "priv/gettext/sw/LC_MESSAGES/moja_ui.po"))

    {:ok, fr} =
      Expo.PO.parse_file(Path.join(fixture.root, "priv/gettext/fr/LC_MESSAGES/moja_ui.po"))

    {:ok, pot} = Expo.PO.parse_file(Path.join(fixture.root, "priv/gettext/moja_ui.pot"))

    assert msgstr(sw, "Select an option") == "Chagua chaguo"

    assert msgstr(sw, "%{count} selected") == %{
             0 => "%{count} kimechaguliwa",
             1 => "%{count} vimechaguliwa"
           }

    assert msgstr(fr, "Select an option") == ""
    assert msgstr(fr, "%{count} selected") == %{0 => "", 1 => ""}
    assert msgstr(pot, "Select an option") == ""

    assert Expo.PO.parse_file!(Path.join(fixture.root, "priv/gettext/en/LC_MESSAGES/moja_ui.po"))
           |> msgstr("Select an option") == ""

    # The host's own files are untouched.
    assert read!(fixture, "priv/gettext/sw/LC_MESSAGES/errors.po") =~ "haiwezi kuwa tupu"
  end

  test "an existing msgstr is never changed", fixture do
    path = Path.join(fixture.root, "priv/gettext/sw/LC_MESSAGES/moja_ui.po")
    File.mkdir_p!(Path.dirname(path))

    File.write!(path, """
    msgid ""
    msgstr ""
    "Language: sw\\n"

    msgid "Select an option"
    msgstr "Chagua kimoja"
    """)

    add!(fixture, ["select", "--yes"])
    sw = Expo.PO.parse_file!(path)
    assert msgstr(sw, "Select an option") == "Chagua kimoja"
    assert msgstr(sw, "%{count} selected")[0] == "%{count} kimechaguliwa"
  end

  test "an edited copy is not overwritten without --force", fixture do
    add!(fixture, ["select", "--yes"])
    path = Path.join(fixture.root, "#{@ui}/select.ex")
    edited = File.read!(path) <> "# the host's change\n"
    File.write!(path, edited)
    before = HostFixture.snapshot(fixture.root)

    assert {:raised, message, output} = add(fixture, ["select"])
    assert message =~ "nothing was written"
    assert Enum.join(output, "\n") =~ "#{@ui}/select.ex: edited since it was installed"
    assert HostFixture.snapshot(fixture.root) == before

    add!(fixture, ["select", "--force"])
    refute File.read!(path) =~ "the host's change"

    assert manifest!(fixture)["components"]["select"]["sha256"] ==
             MojaUI.Registry.hash(File.read!(path))
  end

  test "a file add did not write is not overwritten without --force", fixture do
    path = Path.join(fixture.root, "#{@ui}/kbd.ex")
    File.mkdir_p!(Path.dirname(path))
    File.write!(path, "defmodule Mine do\nend\n")

    assert {:raised, _, output} = add(fixture, ["kbd"])

    assert Enum.join(output, "\n") =~
             "#{@ui}/kbd.ex: exists, and mix moja_ui.add did not write it"

    assert File.read!(path) == "defmodule Mine do\nend\n"
    refute File.exists?(Path.join(fixture.root, "moja_ui.json"))
  end

  test "an installed dependency that was edited is kept, not a conflict", fixture do
    add!(fixture, ["icon"])
    path = Path.join(fixture.root, "#{@ui}/icon.ex")
    File.write!(path, File.read!(path) <> "# mine\n")

    output = add!(fixture, ["select"])
    assert File.read!(path) =~ "# mine"
    assert Enum.join(output, "\n") =~ "* kept icon (already installed)"
  end

  test "--dry-run leaves the tree unchanged", fixture do
    before = HostFixture.snapshot(fixture.root)
    output = add!(fixture, ["select", "--yes", "--dry-run"])

    assert HostFixture.snapshot(fixture.root) == before
    text = Enum.join(output, "\n")
    assert text =~ "* would create #{@ui}/select.ex"
    assert text =~ "* would create #{@ui}/icon.ex"
    assert text =~ "* would create #{@ui}/ui.ex"
    assert text =~ "* would create assets/js/moja_ui.js"
    assert text =~ "* would create priv/gettext/sw/LC_MESSAGES/moja_ui.po"
    assert text =~ "* would create moja_ui.json"
  end

  test "asks before installing a dependency that was not named", fixture do
    send(self(), {:mix_shell_input, :yes?, false})
    assert {:raised, message, _} = add(fixture, ["select"])
    assert message =~ "cancelled"
    refute File.exists?(Path.join(fixture.root, "moja_ui.json"))

    send(self(), {:mix_shell_input, :yes?, true})
    add!(fixture, ["select"])
    assert File.exists?(Path.join(fixture.root, "#{@ui}/icon.ex"))
  end

  test "prints the gzipped JS size of class C components", fixture do
    output = add!(fixture, ["select", "kbd", "--yes"]) |> Enum.join("\n")
    assert output =~ "select: 87.1 KB (select)"
    refute output =~ "kbd: "
  end

  test "--all installs every component", fixture do
    add!(fixture, ["--all"])
    assert Map.keys(manifest!(fixture)["components"]) == ["icon", "kbd", "select"]
  end

  test "a docs-only entry is refused, and --all leaves it out", fixture do
    registry_path = Path.join(fixture.registry, "registry.json")
    registry = registry_path |> File.read!() |> JSON.decode!()

    docs_only = %{
      "name" => "form",
      "class" => "a",
      "docs_only" => true,
      "description" => "Fixture form.",
      "files" => [],
      "depends_on" => ["kbd", "icon"],
      "js" => [],
      "js_gz_kb" => nil,
      "sdk_strategy" => nil,
      "examples" => ["signup"],
      "gettext" => [],
      "since" => "0.1.0",
      "changed_in" => [],
      "sha256" => nil
    }

    File.write!(
      registry_path,
      JSON.encode!(%{registry | "components" => [docs_only | registry["components"]]})
    )

    assert {:raised, message, _} = add(fixture, ["form"])
    assert message =~ "documentation only"
    assert message =~ "mix moja_ui.add kbd icon"
    refute File.exists?(Path.join(fixture.root, "moja_ui.json"))

    add!(fixture, ["--all"])
    assert Map.keys(manifest!(fixture)["components"]) == ["icon", "kbd", "select"]
  end

  test "--namespace and --path are stored and then reused", fixture do
    add!(fixture, ["kbd", "--namespace", "MyAppWeb.UI", "--path", "lib/my_app_web/ui"])
    assert read!(fixture, "lib/my_app_web/ui/kbd.ex") =~ "defmodule MyAppWeb.UI.Kbd do"

    add!(fixture, ["icon"])
    assert read!(fixture, "lib/my_app_web/ui/icon.ex") =~ "defmodule MyAppWeb.UI.Icon do"
    assert read!(fixture, "lib/my_app_web/ui/ui.ex") =~ "import MyAppWeb.UI.Icon"

    assert {:raised, message, _} = add(fixture, ["icon", "--path", "lib/other"])
    assert message =~ "differs"
  end

  test "a dashed name is the registry's snake-case name", %{root: root} do
    # The package's own registry, which has `dropdown_menu`.
    output = root |> HostFixture.run!(Add, ["dropdown-menu", "--yes"]) |> Enum.join("\n")

    assert read!(%{root: root}, "#{@ui}/dropdown_menu.ex") =~
             "defmodule MyAppWeb.Components.UI.DropdownMenu do"

    assert "dropdown_menu" in Map.keys(manifest!(%{root: root})["components"])
    refute output =~ "no component named"
  end

  test "a locale the host has no folder for is named, and not created", fixture do
    File.rm_rf!(Path.join(fixture.root, "priv/gettext/sw"))
    output = add!(fixture, ["select", "--yes"])

    hints = Enum.filter(output, &(&1 =~ "priv/gettext/sw"))

    assert [hint] = hints
    assert hint =~ "create priv/gettext/sw/LC_MESSAGES"
    refute File.exists?(Path.join(fixture.root, "priv/gettext/sw"))
    # `en` has no translations in the library, so it never needs a hint.
    refute Enum.any?(output, &(&1 =~ "no priv/gettext/en"))
  end

  test "no locale hint when the host has the folder, or the component has no text", fixture do
    refute fixture |> add!(["select", "--yes"]) |> Enum.join() =~ "Note:"

    File.rm_rf!(Path.join(fixture.root, "priv/gettext/sw"))
    refute fixture |> add!(["kbd"]) |> Enum.join() =~ "Note:"
  end

  test "an unknown name is refused", fixture do
    assert {:raised, message, _} = add(fixture, ["nope"])
    assert message =~ ~s(no component named "nope")
  end

  defp msgstr(%Expo.Messages{} = messages, id) do
    case Enum.find(messages.messages, &(IO.iodata_to_binary(&1.msgid) == id)) do
      %Expo.Message.Singular{msgstr: s} -> IO.iodata_to_binary(s)
      %Expo.Message.Plural{msgstr: s} -> Map.new(s, fn {i, v} -> {i, IO.iodata_to_binary(v)} end)
    end
  end
end
