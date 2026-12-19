Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.UpdateTest do
  # Not async: the tasks print through Mix.shell/0 and change directory.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.{Add, Update}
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

  defp update!(%{root: root, registry: registry}, args),
    do: root |> HostFixture.run!(Update, ["--registry", registry | args]) |> Enum.join("\n")

  defp read!(%{root: root}, rel), do: HostFixture.read!(root, rel)
  defp manifest!(fixture), do: fixture |> read!("moja_ui.json") |> JSON.decode!()

  defp change_registry!(%{registry: registry}, name, from, to) do
    path = Path.join(registry, "components/#{name}.ex")
    source = File.read!(path)
    assert source =~ from
    File.write!(path, String.replace(source, from, to))
  end

  defp edit_copy!(%{root: root}, name, suffix) do
    path = Path.join(root, "#{@ui}/#{name}.ex")
    File.write!(path, File.read!(path) <> suffix)
  end

  test "an unedited copy is replaced, and the manifest records the new hash", fixture do
    add!(fixture, ["kbd"])
    before = manifest!(fixture)["components"]["kbd"]
    change_registry!(fixture, "kbd", "rounded-sm border px-1", "rounded-md border px-2")

    text = update!(fixture, [])

    assert text =~ "* kbd: updated"
    copy = read!(fixture, "#{@ui}/kbd.ex")
    assert copy =~ "rounded-md border px-2"
    assert copy =~ "defmodule MyAppWeb.Components.UI.Kbd do"
    refute File.exists?(Path.join(fixture.root, "#{@ui}/kbd.ex.new"))

    after_ = manifest!(fixture)["components"]["kbd"]
    assert after_["sha256"] != before["sha256"]
    assert after_["sha256"] == MojaUI.Registry.hash(copy)
    assert after_["files"] == before["files"]
  end

  test "a second update changes nothing", fixture do
    add!(fixture, ["kbd"])
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")
    update!(fixture, [])
    snapshot = HostFixture.snapshot(fixture.root)

    text = update!(fixture, [])

    assert text =~ "* kbd: up to date"
    assert HostFixture.snapshot(fixture.root) == snapshot
  end

  test "an edited copy gets a .new file and keeps its content", fixture do
    add!(fixture, ["kbd"])
    edit_copy!(fixture, "kbd", "# the host's change\n")
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")
    edited = read!(fixture, "#{@ui}/kbd.ex")
    manifest = read!(fixture, "moja_ui.json")

    text = update!(fixture, [])

    assert read!(fixture, "#{@ui}/kbd.ex") == edited
    assert read!(fixture, "moja_ui.json") == manifest

    proposed = read!(fixture, "#{@ui}/kbd.ex.new")
    assert proposed =~ "A key on the keyboard."
    assert proposed =~ "defmodule MyAppWeb.Components.UI.Kbd do"
    refute proposed =~ "the host's change"

    assert text =~ "* kbd: edited here and changed in the registry; your copy is untouched"
    assert text =~ "#{@ui}/kbd.ex.new"
    assert text =~ "-# the host's change"
    assert text =~ "+  @moduledoc \"A key on the keyboard.\""
    assert text =~ "Nothing was merged"
  end

  test "an edited copy whose registry source is unchanged is left alone", fixture do
    add!(fixture, ["kbd"])
    edit_copy!(fixture, "kbd", "# the host's change\n")
    before = HostFixture.snapshot(fixture.root)

    text = update!(fixture, [])

    assert text =~ "* kbd: edited here; the registry has not changed"
    assert HostFixture.snapshot(fixture.root) == before
  end

  test "a name limits the update", fixture do
    add!(fixture, ["kbd", "icon"])
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")
    change_registry!(fixture, "icon", "An icon from the Lucide set.", "A Lucide icon.")

    update!(fixture, ["icon"])

    assert read!(fixture, "#{@ui}/icon.ex") =~ "A Lucide icon."
    assert read!(fixture, "#{@ui}/kbd.ex") =~ "A keyboard key."

    assert manifest!(fixture)["components"]["kbd"]["sha256"] ==
             MojaUI.Registry.hash(read!(fixture, "#{@ui}/kbd.ex"))
  end

  test "--dry-run writes nothing", fixture do
    add!(fixture, ["kbd"])
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")
    before = HostFixture.snapshot(fixture.root)

    text = update!(fixture, ["--dry-run"])

    assert HostFixture.snapshot(fixture.root) == before
    assert text =~ "Dry run: nothing is written."
    assert text =~ "* would update #{@ui}/kbd.ex"
    assert text =~ "* would update moja_ui.json"
  end

  test "a stale .new file is removed when the copy is replaced", fixture do
    add!(fixture, ["kbd"])
    File.write!(Path.join(fixture.root, "#{@ui}/kbd.ex.new"), "# from an earlier update\n")
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")

    update!(fixture, [])

    refute File.exists?(Path.join(fixture.root, "#{@ui}/kbd.ex.new"))
  end

  test "an update brings new messages and widgets with it", fixture do
    File.mkdir_p!(Path.join(fixture.root, "priv/gettext/fr/LC_MESSAGES"))
    add!(fixture, ["select", "--yes"])

    # The next release: `select` also says "Close" and needs a second widget.
    change_registry!(
      fixture,
      "select",
      ~s|assign(:placeholder, dgettext("moja_ui", "Select an option"))|,
      ~s|assign(:placeholder, dgettext("moja_ui", "Select an option") <> dgettext("moja_ui", "Close"))|
    )

    json = Path.join(fixture.registry, "registry.json")
    registry = json |> File.read!() |> JSON.decode!()

    components =
      Enum.map(registry["components"], fn
        %{"name" => "select"} = entry ->
          %{entry | "gettext" => entry["gettext"] ++ ["Close"], "js" => ["select", "popover"]}

        entry ->
          entry
      end)

    File.write!(json, JSON.encode!(%{"components" => components}))

    for {rel, msgstr} <- [
          {"gettext/moja_ui.pot", ""},
          {"gettext/en/LC_MESSAGES/moja_ui.po", ""},
          {"gettext/sw/LC_MESSAGES/moja_ui.po", "Funga"}
        ] do
      path = Path.join(fixture.registry, rel)
      File.write!(path, File.read!(path) <> ~s(\nmsgid "Close"\nmsgstr "#{msgstr}"\n))
    end

    text = update!(fixture, ["select"])

    assert text =~ "* select: updated"
    assert read!(fixture, "#{@ui}/select.ex") =~ ~s{dgettext("moja_ui", "Close")}

    sw = Expo.PO.parse_file!(Path.join(fixture.root, "priv/gettext/sw/LC_MESSAGES/moja_ui.po"))
    fr = Expo.PO.parse_file!(Path.join(fixture.root, "priv/gettext/fr/LC_MESSAGES/moja_ui.po"))

    assert Enum.find(sw.messages, &(IO.iodata_to_binary(&1.msgid) == "Close")).msgstr == ["Funga"]
    assert Enum.find(fr.messages, &(IO.iodata_to_binary(&1.msgid) == "Close")).msgstr == [""]
    assert read!(fixture, "assets/js/moja_ui.js") =~ ~s(import "moja_ui/popover")
    assert read!(fixture, "assets/js/moja_ui.js") =~ ~s(import "moja_ui/select")
  end

  test "a new dependency is named, not installed", fixture do
    add!(fixture, ["kbd"])
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")

    json = Path.join(fixture.registry, "registry.json")
    registry = json |> File.read!() |> JSON.decode!()

    components =
      Enum.map(registry["components"], fn
        %{"name" => "kbd"} = entry -> %{entry | "depends_on" => ["icon"]}
        entry -> entry
      end)

    File.write!(json, JSON.encode!(%{"components" => components}))

    text = update!(fixture, [])

    assert text =~ "kbd now needs icon: mix moja_ui.add icon"
    refute File.exists?(Path.join(fixture.root, "#{@ui}/icon.ex"))
  end

  test "a missing copy is not recreated", fixture do
    add!(fixture, ["kbd"])
    File.rm!(Path.join(fixture.root, "#{@ui}/kbd.ex"))

    text = update!(fixture, [])

    assert text =~ "* kbd: missing here; mix moja_ui.add kbd copies it again"
    refute File.exists?(Path.join(fixture.root, "#{@ui}/kbd.ex"))
  end

  test "a component that is not installed is not added", fixture do
    add!(fixture, ["kbd"])

    assert_raise Mix.Error, ~r/icon is not installed/, fn ->
      HostFixture.run!(fixture.root, Update, ["--registry", fixture.registry, "icon"])
    end

    refute File.exists?(Path.join(fixture.root, "#{@ui}/icon.ex"))
  end
end
